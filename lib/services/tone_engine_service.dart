import 'dart:convert';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/gear_catalog.dart';
import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import 'i18n_service.dart';
import 'storage_service.dart';

const String _mateBaseUrlEnv = String.fromEnvironment(
  'MATE_BASE_URL',
  defaultValue: 'http://localhost:8000',
);
const String _matePatEnv = String.fromEnvironment('MATE_PAT');
const String _mateTokenEnv = String.fromEnvironment('MATE_TOKEN');
const String _mateAgentNameEnv = String.fromEnvironment(
  'MATE_AGENT_NAME',
  defaultValue: 'rig_master_agent_v2',
);

const String _apiKeyAndroid = String.fromEnvironment('GEMINI_API_KEY_ANDROID');
const String _apiKeyIos = String.fromEnvironment('GEMINI_API_KEY_IOS');
const String _apiKeyFallback = String.fromEnvironment('GEMINI_API_KEY');

/// Najnoviji Gemini Flash model alias (automatski prati najnoviju Flash verziju, npr. gemini-3.8-flash).
const String _geminiModel = 'gemini-flash-latest';

String get _activeMateToken =>
    _matePatEnv.trim().isNotEmpty ? _matePatEnv.trim() : _mateTokenEnv.trim();

String get _activeMateBaseUrl {
  final raw = _mateBaseUrlEnv.trim().isEmpty
      ? 'http://localhost:8000'
      : _mateBaseUrlEnv.trim();
  return raw.endsWith('/') ? raw.substring(0, raw.length - 1) : raw;
}

String get _activeMateAgent =>
    _mateAgentNameEnv.trim().isEmpty ? 'rig_master_agent_v2' : _mateAgentNameEnv.trim();

String get _activeGeminiApiKey {
  if (!kIsWeb) {
    if (Platform.isAndroid && _apiKeyAndroid.isNotEmpty) {
      return _apiKeyAndroid;
    }
    if (Platform.isIOS && _apiKeyIos.isNotEmpty) {
      return _apiKeyIos;
    }
  }
  return _apiKeyFallback;
}

/// Tip arhitekture pojačala radi pravilne interakcije sa drajv i efekt pedalama.
enum _AmpArchitecture {
  /// Jednokanalna čista pojačala bez high-gain preampa (npr. Fender Twin Reverb, Blues Junior).
  /// Glavni drajv za rock/metal mora doći iz Distortion/Overdrive/Fuzz pedale.
  cleanPedalPlatform,

  /// Britanska crunch / polulampaška pojačala (npr. Vox AC30, Marshall Plexi/JCM800).
  /// Najbolje rade kada se njihov prirodni crunch gurne Overdrive (Clean Boost) pedalom.
  crunchTube,

  /// Višekanalna high-gain ili modeling pojačala (npr. Boss Katana, Marshall DSL, Mesa, Peavey 6505, Orange).
  /// Glavni ritam drajv dolazi iz pojačala, a Overdrive pedala ispred služi kao Tight Clean Boost (Drive 1–2, Level 8–9).
  multiChannelOrModeling,
}

/// Servis koji na osnovu korisnikove opreme, režima glasnoće i željene pesme bira optimalnu
/// gitaru, pojačalo i pedale, određuje Gain-Staging strategiju, redosled povezivanja
/// (Signal Chain) i precizne vrednosti svih potenciometara po sekcijama pesme.
///
/// Kaskada AI provajdera (za sve AI opcije u aplikaciji):
/// 1. **MATE platforma** (ako je podešen `MATE_PAT` ili `MATE_TOKEN` u `.env`)
/// 2. **Gemini API (`gemini-flash-latest`)** (ako MATE nije podešen ili vrati grešku, a postoji `GEMINI_API_KEY*`)
/// 3. **Lokalni deterministički algoritam** (uvek dostupan offline backup bez API ključeva)
class ToneEngineService {
  static String get activeConfiguredProviderLabel {
    if (_activeMateToken.isNotEmpty) {
      return 'MATE AI ($_activeMateAgent)';
    }
    if (_activeGeminiApiKey.isNotEmpty) {
      return 'Gemini AI ($_geminiModel)';
    }
    return 'Lokalni Engine (Offline)';
  }

  static String get compactProviderLabel {
    if (_activeMateToken.isNotEmpty) {
      return 'MATE AI';
    }
    if (_activeGeminiApiKey.isNotEmpty) {
      return 'Gemini';
    }
    return 'Offline';
  }

  static const GearItem _kUnpluggedAcousticSpaceAmp = GearItem(
    id: 'amp_unplugged_acoustic_space',
    brand: 'Unplugged',
    name: 'Prirodna akustika prostora (Bez pojačala)',
    category: GearCategory.amp,
    subType: 'Unplugged / Akustični prostor',
    description: 'Svirka uživo bez pojačala — fokus na akustiku sobe, projekciju korpusa i dinamiku desne ruke.',
    controls: [
      GearControlSpec(
        id: 'room_placement',
        label: 'Pozicija u prostoru',
        type: ControlType.selector,
        options: [
          'Sredina sobe (Prirodan balans)',
          'Blizu zida (Pojačan bas i projekcija)',
          'Blizu mikrofona (15-20cm ka 12. pragu)',
        ],
      ),
      GearControlSpec(id: 'projection', label: 'Projekcija / Glasnoća (0-10)'),
      GearControlSpec(id: 'warmth', label: 'Toplina tona (0-10)'),
      GearControlSpec(id: 'clarity', label: ' Artikulacija / Jasnoća (0-10)'),
    ],
  );

  static bool isUnpluggedCapableInstrument(GearItem item) {
    final text = '${item.id} ${item.name} ${item.subType}'.toLowerCase();
    return text.contains('akustičn') ||
        text.contains('acoustic') ||
        text.contains('klasičn') ||
        text.contains('classical') ||
        text.contains('najlon') ||
        text.contains('ukulele') ||
        text.contains('ozvučen');
  }

  Future<SongRigPreset> generatePreset({
    required String songQuery,
    required List<GearItem> availableGear,
    PlayingEnvironment environment = PlayingEnvironment.bedroom,
    AppLanguage? language,
  }) async {
    final effectiveLanguage = language ?? I18nService.instance.language;
    final enabledGear = availableGear.where((g) => g.isEnabled).toList();
    final guitars =
        enabledGear.where((g) => g.category == GearCategory.guitar).toList();
    final userAmps =
        enabledGear.where((g) => g.category == GearCategory.amp).toList();
    final pedals =
        enabledGear.where((p) => p.category == GearCategory.pedal).toList();

    final hasAcousticInst = guitars.any(isUnpluggedCapableInstrument);
    final amps = (userAmps.isEmpty && hasAcousticInst)
        ? <GearItem>[_kUnpluggedAcousticSpaceAmp]
        : userAmps;

    if (guitars.isEmpty || amps.isEmpty) {
      throw Exception(
        I18nService.instance.addGuitarAndAmpFirstFor(effectiveLanguage),
      );
    }

    final aiPreset = await _generateWithLlmCascade(
      songQuery: songQuery,
      guitars: guitars,
      amps: amps,
      pedals: pedals,
      environment: environment,
      language: effectiveLanguage,
    );
    if (aiPreset != null) return aiPreset;

    return buildAlgorithmicPreset(
      songQuery: songQuery,
      guitars: guitars,
      amps: amps,
      pedals: pedals,
      environment: environment,
    );
  }

  static const Duration _llmCacheTtl = Duration(minutes: 5);
  static const int _llmCacheMaxEntries = 30;

  static final Map<String, Future<({Map<String, dynamic> data, String provider})?>>
      _inFlightLlmCalls = {};
  static final Map<String, ({({Map<String, dynamic> data, String provider}) result, DateTime expiresAt})>
      _llmCache = {};

  @visibleForTesting
  static Future<({Map<String, dynamic> data, String provider})?> Function(
    String prompt,
  )? debugLlmTransport;

  @visibleForTesting
  static void clearLlmCache() {
    _inFlightLlmCalls.clear();
    _llmCache.clear();
  }

  /// Jedinstveni poziv ka aktivnom LLM-u po prioritetu:
  /// 1) MATE (`/v1/chat/completions`, `rig_master_agent_v2`) -> 2) Gemini (`gemini-flash-latest`) -> null (lokalni fallback)
  ///
  /// Uključuje deduplikaciju paralelnih (in-flight) identičnih zahteva i kratki
  /// in-memory keš kako dupli klikovi ili ponovljeni upiti ne bi slali duple pozive.
  Future<({Map<String, dynamic> data, String provider})?> _callLlmStructured({
    required String prompt,
    String? cacheKey,
  }) async {
    final key = cacheKey ?? prompt;
    final now = DateTime.now();

    final cached = _llmCache[key];
    if (cached != null) {
      if (cached.expiresAt.isAfter(now)) {
        return cached.result;
      }
      _llmCache.remove(key);
    }

    final inFlight = _inFlightLlmCalls[key];
    if (inFlight != null) {
      return inFlight;
    }

    final future = _executeLlmStructured(prompt: prompt).then((result) {
      if (result != null) {
        if (_llmCache.length >= _llmCacheMaxEntries) {
          _llmCache.remove(_llmCache.keys.first);
        }
        _llmCache[key] = (
          result: result,
          expiresAt: DateTime.now().add(_llmCacheTtl),
        );
      }
      return result;
    }).whenComplete(() {
      _inFlightLlmCalls.remove(key);
    });

    _inFlightLlmCalls[key] = future;
    return future;
  }

  Future<({Map<String, dynamic> data, String provider})?> _executeLlmStructured({
    required String prompt,
  }) async {
    final override = debugLlmTransport;
    if (override != null) {
      return override(prompt);
    }

    // 1. Prvi prioritet: MATE platforma (ako je podešen MATE_PAT ili MATE_TOKEN)
    final mateToken = _activeMateToken;
    if (mateToken.isNotEmpty) {
      try {
        final parsed = await _callMateEndpoint(
          token: mateToken,
          prompt: prompt,
        );
        if (parsed != null) {
          return (data: parsed, provider: 'MATE AI');
        }
      } catch (e) {
        debugPrint('MATE AI greška (prelazim na sledeći backup): $e');
      }
    }

    // 2. Drugi prioritet: Gemini (gemini-flash-latest) ako je podešen GEMINI_API_KEY*
    final geminiKey = _activeGeminiApiKey;
    if (geminiKey.isNotEmpty) {
      try {
        final parsed = await _callGeminiEndpoint(
          apiKey: geminiKey,
          prompt: prompt,
        );
        if (parsed != null) {
          return (data: parsed, provider: 'Gemini AI');
        }
      } catch (e) {
        debugPrint('Gemini AI greška (prelazim na lokalni algoritam): $e');
      }
    }

    return null;
  }

  @visibleForTesting
  static ({Map<String, String> headers, Map<String, dynamic> data})
      buildMateRequest({
    required String token,
    required String prompt,
    required String conversationId,
    String? clientId,
  }) {
    final trimmedUser = clientId?.trim() ?? '';
    return (
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
        'X-MATE-Conversation-Id': conversationId,
      },
      data: {
        'model': _activeMateAgent,
        'messages': [
          {'role': 'user', 'content': prompt},
        ],
        'stream': false,
        if (trimmedUser.isNotEmpty) 'user': trimmedUser,
      },
    );
  }

  Future<Map<String, dynamic>?> _callMateEndpoint({
    required String token,
    required String prompt,
  }) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    String? clientId;
    try {
      clientId = await StorageService().getOrCreateClientId();
    } catch (e) {
      debugPrint('Neuspešno čitanje client ID-ja za MATE: $e');
    }

    // Jedinstveni X-MATE-Conversation-Id otvara novu sesiju bez ubacivanja prefiksa u prompt
    final conversationId = 'rig_${DateTime.now().microsecondsSinceEpoch}';
    final request = buildMateRequest(
      token: token,
      prompt: prompt,
      conversationId: conversationId,
      clientId: clientId,
    );

    final response = await dio.post<Map<String, dynamic>>(
      '$_activeMateBaseUrl/v1/chat/completions',
      options: Options(headers: request.headers),
      data: request.data,
    );

    final choices = response.data?['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) return null;
    final message = choices.first['message'] as Map<String, dynamic>?;
    final rawText = message?['content'] as String?;
    if (rawText == null || rawText.trim().isEmpty) return null;

    return _extractJsonMap(rawText);
  }

  Future<Map<String, dynamic>?> _callGeminiEndpoint({
    required String apiKey,
    required String prompt,
  }) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 40),
      ),
    );

    final headers = <String, String>{};
    if (!kIsWeb) {
      if (Platform.isIOS) {
        headers['X-Ios-Bundle-Identifier'] = 'rs.antonijevic.rigMaster';
      } else if (Platform.isAndroid) {
        headers['X-Android-Package'] = 'rs.antonijevic.rig_master';
        headers['X-Android-Cert'] =
            'EA4E906D3819914DCA27D3C57DF3C9D29190081D';
      }
    }

    final response = await dio.post<Map<String, dynamic>>(
      'https://generativelanguage.googleapis.com/v1beta/models/$_geminiModel:generateContent',
      queryParameters: {'key': apiKey},
      options: Options(headers: headers),
      data: {
        'systemInstruction': {
          'parts': [
            {'text': _v2AgentInstruction},
          ],
        },
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
        },
      },
    );

    final candidates = response.data?['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) return null;
    final parts =
        candidates.first['content']?['parts'] as List<dynamic>? ?? const [];
    if (parts.isEmpty) return null;
    final rawText = parts.first['text'] as String?;
    if (rawText == null || rawText.trim().isEmpty) return null;

    return _extractJsonMap(rawText);
  }

  Map<String, dynamic>? _extractJsonMap(String raw) {
    var cleaned = raw.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned
          .replaceFirst(RegExp(r'^```[a-zA-Z]*\s*'), '')
          .replaceFirst(RegExp(r'\s*```$'), '')
          .trim();
    }
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start != -1 && end != -1 && end > start) {
      cleaned = cleaned.substring(start, end + 1);
    }
    final decoded = jsonDecode(cleaned);
    return decoded is Map<String, dynamic> ? decoded : null;
  }

  /// Serializes user gear into a token-efficient manifest for the LLM
  /// (strips localized descriptions, redundant categories, and default min/max).
  @visibleForTesting
  static Map<String, dynamic> buildCompactGearManifest({
    required List<GearItem> guitars,
    required List<GearItem> amps,
    required List<GearItem> pedals,
  }) {
    return {
      'guitars': guitars.map(_serializeGearCompact).toList(),
      'amps': amps.map(_serializeGearCompact).toList(),
      'pedals': pedals.map(_serializeGearCompact).toList(),
    };
  }

  static Map<String, dynamic> _serializeGearCompact(GearItem item) => {
        'id': item.id,
        'name': item.fullName,
        'sub': item.subType,
        'ctrl': item.controls.map(_serializeControlCompact).toList(),
      };

  static String _serializeControlCompact(GearControlSpec c) {
    if (c.type == ControlType.knob) {
      return c.id.toLowerCase() == c.label.toLowerCase()
          ? c.id
          : '${c.id}:${c.label}';
    }
    return '${c.id}:${c.label}[${c.options.join('|')}]';
  }

  Future<SongRigPreset?> _generateWithLlmCascade({
    required String songQuery,
    required List<GearItem> guitars,
    required List<GearItem> amps,
    required List<GearItem> pedals,
    required PlayingEnvironment environment,
    required AppLanguage language,
  }) async {
    final gearManifest = buildCompactGearManifest(
      guitars: guitars,
      amps: amps,
      pedals: pedals,
    );

    final serializedGear = jsonEncode(gearManifest);
    final prompt = '''
TASK: PRESET
song: "$songQuery"
env: ${environment.name}
lang: ${language.name}
gear: $serializedGear''';

    final cacheKey =
        'preset|${songQuery.trim().toLowerCase()}|${environment.name}|${language.name}|$serializedGear';
    final llmResult = await _callLlmStructured(
      prompt: prompt,
      cacheKey: cacheKey,
    );
    if (llmResult == null) return null;

    return parseLlmPresetResponse(
      parsed: llmResult.data,
      songQuery: songQuery,
      guitars: guitars,
      amps: amps,
      pedals: pedals,
      environment: environment,
      provider: llmResult.provider,
    );
  }

  /// Parses and hydrates either the compact v2 LLM payload (`guitar`/`amp`/`pedals`
  /// with `settings` map) or the legacy full schema (`guitarSetup`/`ampSetup`/`pedalSetups`).
  @visibleForTesting
  static SongRigPreset? parseLlmPresetResponse({
    required Map<String, dynamic> parsed,
    required String songQuery,
    required List<GearItem> guitars,
    required List<GearItem> amps,
    required List<GearItem> pedals,
    required PlayingEnvironment environment,
    required String provider,
  }) {
    final sectionsRaw = parsed['sections'] as List<dynamic>? ?? const [];
    if (sectionsRaw.isEmpty) return null;

    final guitarById = {for (final g in guitars) g.id: g};
    final ampById = {for (final a in amps) a.id: a};
    final pedalById = {for (final p in pedals) p.id: p};

    final parsedSections = <SongSectionPreset>[];
    final usedPedalsRef = <String, GearSetup>{};
    final previousSettingsByGearId = <String, List<ControlSetting>>{};
    GearItem? lastGuitar;
    GearItem? lastAmp;

    for (final rawSec in sectionsRaw) {
      if (rawSec is! Map<String, dynamic>) continue;
      final guitarNode = (rawSec['guitar'] ?? rawSec['guitarSetup'])
          as Map<String, dynamic>?;
      final ampNode =
          (rawSec['amp'] ?? rawSec['ampSetup']) as Map<String, dynamic>?;
      final pedalsRaw =
          (rawSec['pedals'] ?? rawSec['pedalSetups']) as List<dynamic>? ??
              const [];

      final guitarSetup = _hydrateGearSetup(
        node: guitarNode,
        gearById: guitarById,
        fallbackGear: lastGuitar ?? guitars.first,
        defaultCategory: GearCategory.guitar,
        defaultPlacement: SignalPlacement.guitar,
        previousSettingsByGearId: previousSettingsByGearId,
      );
      if (guitarSetup != null) {
        lastGuitar = guitarById[guitarSetup.gearId] ?? lastGuitar;
        previousSettingsByGearId[guitarSetup.gearId] = guitarSetup.settings;
      }

      final ampSetup = _hydrateGearSetup(
        node: ampNode,
        gearById: ampById,
        fallbackGear: lastAmp ?? amps.first,
        defaultCategory: GearCategory.amp,
        defaultPlacement: SignalPlacement.amp,
        previousSettingsByGearId: previousSettingsByGearId,
      );
      if (ampSetup != null) {
        lastAmp = ampById[ampSetup.gearId] ?? lastAmp;
        previousSettingsByGearId[ampSetup.gearId] = ampSetup.settings;
      }

      final pedalSetups = <GearSetup>[];
      for (final rawPedal in pedalsRaw) {
        if (rawPedal is! Map<String, dynamic>) continue;
        final hydrated = _hydrateGearSetup(
          node: rawPedal,
          gearById: pedalById,
          fallbackGear: null,
          defaultCategory: GearCategory.pedal,
          defaultPlacement: SignalPlacement.frontOfAmp,
          previousSettingsByGearId: previousSettingsByGearId,
        );
        if (hydrated != null) {
          pedalSetups.add(hydrated);
          if (hydrated.isActive) {
            previousSettingsByGearId[hydrated.gearId] = hydrated.settings;
            usedPedalsRef.putIfAbsent(hydrated.gearId, () => hydrated);
          }
        }
      }

      parsedSections.add(
        SongSectionPreset(
          sectionName: rawSec['sectionName'] as String? ?? 'Main Tone',
          description: rawSec['description'] as String? ?? '',
          guitarSetup: guitarSetup ??
              _defaultBypassOrSetup(guitars.first, SignalPlacement.guitar, true),
          ampSetup: ampSetup ??
              _defaultBypassOrSetup(amps.first, SignalPlacement.amp, true),
          pedalSetups: pedalSetups,
        ),
      );
    }

    if (parsedSections.isEmpty) return null;

    // Ensure any pedal used in at least one section shows as BYPASS in other sections.
    final normalizedSections = parsedSections.map((section) {
      if (usedPedalsRef.isEmpty) return section;
      final presentIds = section.pedalSetups.map((p) => p.gearId).toSet();
      final missingBypass = <GearSetup>[
        for (final entry in usedPedalsRef.entries)
          if (!presentIds.contains(entry.key))
            GearSetup(
              gearId: entry.value.gearId,
              gearName: entry.value.gearName,
              category: GearCategory.pedal,
              subType: entry.value.subType,
              settings: entry.value.settings,
              isActive: false,
              placement: entry.value.placement,
            ),
      ];
      if (missingBypass.isEmpty) return section;
      return SongSectionPreset(
        sectionName: section.sectionName,
        description: section.description,
        guitarSetup: section.guitarSetup,
        ampSetup: section.ampSetup,
        pedalSetups: [...section.pedalSetups, ...missingBypass],
      );
    }).toList();

    final parsedTitle = parsed['songTitle'] as String? ?? songQuery;
    final parsedArtist = parsed['artist'] as String? ?? '';
    final parsedGenre = parsed['genreOrVibe'] as String? ?? 'Rock';
    final inferredTempo = SongRigPreset.inferTempoAndMeter(
      songTitle: parsedTitle,
      artist: parsedArtist,
      genreOrVibe: parsedGenre,
    );
    final rawBpm = (parsed['tempoBpm'] as num?)?.round();
    final tempoBpm = (rawBpm != null && rawBpm >= 35 && rawBpm <= 260)
        ? rawBpm
        : inferredTempo.bpm;
    final rawMeter = (parsed['timeSignature'] as String?)?.trim() ?? '';
    final timeSignature =
        rawMeter.isNotEmpty ? rawMeter : inferredTempo.timeSignature;

    final rawSignalChain = (parsed['signalChain'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .where((e) => e.trim().isNotEmpty)
            .toList() ??
        const <String>[];

    final signalChain = rawSignalChain.isNotEmpty
        ? rawSignalChain
        : _buildSignalChainFromSections(
            guitarName: normalizedSections.first.guitarSetup.gearName,
            ampName: normalizedSections.first.ampSetup.gearName,
            usedPedals: usedPedalsRef.values.toList(),
          );

    return SongRigPreset(
      id: 'preset_${DateTime.now().millisecondsSinceEpoch}',
      songTitle: parsedTitle,
      artist: parsedArtist,
      genreOrVibe: parsedGenre,
      tuning: parsed['tuning'] as String? ?? 'E Standard (EADGBE)',
      tempoBpm: tempoBpm,
      timeSignature: timeSignature,
      whyThisGear: parsed['whyThisGear'] as String? ?? '',
      gainStagingStrategy: parsed['gainStagingStrategy'] as String? ?? '',
      playingTips: parsed['playingTips'] as String? ?? '',
      signalChain: signalChain,
      sections: normalizedSections,
      createdAt: DateTime.now(),
      playingEnvironment: environment,
      isAiGenerated: true,
      aiProvider: provider,
    );
  }

  static List<String> _buildSignalChainFromSections({
    required String guitarName,
    required String ampName,
    required List<GearSetup> usedPedals,
  }) {
    final front = usedPedals
        .where((p) => p.placement != SignalPlacement.fxLoop)
        .map((p) => p.gearName);
    final loop = usedPedals
        .where((p) => p.placement == SignalPlacement.fxLoop)
        .map((p) => '${p.gearName} (FX Loop)');
    return <String>[
      guitarName,
      ...front,
      '$ampName (Input)',
      ...loop,
    ];
  }

  static GearSetup _defaultBypassOrSetup(
    GearItem item,
    SignalPlacement placement,
    bool isActive,
  ) {
    return GearSetup(
      gearId: item.id,
      gearName: item.fullName,
      category: item.category,
      subType: item.subType,
      isActive: isActive,
      placement: placement,
      settings: item.controls.map((c) {
        if (c.type == ControlType.knob) {
          return ControlSetting(
            controlId: c.id,
            label: c.label,
            type: c.type,
            numericValue: 5.0,
          );
        }
        return ControlSetting(
          controlId: c.id,
          label: c.label,
          type: c.type,
          selectedOption: c.options.isNotEmpty ? c.options.first : '',
        );
      }).toList(),
    );
  }

  static GearSetup? _hydrateGearSetup({
    required Map<String, dynamic>? node,
    required Map<String, GearItem> gearById,
    required GearItem? fallbackGear,
    required GearCategory defaultCategory,
    required SignalPlacement defaultPlacement,
    required Map<String, List<ControlSetting>> previousSettingsByGearId,
  }) {
    if (node == null) return null;

    final rawId = (node['id'] ?? node['gearId'] ?? '') as String;
    GearItem? gear = gearById[rawId];
    if (gear == null && rawId.isNotEmpty) {
      final lower = rawId.toLowerCase();
      for (final candidate in gearById.values) {
        if (candidate.id.toLowerCase() == lower ||
            candidate.fullName.toLowerCase() == lower) {
          gear = candidate;
          break;
        }
      }
    }
    gear ??= fallbackGear;
    if (gear == null) {
      if (node['settings'] is List<dynamic> && node.containsKey('gearName')) {
        return GearSetup.fromJson(node);
      }
      return null;
    }

    final placementStr = node['placement'] as String? ?? '';
    final placement = SignalPlacement.values.firstWhere(
      (e) => e.name == placementStr,
      orElse: () => defaultPlacement,
    );

    final prevSettings = previousSettingsByGearId[gear.id];
    final rawSettings = node['settings'];
    final List<ControlSetting> hydratedSettings;
    if (rawSettings is Map<String, dynamic>) {
      hydratedSettings = _hydrateSettingsMap(
        gear,
        rawSettings,
        previousSettings: prevSettings,
      );
    } else if (rawSettings is List<dynamic>) {
      if (gear.controls.isNotEmpty) {
        final mapFromList = <String, dynamic>{};
        for (final entry in rawSettings.whereType<Map<String, dynamic>>()) {
          final key = (entry['controlId'] ?? entry['label'] ?? '') as String;
          if (key.isEmpty) continue;
          if (entry.containsKey('numericValue') && entry['numericValue'] != null) {
            mapFromList[key] = entry['numericValue'];
          } else if (entry.containsKey('selectedOption') &&
              (entry['selectedOption'] as String?)?.isNotEmpty == true) {
            mapFromList[key] = entry['selectedOption'];
          }
        }
        hydratedSettings = _hydrateSettingsMap(
          gear,
          mapFromList,
          previousSettings: prevSettings,
        );
      } else {
        hydratedSettings = rawSettings
            .whereType<Map<String, dynamic>>()
            .map(ControlSetting.fromJson)
            .toList();
      }
    } else {
      hydratedSettings = prevSettings ??
          _defaultBypassOrSetup(gear, placement, true).settings;
    }

    return GearSetup(
      gearId: gear.id,
      gearName: gear.fullName,
      category: defaultCategory,
      subType: gear.subType,
      settings: hydratedSettings,
      isActive: node['isActive'] as bool? ?? true,
      placement: placement,
      tip: node['tip'] as String? ?? '',
    );
  }

  static List<ControlSetting> _hydrateSettingsMap(
    GearItem gear,
    Map<String, dynamic> rawMap, {
    List<ControlSetting>? previousSettings,
  }) {
    final lowerKeyMap = <String, dynamic>{
      for (final e in rawMap.entries) e.key.toLowerCase(): e.value,
    };
    final prevById = <String, ControlSetting>{
      if (previousSettings != null)
        for (final s in previousSettings) s.controlId: s,
    };

    return gear.controls.map((ctrl) {
      dynamic rawVal = rawMap[ctrl.id] ??
          lowerKeyMap[ctrl.id.toLowerCase()] ??
          rawMap[ctrl.label] ??
          lowerKeyMap[ctrl.label.toLowerCase()];
      if (rawVal == null) {
        final idPrefix = '${ctrl.id.toLowerCase()}:';
        for (final entry in lowerKeyMap.entries) {
          if (entry.key.startsWith(idPrefix)) {
            rawVal = entry.value;
            break;
          }
        }
      }

      if (rawVal == null && prevById.containsKey(ctrl.id)) {
        return prevById[ctrl.id]!;
      }

      if (ctrl.type == ControlType.knob) {
        double numeric = 5.0;
        if (rawVal is num) {
          numeric = rawVal.toDouble();
        } else if (rawVal is String) {
          numeric = double.tryParse(rawVal) ?? 5.0;
        }
        return ControlSetting(
          controlId: ctrl.id,
          label: ctrl.label,
          type: ctrl.type,
          numericValue: numeric.clamp(0.0, 10.0),
        );
      }

      final strVal = rawVal?.toString().trim() ?? '';
      var matchedOption = strVal;
      if (ctrl.options.isNotEmpty) {
        final exact = ctrl.options.where(
          (o) => o.toLowerCase() == strVal.toLowerCase(),
        );
        if (exact.isNotEmpty) {
          matchedOption = exact.first;
        } else if (strVal.isNotEmpty) {
          final partial = ctrl.options.where(
            (o) =>
                o.toLowerCase().contains(strVal.toLowerCase()) ||
                strVal.toLowerCase().contains(o.toLowerCase()),
          );
          matchedOption = partial.isNotEmpty ? partial.first : ctrl.options.first;
        } else {
          matchedOption = ctrl.options.first;
        }
      }

      return ControlSetting(
        controlId: ctrl.id,
        label: ctrl.label,
        type: ctrl.type,
        selectedOption: matchedOption,
      );
    }).toList();
  }

  /// Deterministički generator tona koji mapira karakteristike pesme/žanra,
  /// arhitekturu pojačala (Clean Pedal-Platform vs High-Gain/Crunch) i režim
  /// glasnoće (Soba / Bina / Studio) na stvarne potenciometre korisnikove opreme.
  SongRigPreset buildAlgorithmicPreset({
    required String songQuery,
    required List<GearItem> guitars,
    required List<GearItem> amps,
    required List<GearItem> pedals,
    PlayingEnvironment environment = PlayingEnvironment.bedroom,
  }) {
    final profile = _analyzeSongProfile(songQuery);
    final effectiveAmps = amps.isEmpty
        ? <GearItem>[_kUnpluggedAcousticSpaceAmp]
        : amps;

    // 1. Izbor gitare: uzima u obzir da li pesma traži akustičnu/klasičnu/bas/ukulele ili električnu (Humbucker vs Single-Coil)
    final chosenGuitar = _selectBestGuitar(
      guitars,
      profile.prefersHumbucker,
      songQuery: songQuery,
    );

    // 2. Izbor pojačala i klasifikacija njegove arhitekture
    final chosenAmp = _selectBestAmp(effectiveAmps, profile, chosenGuitar);
    final ampArch = _classifyAmpArchitecture(chosenAmp);

    // 3. Izbor pedala iz kolekcije korisnika u skladu sa arhitekturom pojačala
    final chosenPedals = _selectBestPedals(pedals, profile, ampArch);

    // 4. Sklapanje Signal Chain niza (FX Loop za Delay/Reverb kada pojačalo radi u Crunch/Lead režimu)
    final useFxLoopForTimeEffects =
        ampArch != _AmpArchitecture.cleanPedalPlatform;
    final frontPedals = chosenPedals
        .where((p) => !(useFxLoopForTimeEffects && _isTimeBasedPedal(p)))
        .map((p) => p.fullName)
        .toList();
    final loopPedals = chosenPedals
        .where((p) => useFxLoopForTimeEffects && _isTimeBasedPedal(p))
        .map((p) => '${p.fullName} (FX Loop)')
        .toList();

    final signalChain = <String>[
      chosenGuitar.fullName,
      ...frontPedals,
      '${chosenAmp.fullName} (Input)',
      ...loopPedals,
    ];

    // 5. Kreiranje sekcija (Clean/Intro, Rhythm, Lead/Solo)
    final sections = <SongSectionPreset>[
      _buildSection(
        sectionName: profile.section1Title,
        description: profile.section1Desc,
        guitar: chosenGuitar,
        amp: chosenAmp,
        ampArch: ampArch,
        pedals: chosenPedals,
        stage: _ToneStage.cleanOrIntro,
        profile: profile,
        environment: environment,
      ),
      _buildSection(
        sectionName: profile.section2Title,
        description: profile.section2Desc,
        guitar: chosenGuitar,
        amp: chosenAmp,
        ampArch: ampArch,
        pedals: chosenPedals,
        stage: _ToneStage.rhythm,
        profile: profile,
        environment: environment,
      ),
      _buildSection(
        sectionName: profile.section3Title,
        description: profile.section3Desc,
        guitar: chosenGuitar,
        amp: chosenAmp,
        ampArch: ampArch,
        pedals: chosenPedals,
        stage: _ToneStage.leadSolo,
        profile: profile,
        environment: environment,
      ),
    ];

    final pedalNames = chosenPedals.isEmpty
        ? 'bez dodatnih pedala (direktno u pojačalo)'
        : 'uz ${chosenPedals.map((p) => p.fullName).join(', ')}';

    final gainStagingStrategy = _buildGainStagingExplanation(
      amp: chosenAmp,
      ampArch: ampArch,
      pedals: chosenPedals,
      profile: profile,
      environment: environment,
    );

    final inferredTempo = SongRigPreset.inferTempoAndMeter(
      songTitle: profile.songTitle,
      artist: profile.artist,
      genreOrVibe: profile.genre,
    );

    final gCheck = '${chosenGuitar.name} ${chosenGuitar.subType}'.toLowerCase();
    String effectiveTuning = profile.tuning;
    if (gCheck.contains('ukulele')) {
      effectiveTuning = 'GCEA Standard (Ukulele)';
    } else if (gCheck.contains('5-string') || gCheck.contains('5 žica')) {
      effectiveTuning = 'B Standard (BEADG - 5 žica)';
    } else if (gCheck.contains('bas')) {
      effectiveTuning = profile.tuning.toLowerCase().contains('drop d')
          ? 'Drop D (DADG - Bas)'
          : 'E Standard (EADG - Bas)';
    }

    return SongRigPreset(
      id: 'preset_${DateTime.now().millisecondsSinceEpoch}',
      songTitle: profile.songTitle,
      artist: profile.artist,
      genreOrVibe: profile.genre,
      tuning: effectiveTuning,
      tempoBpm: inferredTempo.bpm,
      timeSignature: inferredTempo.timeSignature,
      whyThisGear:
          'Iz tvoje kolekcije izabrana je gitara ${chosenGuitar.fullName} (${chosenGuitar.subType}) u kombinaciji sa pojačalom ${chosenAmp.fullName} $pedalNames. ${profile.whyReason}',
      gainStagingStrategy: gainStagingStrategy,
      playingTips: profile.playingTips,
      signalChain: signalChain,
      sections: sections,
      createdAt: DateTime.now(),
      playingEnvironment: environment,
      isAiGenerated: false,
    );
  }

  _AmpArchitecture _classifyAmpArchitecture(GearItem amp) {
    final text = '${amp.brand} ${amp.name} ${amp.subType}'.toLowerCase();
    if (text.contains('twin') ||
        text.contains('blues junior') ||
        text.contains('deluxe reverb') ||
        text.contains('hot rod') ||
        text.contains('princeton') ||
        text.contains('bassman') ||
        text.contains('jc-120') ||
        text.contains('jazz chorus') ||
        text.contains('clean')) {
      return _AmpArchitecture.cleanPedalPlatform;
    }
    if (text.contains('ac30') ||
        text.contains('ac15') ||
        text.contains('vox') ||
        text.contains('jcm800') ||
        text.contains('plexi') ||
        text.contains('tiny terror') ||
        text.contains('rocker 15')) {
      return _AmpArchitecture.crunchTube;
    }
    return _AmpArchitecture.multiChannelOrModeling;
  }

  String _buildGainStagingExplanation({
    required GearItem amp,
    required _AmpArchitecture ampArch,
    required List<GearItem> pedals,
    required _SongProfile profile,
    required PlayingEnvironment environment,
  }) {
    final hasDrivePedal = pedals.any(_isDrivePedal);
    String ampInteraction;
    switch (ampArch) {
      case _AmpArchitecture.cleanPedalPlatform:
        ampInteraction = hasDrivePedal
            ? 'Pošto je ${amp.fullName} čista "Pedal-Platform" osnova, pojačalo držimo na Clean/Edge-of-Breakup tački, dok kompletno zasićenje za ritam i solo dolazi iz drajv/distorzionih pedala ispred pojačala.'
            : '${amp.fullName} radi kao čista i dinamična osnova — za više zasićenja odvrni Volume/Gain na pojačalu i kontroliši čistoću Volume potenciometrom na gitari.';
      case _AmpArchitecture.crunchTube:
        ampInteraction = hasDrivePedal
            ? '${amp.fullName} pruža prirodan lampaški Crunch u izlaznom i predpojačivačkom stepenu, dok drajv pedala ispred ulaza radi kao "Clean/Mid Boost" (nizak Drive, visok Level) kako bi gurnula lampe u bogat sustain.'
            : 'Glavni karakter dolazi iz prirodnog lampaškog Crunch-a na ${amp.fullName}. Koristi Volume na gitari za prelaz između čistog uvoda i punog rifa.';
      case _AmpArchitecture.multiChannelOrModeling:
        ampInteraction = hasDrivePedal
            ? 'Pošto ${amp.fullName} poseduje sopstveni Crunch/Lead drajv kanal, glavnu distorziju pravi samo pojačalo, a Overdrive pedala ispred ulaza je podešena kao "Tight Boost" (Drive 1.5–2.5, Level 8.0–9.0) koji seče mutne basove i fokusira srednje tonove.'
            : 'Kompletno zasićenje dolazi iz predpojačala na ${amp.fullName} uz direktan prelaz između Clean i Crunch/Lead kanala.';
    }

    return '$ampInteraction ${environment.acousticGuideSr}';
  }

  GearItem _selectBestGuitar(
    List<GearItem> guitars,
    bool prefersHumbucker, {
    String songQuery = '',
  }) {
    final q = songQuery.toLowerCase();

    // Provera specifičnih instrumenata u upitu (ukulele, bas, klasična, akustična)
    if (q.contains('ukulele') || q.contains('uke') || q.contains('riptide')) {
      for (final g in guitars) {
        if ('${g.name} ${g.subType}'.toLowerCase().contains('ukulele')) {
          return g;
        }
      }
    }
    if (q.contains('bass') || q.contains('bas ') || q.contains('slap')) {
      for (final g in guitars) {
        if ('${g.name} ${g.subType}'.toLowerCase().contains('bas')) {
          return g;
        }
      }
    }
    if (q.contains('klasičn') ||
        q.contains('classical') ||
        q.contains('flamenco') ||
        q.contains('asturias') ||
        q.contains('najlon')) {
      for (final g in guitars) {
        final st = '${g.name} ${g.subType}'.toLowerCase();
        if (st.contains('klasičn') || st.contains('classical') || st.contains('najlon')) {
          return g;
        }
      }
    }
    if (q.contains('acoustic') ||
        q.contains('akustičn') ||
        q.contains('unplugged') ||
        q.contains('wonderwall') ||
        q.contains('tears in heaven')) {
      for (final g in guitars) {
        final st = '${g.name} ${g.subType}'.toLowerCase();
        if (st.contains('akustičn') || st.contains('acoustic') || st.contains('ozvučen')) {
          return g;
        }
      }
    }

    if (prefersHumbucker) {
      for (final g in guitars) {
        final st = '${g.brand} ${g.name} ${g.subType}'.toLowerCase();
        if (st.contains('bas')) continue;
        if (st.contains('hh') ||
            st.contains('humbucker') ||
            st.contains('kramer') ||
            st.contains('assault') ||
            st.contains('les paul') ||
            st.contains('sg') ||
            st.contains('hsh') ||
            st.contains('hss')) {
          return g;
        }
      }
    } else {
      // 1. Prvo potraži čistu Single-Coil gitaru (Strat / Tele)
      for (final g in guitars) {
        final st = '${g.brand} ${g.name} ${g.subType}'.toLowerCase();
        if (st.contains('bas') || st.contains('ukulele')) continue;
        if (st.contains('sss') ||
            st.contains('strat') ||
            st.contains('tele')) {
          return g;
        }
      }
      // 2. Ako korisnik nema Strat/Tele, potraži gitaru koja ima Coil-Split (npr. Kramer Assault FR, PRS) ili HSS/HSH
      for (final g in guitars) {
        final st = '${g.brand} ${g.name} ${g.subType}'.toLowerCase();
        if (st.contains('bas') || st.contains('ukulele')) continue;
        final hasCoilSplitCtrl = g.controls.any(
          (c) =>
              c.id.toLowerCase().contains('coil') ||
              c.label.toLowerCase().contains('split'),
        );
        if (hasCoilSplitCtrl ||
            st.contains('split') ||
            st.contains('single') ||
            st.contains('hss') ||
            st.contains('hsh')) {
          return g;
        }
      }
    }
    return guitars.first;
  }

  GearItem _selectBestAmp(
    List<GearItem> amps,
    _SongProfile profile, [
    GearItem? chosenGuitar,
  ]) {
    final gText = chosenGuitar == null
        ? ''
        : '${chosenGuitar.name} ${chosenGuitar.subType}'.toLowerCase();

    // Ako je izabrana bas gitara, traži bas pojačalo prvo
    if (gText.contains('bas')) {
      for (final a in amps) {
        final name = '${a.brand} ${a.name} ${a.subType}'.toLowerCase();
        if (name.contains('bas') ||
            name.contains('ampeg') ||
            name.contains('rumble') ||
            name.contains('markbass') ||
            name.contains('aguilar')) {
          return a;
        }
      }
    }

    // Ako je izabrana akustična, klasična ili ukulele, traži akustično ili modeling pojačalo
    if (gText.contains('akustičn') ||
        gText.contains('klasičn') ||
        gText.contains('ukulele') ||
        gText.contains('ozvučen')) {
      for (final a in amps) {
        final name = '${a.brand} ${a.name} ${a.subType}'.toLowerCase();
        if (name.contains('akustičn') ||
            name.contains('acoustic') ||
            name.contains('loudbox') ||
            name.contains('as50d') ||
            name.contains('unplugged') ||
            name.contains('katana') ||
            name.contains('thr') ||
            name.contains('spark')) {
          return a;
        }
      }
    }

    for (final a in amps) {
      final name = '${a.brand} ${a.name} ${a.subType}'.toLowerCase();
      if (profile.style == _ToneStyle.highGainMetal &&
          (name.contains('mesa') ||
              name.contains('peavey') ||
              name.contains('6505') ||
              name.contains('5150') ||
              name.contains('soldano') ||
              name.contains('marshall') ||
              name.contains('katana') ||
              name.contains('spark') ||
              name.contains('blackstar'))) {
        return a;
      }
      if (profile.style == _ToneStyle.britishCrunch &&
          (name.contains('marshall') ||
              name.contains('orange') ||
              name.contains('vox') ||
              name.contains('plexi') ||
              name.contains('katana') ||
              name.contains('thr'))) {
        return a;
      }
      if ((profile.style == _ToneStyle.cleanSparkle ||
              profile.style == _ToneStyle.bluesOverdrive) &&
          (name.contains('fender') ||
              name.contains('roland') ||
              name.contains('jc-120') ||
              name.contains('vox') ||
              name.contains('katana') ||
              name.contains('thr') ||
              name.contains('spark'))) {
        return a;
      }
    }
    return amps.first;
  }

  List<GearItem> _selectBestPedals(
    List<GearItem> pedals,
    _SongProfile profile,
    _AmpArchitecture ampArch,
  ) {
    final selected = <GearItem>[];

    GearItem? findByKeywords(List<String> kw) {
      for (final p in pedals) {
        final text = '${p.brand} ${p.name} ${p.subType}'.toLowerCase();
        if (kw.any((k) => text.contains(k))) return p;
      }
      return null;
    }

    // Compressor za clean/funk/Gilmour
    if (profile.style == _ToneStyle.cleanSparkle ||
        profile.style == _ToneStyle.ambientLead) {
      final comp = findByKeywords(['comp', 'keeley', 'cs-3', 'dyna']);
      if (comp != null) selected.add(comp);
    }

    // Izbor Drive / Distortion / Fuzz pedale prema arhitekturi pojačala:
    // - Ako imamo High-Gain pojačalo za metal/hard rock, prioritet ima Overdrive (TS9/SD-1) kao Tight Boost.
    // - Ako imamo Clean Pedal-Platform pojačalo (npr. Fender), prioritet za metal/grunge ima Distortion/RAT/Muff.
    if (profile.style == _ToneStyle.ambientLead) {
      final fuzzOrDist = findByKeywords(
        ['muff', 'fuzz', 'rat', 'ds-1', 'dist', 'ts9', 'sd-1', 'ocd'],
      );
      if (fuzzOrDist != null) selected.add(fuzzOrDist);
    } else if (profile.style == _ToneStyle.highGainMetal &&
        ampArch == _AmpArchitecture.multiChannelOrModeling) {
      final tightBoost = findByKeywords(
        [
          'ts9',
          'screamer',
          'sd-1',
          'klon',
          'tumnus',
          'soul food',
          'spark',
          'ep booster',
          'overdrive',
          'rat',
          'metal zone',
          'hm-2',
        ],
      );
      if (tightBoost != null) selected.add(tightBoost);
    } else if (profile.style == _ToneStyle.grungeAlt ||
        profile.style == _ToneStyle.highGainMetal ||
        ampArch == _AmpArchitecture.cleanPedalPlatform) {
      final dist = findByKeywords(
        [
          'ds-1',
          'rat',
          'muff',
          'dist',
          'metal zone',
          'hm-2',
          'ocd',
          'ts9',
          'sd-1',
          'bd-2',
          'od',
        ],
      );
      if (dist != null) selected.add(dist);
    } else {
      final od = findByKeywords(
        [
          'ts9',
          'screamer',
          'sd-1',
          'bd-2',
          'ocd',
          'klon',
          'tumnus',
          'soul food',
          'bluesbreaker',
          'morning glory',
          'overdrive',
        ],
      );
      if (od != null) selected.add(od);
    }

    // Modulation (Chorus / Phaser / Tremolo / Uni-Vibe / Flanger)
    final mod = findByKeywords(
      ['chorus', 'ce-2', 'small clone', 'phase', 'uni-vibe', 'vibe', 'flanger', 'tremolo'],
    );
    if (mod != null &&
        (profile.style == _ToneStyle.grungeAlt ||
            profile.style == _ToneStyle.cleanSparkle ||
            profile.style == _ToneStyle.ambientLead)) {
      selected.add(mod);
    }

    // Delay / Reverb
    final delay = findByKeywords(
      ['delay', 'dd-', 'carbon copy', 'memory man', 'flashback', 'dl4'],
    );
    if (delay != null) selected.add(delay);

    final reverb = findByKeywords(
      ['reverb', 'rv-', 'bluesky', 'hall of fame', 'hall'],
    );
    if (reverb != null && !selected.contains(reverb)) selected.add(reverb);

    return selected;
  }

  bool _isDrivePedal(GearItem pedal) {
    final pText = '${pedal.name} ${pedal.subType}'.toLowerCase();
    return pText.contains('overdrive') ||
        pText.contains('dist') ||
        pText.contains('fuzz') ||
        pText.contains('ts9') ||
        pText.contains('sd-1') ||
        pText.contains('bd-2') ||
        pText.contains('rat') ||
        pText.contains('muff') ||
        pText.contains('klon') ||
        pText.contains('ocd') ||
        pText.contains('metal zone') ||
        pText.contains('hm-2') ||
        pText.contains('soul food') ||
        pText.contains('morning glory') ||
        pText.contains('bluesbreaker') ||
        pText.contains('tumnus');
  }

  bool _isTimeBasedPedal(GearItem pedal) {
    final t = '${pedal.name} ${pedal.subType}'.toLowerCase();
    return t.contains('delay') || t.contains('reverb');
  }

  SongSectionPreset _buildSection({
    required String sectionName,
    required String description,
    required GearItem guitar,
    required GearItem amp,
    required _AmpArchitecture ampArch,
    required List<GearItem> pedals,
    required _ToneStage stage,
    required _SongProfile profile,
    required PlayingEnvironment environment,
  }) {
    // 1. Podesi gitaru za ovu sekciju
    final guitarSettings = guitar.controls.map((ctrl) {
      if (ctrl.type != ControlType.knob) {
        final opts = ctrl.options;
        final ctrlId = ctrl.id.toLowerCase();
        final ctrlLbl = ctrl.label.toLowerCase();

        // Ako gitara ima Push-Pull Coil-Split prekidač (npr. Kramer Assault FR, PRS Custom 24)
        if (ctrlId.contains('coil') ||
            ctrlId.contains('split') ||
            ctrlLbl.contains('coil') ||
            ctrlLbl.contains('split')) {
          final useSingleCoilSplit =
              stage == _ToneStage.cleanOrIntro || !profile.prefersHumbucker;
          final splitChoice = useSingleCoilSplit
              ? opts.firstWhere(
                  (o) =>
                      o.toLowerCase().contains('single') ||
                      o.toLowerCase().contains('split') ||
                      o.toLowerCase().contains('izvučen'),
                  orElse: () => opts.last,
                )
              : opts.firstWhere(
                  (o) =>
                      o.toLowerCase().contains('humbucker') ||
                      o.toLowerCase().contains('uvučen'),
                  orElse: () => opts.first,
                );
          return ControlSetting(
            controlId: ctrl.id,
            label: ctrl.label,
            type: ctrl.type,
            selectedOption: splitChoice,
          );
        }

        String chosen = opts.isNotEmpty ? opts.first : 'Bridge';
        if (stage == _ToneStage.cleanOrIntro && opts.isNotEmpty) {
          chosen = opts.lastWhere(
            (o) =>
                o.toLowerCase().contains('neck') ||
                o.toLowerCase().contains('rhythm') ||
                o.contains('4'),
            orElse: () => opts.last,
          );
        } else if (stage == _ToneStage.leadSolo && opts.isNotEmpty) {
          chosen = profile.prefersNeckForSolo
              ? opts.lastWhere(
                  (o) =>
                      o.toLowerCase().contains('neck') ||
                      o.toLowerCase().contains('rhythm'),
                  orElse: () => opts.first,
                )
              : opts.first;
        }
        return ControlSetting(
          controlId: ctrl.id,
          label: ctrl.label,
          type: ctrl.type,
          selectedOption: chosen,
        );
      }
      final id = ctrl.id.toLowerCase();
      double val = 8.5;
      if (id.contains('vol')) {
        val = stage == _ToneStage.cleanOrIntro
            ? 7.5
            : (stage == _ToneStage.rhythm ? 9.0 : 10.0);
      } else if (id.contains('tone')) {
        val = stage == _ToneStage.cleanOrIntro ? 8.0 : 7.5;
      }
      return ControlSetting(
        controlId: ctrl.id,
        label: ctrl.label,
        type: ctrl.type,
        numericValue: val,
      );
    }).toList();

    // 2. Podesi pojačalo uzimajući u obzir _AmpArchitecture i PlayingEnvironment
    final ampSettings = amp.controls.map((ctrl) {
      if (ctrl.type != ControlType.knob) {
        final opts = ctrl.options;
        final ctrlId = ctrl.id.toLowerCase();

        // Ako je u pitanju Power Control / Atenuator (npr. Boss Katana 0.5W / 25W / 50W)
        if (ctrlId.contains('power') || ctrl.label.toLowerCase().contains('power')) {
          String powerChoice = opts.first;
          if (environment == PlayingEnvironment.bedroom) {
            powerChoice = opts.firstWhere(
              (o) => o.contains('0.5') || o.toLowerCase().contains('low'),
              orElse: () => opts.first,
            );
          } else if (environment == PlayingEnvironment.stageBand) {
            powerChoice = opts.lastWhere(
              (o) => o.contains('50') || o.contains('100') || o.contains('25'),
              orElse: () => opts.last,
            );
          } else {
            powerChoice = opts.firstWhere(
              (o) => o.contains('0.5') || o.contains('25'),
              orElse: () => opts.first,
            );
          }
          return ControlSetting(
            controlId: ctrl.id,
            label: ctrl.label,
            type: ctrl.type,
            selectedOption: powerChoice,
          );
        }

        String chosen = opts.isNotEmpty ? opts.first : 'Clean';
        if (stage == _ToneStage.cleanOrIntro ||
            ampArch == _AmpArchitecture.cleanPedalPlatform) {
          chosen = opts.firstWhere(
            (o) =>
                o.toLowerCase().contains('clean') ||
                o.toLowerCase().contains('normal'),
            orElse: () => opts.first,
          );
        } else if (profile.style == _ToneStyle.highGainMetal) {
          chosen = opts.lastWhere(
            (o) =>
                o.toLowerCase().contains('lead') ||
                o.toLowerCase().contains('brown') ||
                o.toLowerCase().contains('od') ||
                o.toLowerCase().contains('modern') ||
                o.toLowerCase().contains('dirty'),
            orElse: () => opts.last,
          );
        } else if (profile.style == _ToneStyle.britishCrunch ||
            stage == _ToneStage.leadSolo) {
          chosen = opts.firstWhere(
            (o) =>
                o.toLowerCase().contains('crunch') ||
                o.toLowerCase().contains('top boost') ||
                o.toLowerCase().contains('dirty') ||
                o.toLowerCase().contains('lead'),
            orElse: () => opts.last,
          );
        }
        return ControlSetting(
          controlId: ctrl.id,
          label: ctrl.label,
          type: ctrl.type,
          selectedOption: chosen,
        );
      }

      final id = ctrl.id.toLowerCase();
      double val = 5.5;

      // Akustičke korekcije po okruženju (Soba vs Bina/Bend vs Studio)
      final double envGainDelta = environment == PlayingEnvironment.stageBand
          ? -0.5 // Na bini pri velikoj glasnoći treba manje preamp gaina za čitljivost
          : (environment == PlayingEnvironment.bedroom ? 0.5 : 0.0);
      final double envBassDelta = environment == PlayingEnvironment.stageBand
          ? -1.0 // Na bini režemo bas da ne guši bas gitaru i kick bubanj
          : 0.0;
      final double envMidDelta = environment == PlayingEnvironment.stageBand
          ? 1.0 // Srednji tonovi probijaju miks benda
          : 0.0;
      final double envTrebleDelta =
          environment == PlayingEnvironment.studioHeadphones
              ? -0.5 // Na slušalicama izbegavamo oštrinu visokih
              : 0.0;

      if (id.contains('gain')) {
        if (stage == _ToneStage.cleanOrIntro ||
            ampArch == _AmpArchitecture.cleanPedalPlatform) {
          val = 3.0;
        } else if (stage == _ToneStage.rhythm) {
          val = (profile.ampGain + envGainDelta).clamp(2.5, 9.0);
        } else {
          val = (profile.ampGain + 1.0 + envGainDelta).clamp(3.5, 9.5);
        }
      } else if (id.contains('bass')) {
        val = (profile.ampBass + envBassDelta).clamp(2.5, 8.5);
      } else if (id.contains('mid')) {
        final soloMidBoost = stage == _ToneStage.leadSolo ? 1.0 : 0.0;
        val = (profile.ampMid + soloMidBoost + envMidDelta).clamp(3.0, 9.5);
      } else if (id.contains('treb')) {
        val = (profile.ampTreble + envTrebleDelta).clamp(3.5, 8.5);
      } else if (id.contains('pres') || id.contains('cut')) {
        val = (profile.ampPresence + envTrebleDelta).clamp(3.0, 8.0);
      } else if (id.contains('rev')) {
        final studioRevBoost =
            environment == PlayingEnvironment.studioHeadphones ? 0.5 : 0.0;
        val = (stage == _ToneStage.leadSolo
                ? profile.ampReverb + 1.0 + studioRevBoost
                : profile.ampReverb + studioRevBoost)
            .clamp(1.5, 7.5);
      } else if (id.contains('master')) {
        val = environment == PlayingEnvironment.bedroom
            ? 3.0
            : (environment == PlayingEnvironment.stageBand ? 7.5 : 5.0);
      } else if (id.contains('vol')) {
        val = environment == PlayingEnvironment.bedroom
            ? 4.0
            : (environment == PlayingEnvironment.stageBand ? 7.0 : 5.5);
      }
      return ControlSetting(
        controlId: ctrl.id,
        label: ctrl.label,
        type: ctrl.type,
        numericValue: val,
      );
    }).toList();

    // 3. Podesi pedale prema Gain-Staging ulozi (Tight Boost vs Main Drive)
    final useFxLoop = ampArch != _AmpArchitecture.cleanPedalPlatform;
    final pedalSetups = pedals.map((pedal) {
      final pText = '${pedal.name} ${pedal.subType}'.toLowerCase();
      final isDrive = _isDrivePedal(pedal);
      final isDelay = pText.contains('delay');
      final isMod = pText.contains('chorus') || pText.contains('phase');

      // Da li drajv pedala radi kao Tight Clean Boost ispred već prljavog pojačala,
      // ili kao Glavni izvor distorzije ispred čistog (Pedal-Platform) pojačala?
      final bool actsAsTightBoost = isDrive &&
          ampArch != _AmpArchitecture.cleanPedalPlatform &&
          (profile.style == _ToneStyle.highGainMetal ||
              profile.style == _ToneStyle.britishCrunch);

      bool isActive = true;
      if (stage == _ToneStage.cleanOrIntro) {
        isActive = !isDrive; // U clean delu drajv pedale su ugašene
      } else if (stage == _ToneStage.rhythm) {
        if (profile.style == _ToneStyle.cleanSparkle) {
          isActive = !isDrive;
        } else if (actsAsTightBoost &&
            profile.style == _ToneStyle.britishCrunch) {
          // Kod klasičnog rock crunch-a ritam ide sa pojačala, a boost se pali za solo
          isActive = false;
        } else if (isDelay) {
          isActive = false; // Delay u ritmu ugašen da ne muti rif
        }
      } else if (stage == _ToneStage.leadSolo) {
        isActive = true; // U solu palimo drive/boost i delay
      }

      final pSettings = pedal.controls.map((ctrl) {
        if (ctrl.type != ControlType.knob) {
          return ControlSetting(
            controlId: ctrl.id,
            label: ctrl.label,
            type: ctrl.type,
            selectedOption:
                ctrl.options.isNotEmpty ? ctrl.options.first : 'On',
          );
        }
        final cid = ctrl.id.toLowerCase();
        double val = 5.0;
        if (isDrive) {
          if (cid.contains('drive') ||
              cid.contains('gain') ||
              cid.contains('dist') ||
              cid.contains('sustain')) {
            if (actsAsTightBoost) {
              // Tight Clean Boost pravilo: minimalan Drive (1.5–2.5), visok Level!
              val = stage == _ToneStage.leadSolo ? 2.5 : 1.5;
            } else {
              // Glavni drajv na čistom pojačalu (Pedal-Platform)
              val = stage == _ToneStage.leadSolo ? 7.5 : 6.0;
            }
          } else if (cid.contains('tone') || cid.contains('filter')) {
            val = actsAsTightBoost ? 6.5 : 5.5;
          } else if (cid.contains('level') ||
              cid.contains('vol') ||
              cid.contains('out')) {
            if (actsAsTightBoost) {
              val = stage == _ToneStage.leadSolo ? 9.0 : 8.0;
            } else {
              val = stage == _ToneStage.leadSolo ? 7.0 : 6.0;
            }
          }
        } else if (isDelay) {
          if (cid.contains('level') || cid.contains('mix')) {
            val = stage == _ToneStage.leadSolo ? 4.5 : 3.0;
          } else if (cid.contains('feed')) {
            val = 4.0;
          } else if (cid.contains('time')) {
            val = 5.5; // ~380-450ms
          }
        } else if (isMod) {
          val = 4.5;
        }
        return ControlSetting(
          controlId: ctrl.id,
          label: ctrl.label,
          type: ctrl.type,
          numericValue: val,
        );
      }).toList();

      String pedalTip;
      if (!isActive) {
        pedalTip = 'Isključena (Bypass) u ovoj sekciji pesme';
      } else if (actsAsTightBoost) {
        pedalTip =
            'Tight Boost režim: Nizak Drive i visok Level zatežu basove i guraju srednje tonove u prljavi kanal pojačala';
      } else if (isDrive) {
        pedalTip =
            'Glavni izvor saturacije ispred čistog/blago zasićenog pojačala';
      } else {
        pedalTip = 'Uključena za prostornu širinu i dubinu tona';
      }

      return GearSetup(
        gearId: pedal.id,
        gearName: pedal.fullName,
        category: GearCategory.pedal,
        subType: pedal.subType,
        isActive: isActive,
        placement: (useFxLoop && _isTimeBasedPedal(pedal))
            ? SignalPlacement.fxLoop
            : SignalPlacement.frontOfAmp,
        settings: pSettings,
        tip: pedalTip,
      );
    }).toList();

    return SongSectionPreset(
      sectionName: sectionName,
      description: description,
      guitarSetup: GearSetup(
        gearId: guitar.id,
        gearName: guitar.fullName,
        category: GearCategory.guitar,
        subType: guitar.subType,
        placement: SignalPlacement.guitar,
        settings: guitarSettings,
        tip: stage == _ToneStage.cleanOrIntro
            ? 'Nežniji trzaj blizu vrata gitare'
            : 'Čvrst trzaj i puna kontrola dinamike',
      ),
      ampSetup: GearSetup(
        gearId: amp.id,
        gearName: amp.fullName,
        category: GearCategory.amp,
        subType: amp.subType,
        placement: SignalPlacement.amp,
        settings: ampSettings,
        tip:
            'Baza zvuka (${environment.shortLabelSr}) podešena za ${sectionName.toLowerCase()}',
      ),
      pedalSetups: pedalSetups,
    );
  }

  _SongProfile _analyzeSongProfile(String query) {
    final q = query.toLowerCase().trim();

    if (q.contains('comfortably numb') ||
        q.contains('pink floyd') ||
        q.contains('shine on') ||
        q.contains('gilmour') ||
        q.contains('time')) {
      return const _SongProfile(
        songTitle: 'Comfortably Numb / Gilmour Lead',
        artist: 'Pink Floyd',
        genre: 'Progressive / Ambient Rock',
        tuning: 'E Standard (EADGBE)',
        style: _ToneStyle.ambientLead,
        prefersHumbucker: false,
        prefersNeckForSolo: false,
        ampGain: 3.5,
        ampBass: 6.0,
        ampMid: 5.5,
        ampTreble: 6.5,
        ampPresence: 6.0,
        ampReverb: 5.0,
        whyReason:
            'Gilmourov ton se zasniva na čistoj i glasnoj osnovi pojačala (Clean platforma), dok sav sustain i "violinski" karakter dolaze iz Fuzz/Distortion pedale uz dug analogni/digitalni Delay (~440ms).',
        playingTips:
            'Koristi široke, kontrolisane bendove (1 i 1.5 stepen) sa blagim vibratom na kraju note. Prvi solo ide na Neck magnetu sa manje drajva, a drugi (outro) solo na Bridge magnetu uz pun Fuzz/Distortion i Delay.',
        section1Title: 'Clean / Strofa (Arpeggio)',
        section1Desc:
            'Čist, topao i prostoran ton sa Chorus/Delay efektom bez drajv pedale na Neck magnetu.',
        section2Title: 'Prvi Solo (Melodični Lead)',
        section2Desc:
            'Neck magnet uz umereni Overdrive/Fuzz i prijatan eho za pevniji, zaobljen ton.',
        section3Title: 'Drugi Solo (Outro High Sustain)',
        section3Desc:
            'Prebaci na Bridge magnet, uključi pun Fuzz/Distortion i Delay za prepoznatljiv stadionski sustain.',
      );
    }

    if (q.contains('metallica') ||
        q.contains('puppets') ||
        q.contains('sandman') ||
        q.contains('megadeth') ||
        q.contains('iron maiden') ||
        q.contains('metal') ||
        q.contains('pantera')) {
      return _SongProfile(
        songTitle: query.trim(),
        artist: q.contains('metallica') ? 'Metallica' : 'Heavy / Thrash Metal',
        genre: 'Heavy / Thrash Metal',
        tuning: 'E Standard (EADGBE)',
        style: _ToneStyle.highGainMetal,
        prefersHumbucker: true,
        prefersNeckForSolo: false,
        ampGain: 8.0,
        ampBass: 7.0,
        ampMid: 3.5,
        ampTreble: 7.5,
        ampPresence: 7.0,
        ampReverb: 2.0,
        whyReason:
            'Za čvrst metal rif neophodan je Humbucker u bridge poziciji i "tight" high-gain zvuk sa blago spuštenim srednjim tonovima (mid-scoop). Overdrive pedala ispred pojačala radi kao Tight Boost (Drive 1.5, Level 8–9).',
        playingTips:
            'Precizan downpicking i čvrst palm-muting desnom rukom na kobilici. Smanji reverb u ritmu da brzi rifovi ostanu čitljivi.',
        section1Title: 'Clean Intro (Baladni uvod)',
        section1Desc:
            'Neck ili Middle magnet, kristalno čist kanal pojačala (uz blagi Chorus ako ga imaš).',
        section2Title: 'Tight Rhythm (Glavni Riff)',
        section2Desc:
            'Bridge Humbucker, High-Gain kanal, niski srednji (Mid ~3.5) i zategnut bas za udarac pri palm-mutingu.',
        section3Title: 'Lead Solo Boost',
        section3Desc:
            'Dodaj srednje tonove kroz Overdrive boost i uključi Delay u FX Loop-u za brzinu i prodornost kroz miks.',
      );
    }

    if (q.contains('sultans') ||
        q.contains('dire straits') ||
        q.contains('knopfler') ||
        q.contains('mayer') ||
        q.contains('hendrix') ||
        q.contains('little wing') ||
        q.contains('red hot') ||
        q.contains('californication') ||
        q.contains('snow') ||
        q.contains('under the bridge')) {
      return _SongProfile(
        songTitle: query.trim(),
        artist: q.contains('sultans')
            ? 'Dire Straits'
            : (q.contains('hendrix') ? 'Jimi Hendrix' : 'Clean / Blues Rock'),
        genre: 'Classic Clean / Blues Rock',
        tuning: 'E Standard (EADGBE)',
        style: _ToneStyle.cleanSparkle,
        prefersHumbucker: false,
        prefersNeckForSolo: true,
        ampGain: 3.5,
        ampBass: 5.5,
        ampMid: 6.5,
        ampTreble: 7.0,
        ampPresence: 6.5,
        ampReverb: 4.5,
        whyReason:
            'Ovaj ton traži staklasti, dinamičan single-coil karakter (pozicije 2, 4 ili 5 na Strat/Tele gitari) i pojačalo na samoj granici prelamanja (edge-of-breakup) uz kompresor i prirodni reverb.',
        playingTips:
            'Dinamika prstiju ili trzalice je ključna — kada okineš nežno ton je potpuno čist, a kada udariš jače pojačalo blago zareži.',
        section1Title: 'Glassy Clean (Ritam i akordi)',
        section1Desc:
            'Pozicija 4 (Neck + Middle) ili 2 (Bridge + Middle) za prepoznatljiv "quack" i kristalnu čistoću.',
        section2Title: 'Dynamic Breakup (Prelazi i filovi)',
        section2Desc:
            'Neck magnet sa Volume potenciometrom na 9–10 za topao, puniji odziv pri jačem okidanju.',
        section3Title: 'Expressive Solo',
        section3Desc:
            'Uključi blagi Overdrive / Boost da istakneš srednje frekvencije i produžiš sustain.',
      );
    }

    if (q.contains('nirvana') ||
        q.contains('teen spirit') ||
        q.contains('come as you are') ||
        q.contains('grunge') ||
        q.contains('foo fighters') ||
        q.contains('arctic monkeys')) {
      return _SongProfile(
        songTitle: query.trim(),
        artist: q.contains('nirvana') ? 'Nirvana' : 'Alternative / Grunge',
        genre: 'Grunge / Alternative Rock',
        tuning: 'E Standard / Eb Standard',
        style: _ToneStyle.grungeAlt,
        prefersHumbucker: true,
        prefersNeckForSolo: false,
        ampGain: 4.0,
        ampBass: 6.0,
        ampMid: 6.5,
        ampTreble: 6.5,
        ampPresence: 6.0,
        ampReverb: 3.0,
        whyReason:
            'Grunge se oslanja na dramatičan kontrast "tiho-glasno": potpuno čist uvod (često uz Chorus) koji eksplodira u sirovi Distortion (DS-1 / RAT) u refrenu.',
        playingTips:
            'Drži pojačalo relativno čisto u osnovi, a celo zasićenje u refrenu dobij jednim gaženjem Distortion pedale.',
        section1Title: 'Clean Verse (Strofa)',
        section1Desc:
            'Distorzija isključena! Čist ton sa uključenim Chorus efektom za vodeni, hipnotični uvod.',
        section2Title: 'Explosive Chorus (Refren)',
        section2Desc:
            'Ugasi Chorus i nagazi Distortion pedalu na Bridge magnetu za masivan zid zvuka.',
        section3Title: 'Melodic Solo',
        section3Desc:
            'Ostavi Distortion uključen (ili dodaj Chorus za širinu) i sviraj jednostavne, vokalne melodije.',
      );
    }

    return _SongProfile(
      songTitle: query.trim(),
      artist: 'Classic / Hard Rock',
      genre: 'Rock / Blues-Rock',
      tuning: 'E Standard (EADGBE)',
      style: _ToneStyle.britishCrunch,
      prefersHumbucker: true,
      prefersNeckForSolo: true,
      ampGain: 6.0,
      ampBass: 6.0,
      ampMid: 7.0,
      ampTreble: 6.5,
      ampPresence: 6.5,
      ampReverb: 3.5,
      whyReason:
          'Klasičan rock zvuk počiva na izraženim srednjim tonovima (Mid 6.5–7.5) i otvorenom Crunch kanalu pojačala koji reaguje na Volume potenciometar tvoje gitare.',
      playingTips:
          'Za uvod i strofu samo smanji Volume na gitari na ~6 da pročistiš ton, a za refren ga odvrni na 10.',
      section1Title: 'Rolled-Back Clean / Intro',
      section1Desc:
          'Smanji Volume na gitari na 6.5 na Neck magnetu kako bi dobio topao polu-čist ton bez menjanja kanala na pojačalu.',
      section2Title: 'Crunch Rhythm (Glavni Riff)',
      section2Desc:
          'Bridge magnet, Volume na gitari na 10, snažan britanski crunch sa istaknutim srednjim tonovima.',
      section3Title: 'Lead / Solo Boost',
      section3Desc:
          'Uključi Overdrive pedalu kao boost i blagi Delay da solo izađe ispred benda.',
    );
  }

  /// Automatski prepoznaje karakteristike, magnete/kolo, preklopnike (uključujući
  /// specijalne opcije poput Push-Pull Coil-Split) i stvarne fizičke potenciometre
  /// za bilo koji model gitare, pojačala ili pedale pomoću `gemini-flash-latest`.
  Future<GearItem> identifyGearSpecs({
    required String query,
    required GearCategory category,
    String? wizardTypeId,
    String? wizardTypeTitle,
    String? wizardSubtypeId,
    String? wizardSubtypeTitle,
    String? subTypeHint,
  }) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      throw Exception(I18nService.instance.enterBrandAndModelError);
    }

    final contextInfo = [
      if (wizardTypeTitle != null && wizardTypeTitle.isNotEmpty)
        'type="$wizardTypeTitle" ($wizardTypeId)',
      if (wizardSubtypeTitle != null && wizardSubtypeTitle.isNotEmpty)
        'subtype="$wizardSubtypeTitle" ($wizardSubtypeId)',
      if (subTypeHint != null && subTypeHint.trim().isNotEmpty)
        'currentType="${subTypeHint.trim()}"',
    ].join('; ');

    final langName = I18nService.instance.language.name;
    final prompt = '''
TASK: IDENTIFY
category: ${category.name}
query: "$trimmed"
${contextInfo.isNotEmpty ? 'hints: $contextInfo\n' : ''}lang: $langName''';

    final cacheKey =
        'identify|${category.name}|${trimmed.toLowerCase()}|${contextInfo.toLowerCase()}|$langName';
    final llmResult = await _callLlmStructured(
      prompt: prompt,
      cacheKey: cacheKey,
    );

    if (llmResult != null) {
      final parsed = llmResult.data;
      final controlsRaw = parsed['controls'] as List<dynamic>? ?? const [];
      final controls = controlsRaw
          .map((c) => GearControlSpec.fromJson(c as Map<String, dynamic>))
          .toList();

      if (controls.isNotEmpty) {
        final rawItem = GearItem(
          id: 'custom_ai_${DateTime.now().millisecondsSinceEpoch}',
          brand: parsed['brand'] as String? ?? '',
          name: parsed['name'] as String? ?? trimmed,
          category: category,
          subType: parsed['subType'] as String? ??
              category.label(I18nService.instance.language),
          description: parsed['description'] as String? ??
              '${llmResult.provider} prepoznate specifikacije i kontrole uređaja.',
          controls: controls,
          isCustom: true,
        );
        return _sanitizeIdentifiedGear(
          rawItem,
          query: trimmed,
          wizardTypeId: wizardTypeId,
          wizardSubtypeId: wizardSubtypeId,
          subTypeHint: subTypeHint,
        );
      }
    }

    final fallback = _buildFallbackIdentifiedGear(
      trimmed,
      category,
      wizardTypeId: wizardTypeId,
      wizardSubtypeId: wizardSubtypeId,
      subTypeHint: subTypeHint,
    );
    return _sanitizeIdentifiedGear(
      fallback,
      query: trimmed,
      wizardTypeId: wizardTypeId,
      wizardSubtypeId: wizardSubtypeId,
      subTypeHint: subTypeHint,
    );
  }

  /// Deterministički filter koji sprečava da AI (ili fallback) halucinira
  /// humbuckere, coil-split i potenciometre na klasičnim, akustičnim ili ukulele instrumentima.
  GearItem _sanitizeIdentifiedGear(
    GearItem item, {
    required String query,
    String? wizardTypeId,
    String? wizardSubtypeId,
    String? subTypeHint,
  }) {
    if (item.category != GearCategory.guitar) return item;

    final qLower = query.toLowerCase();
    final hintLower = (subTypeHint ?? '').toLowerCase();
    final subLower = item.subType.toLowerCase();
    final combined = '$qLower $hintLower $subLower ${wizardTypeId ?? ''} ${wizardSubtypeId ?? ''}'.toLowerCase();

    // Da li je eksplicitno u pitanju električna gitara tipa Les Paul Classic / Classic Vibe?
    final isExplicitElectricClassic = qLower.contains('les paul') ||
        qLower.contains('classic vibe') ||
        qLower.contains('classic player') ||
        qLower.contains('strat') ||
        qLower.contains('telecaster') ||
        qLower.contains('superstrat') ||
        wizardTypeId == 'el_guitar';

    // Detekcija klasične gitare (uključujući Musima Euro Classic, Alhambra, Cordoba, Yamaha C/CG...)
    final isClassicalByQuery = !isExplicitElectricClassic &&
        (qLower.contains('musima') ||
            qLower.contains('euro classic') ||
            qLower.contains('resonata') ||
            qLower.contains('klasičn') ||
            qLower.contains('klasicn') ||
            qLower.contains('classical') ||
            qLower.contains('najlon') ||
            qLower.contains('nylon') ||
            qLower.contains('flamenco') ||
            qLower.contains('cordoba') ||
            qLower.contains('córdoba') ||
            qLower.contains('alhambra') ||
            qLower.contains('admira') ||
            qLower.contains('kremona') ||
            qLower.contains('hora ') ||
            qLower.contains('hohner hc') ||
            RegExp(r'\byamaha\s+(c\d+|cg\w*|ntx\w*|ncx\w*)\b').hasMatch(qLower));

    final isClassical = wizardTypeId == 'classical_guitar' ||
        (wizardSubtypeId != null && wizardSubtypeId.startsWith('cls_')) ||
        isClassicalByQuery ||
        (!isExplicitElectricClassic &&
            (hintLower.contains('klasičn') || hintLower.contains('najlon')));

    // Detekcija ozvuke (preamp / piezo / electro)
    final hasElectroMarkers = wizardSubtypeId == 'cls_electro' ||
        wizardTypeId == 'acoustic_electro' ||
        (wizardSubtypeId != null && wizardSubtypeId.startsWith('eaco_')) ||
        wizardSubtypeId == 'uke_elec' ||
        qLower.contains('ozvučen') ||
        qLower.contains('ozvucen') ||
        qLower.contains('electro') ||
        qLower.contains('preamp') ||
        qLower.contains('piezo') ||
        qLower.contains('fishman') ||
        qLower.contains('ntx') ||
        qLower.contains('ncx') ||
        qLower.contains('apx') ||
        qLower.contains('stage') ||
        RegExp(r'\b\w+(ce|sce|eq)\b').hasMatch(qLower);

    if (isClassical) {
      if (hasElectroMarkers && wizardSubtypeId != 'cls_acoustic') {
        const targetSub = 'Ozvučena klasična gitara (Piezo + EQ)';
        return item.copyWith(
          subType: targetSub,
          description: _cleanHallucinatedDescription(
            item.description,
            fallback: 'Ozvučena klasična gitara sa najlonskim žicama i aktivnim piezo predpojačalom.',
          ),
          controls: defaultControlsForCustom(GearCategory.guitar, targetSub),
        );
      } else {
        const targetSub = 'Klasična gitara (Najlonske žice)';
        return item.copyWith(
          subType: targetSub,
          description: _cleanHallucinatedDescription(
            item.description,
            fallback: 'Tradicionalna klasična gitara sa najlonskim žicama, toplim koncertnim tonom i prirodnom akustičnom projekcijom.',
          ),
          controls: defaultControlsForCustom(GearCategory.guitar, targetSub),
        );
      }
    }

    // Detekcija Ukulelea
    final isUkulele = wizardTypeId == 'ukulele_inst' ||
        (wizardSubtypeId != null && wizardSubtypeId.startsWith('uke_')) ||
        combined.contains('ukulele') ||
        qLower.contains('kala ') ||
        qLower.contains('flight nus') ||
        qLower.contains('lanikai') ||
        qLower.contains('mahalo');

    if (isUkulele) {
      if (hasElectroMarkers && wizardSubtypeId != 'uke_aco') {
        const targetSub = 'Ukulele (Ozvučeni sa EQ)';
        return item.copyWith(
          subType: targetSub,
          description: _cleanHallucinatedDescription(
            item.description,
            fallback: 'Ozvučeni ukulele sa ugrađenim piezo predpojačalom i EQ kontrolama.',
          ),
          controls: defaultControlsForCustom(GearCategory.guitar, targetSub),
        );
      } else {
        const targetSub = 'Ukulele (Akustični Soprano/Concert)';
        return item.copyWith(
          subType: targetSub,
          description: _cleanHallucinatedDescription(
            item.description,
            fallback: 'Akustični ukulele sa najlonskim žicama i vedrim ostrvskim tonom.',
          ),
          controls: defaultControlsForCustom(GearCategory.guitar, targetSub),
        );
      }
    }

    // Detekcija Akustične gitare (Obična vs Ozvučena)
    final isAcousticByQuery = !isExplicitElectricClassic &&
        (qLower.contains('akustičn') ||
            qLower.contains('akusticn') ||
            qLower.contains('acoustic') ||
            qLower.contains('dreadnought') ||
            qLower.contains('auditorium') ||
            qLower.contains('martin d') ||
            qLower.contains('martin 000') ||
            qLower.contains('takamine') ||
            qLower.contains('taylor ') ||
            qLower.contains('gibson j-45') ||
            qLower.contains('fender cd-') ||
            qLower.contains('epiphone dr-') ||
            qLower.contains('cort earth') ||
            RegExp(r'\byamaha\s+(f310|fg\w*|fs\w*|apx\w*)\b').hasMatch(qLower));

    final isUnpluggedAcoustic = wizardTypeId == 'acoustic_unplugged' ||
        (wizardSubtypeId != null && wizardSubtypeId.startsWith('aco_')) ||
        (isAcousticByQuery && !hasElectroMarkers);

    if (isUnpluggedAcoustic) {
      final targetSub = wizardSubtypeId == 'aco_concert'
          ? 'Akustična gitara (Concert / OM)'
          : (wizardSubtypeId == 'aco_jumbo_12'
              ? 'Akustična gitara (Jumbo)'
              : 'Akustična gitara (Dreadnought)');
      return item.copyWith(
        subType: targetSub,
        description: _cleanHallucinatedDescription(
          item.description,
          fallback: 'Akustična gitara sa čeličnim žicama i prirodnom rezonancom drvenog korpusa.',
        ),
        controls: defaultControlsForCustom(GearCategory.guitar, targetSub),
      );
    }

    final isElectroAcoustic = wizardTypeId == 'acoustic_electro' ||
        (wizardSubtypeId != null && wizardSubtypeId.startsWith('eaco_')) ||
        (isAcousticByQuery && hasElectroMarkers);

    if (isElectroAcoustic) {
      const targetSub = 'Ozvučena akustična (Cutaway EQ)';
      return item.copyWith(
        subType: targetSub,
        description: _cleanHallucinatedDescription(
          item.description,
          fallback: 'Ozvučena akustična gitara sa piezo magnetom i aktivnim EQ predpojačalom.',
        ),
        controls: defaultControlsForCustom(GearCategory.guitar, targetSub),
      );
    }

    // Detekcija Bas gitare
    final isBass = wizardTypeId == 'bass_guitar' ||
        (wizardSubtypeId != null && wizardSubtypeId.startsWith('bass_')) ||
        qLower.contains('bass') ||
        qLower.contains('p-bass') ||
        qLower.contains('j-bass') ||
        qLower.contains('stingray') ||
        qLower.contains('soundgear');

    if (isBass) {
      // Ukloni eventualne halucinirane gitarske 5-way preklopnike ili coil-split
      final hasHallucinatedGuitarControls = item.controls.any(
        (c) =>
            c.id.toLowerCase().contains('coil') ||
            c.label.toLowerCase().contains('5-way') ||
            c.label.toLowerCase().contains('floyd'),
      );
      final targetSub = item.subType.toLowerCase().contains('bas')
          ? item.subType
          : (wizardSubtypeId == 'bass_jazz'
              ? 'Bas gitara (Jazz Dual Single-Coil)'
              : (wizardSubtypeId == 'bass_modern'
                  ? 'Bas gitara (Modern Active HH)'
                  : 'Bas gitara (Precision Split-Coil)'));
      if (hasHallucinatedGuitarControls || !item.subType.toLowerCase().contains('bas')) {
        return item.copyWith(
          subType: targetSub,
          controls: defaultControlsForCustom(GearCategory.guitar, targetSub),
        );
      }
    }

    return item;
  }

  String _cleanHallucinatedDescription(String desc, {required String fallback}) {
    final lower = desc.toLowerCase();
    if (lower.contains('humbucker') ||
        lower.contains('single-coil') ||
        lower.contains('coil-split') ||
        lower.contains('floyd rose') ||
        lower.contains('potenciomet') ||
        lower.contains('automatski prepoznata')) {
      return fallback;
    }
    return desc;
  }

  GearItem _buildFallbackIdentifiedGear(
    String rawQuery,
    GearCategory category, {
    String? wizardTypeId,
    String? wizardSubtypeId,
    String? subTypeHint,
  }) {
    final lower = rawQuery.toLowerCase();
    if (category == GearCategory.guitar &&
        (lower.contains('kramer') || lower.contains('assault') || lower.contains('assalut'))) {
      return kBuiltInGearCatalog
          .firstWhere((g) => g.id == 'gtr_kramer_assault_fr');
    }

    final parts = rawQuery.split(RegExp(r'\s+'));
    final brand = parts.length > 1 ? parts.first : 'Custom';
    final name =
        parts.length > 1 ? parts.sublist(1).join(' ') : rawQuery;

    String subType = (subTypeHint != null && subTypeHint.trim().isNotEmpty)
        ? subTypeHint.trim()
        : category.label(I18nService.instance.language);

    if (category == GearCategory.guitar) {
      if (wizardTypeId == 'classical_guitar' ||
          wizardSubtypeId == 'cls_acoustic' ||
          lower.contains('musima') ||
          lower.contains('euro classic') ||
          lower.contains('klasičn') ||
          lower.contains('classical') ||
          lower.contains('alhambra') ||
          lower.contains('cordoba') ||
          lower.contains('c40')) {
        subType = (wizardSubtypeId == 'cls_electro' || lower.contains('ozvučen') || lower.contains('ntx'))
            ? 'Ozvučena klasična gitara (Piezo + EQ)'
            : 'Klasična gitara (Najlonske žice)';
      } else if (wizardTypeId == 'acoustic_unplugged' ||
          (wizardSubtypeId != null && wizardSubtypeId.startsWith('aco_')) ||
          lower.contains('dreadnought') ||
          lower.contains('akustičn') ||
          lower.contains('acoustic')) {
        subType = 'Akustična gitara (Dreadnought)';
      } else if (wizardTypeId == 'acoustic_electro' ||
          (wizardSubtypeId != null && wizardSubtypeId.startsWith('eaco_')) ||
          lower.contains('ozvučen')) {
        subType = 'Ozvučena akustična (Cutaway EQ)';
      } else if (wizardTypeId == 'ukulele_inst' ||
          (wizardSubtypeId != null && wizardSubtypeId.startsWith('uke_')) ||
          lower.contains('ukulele')) {
        subType = (wizardSubtypeId == 'uke_elec' || lower.contains('eq'))
            ? 'Ukulele (Ozvučeni sa EQ)'
            : 'Ukulele (Akustični Soprano/Concert)';
      } else if (wizardTypeId == 'bass_guitar' ||
          (wizardSubtypeId != null && wizardSubtypeId.startsWith('bass_')) ||
          lower.contains('bass') ||
          lower.contains('bas ')) {
        subType = wizardSubtypeId == 'bass_jazz'
            ? 'Bas gitara (Jazz Dual Single-Coil)'
            : (wizardSubtypeId == 'bass_modern'
                ? 'Bas gitara (Modern Active HH)'
                : 'Bas gitara (Precision Split-Coil)');
      } else if (lower.contains('strat') || lower.contains('sss')) {
        subType = 'Single-Coil (SSS)';
      } else if (lower.contains('tele')) {
        subType = 'Single-Coil (SS) Tele';
      } else if (lower.contains('hss')) {
        subType = 'HSS Superstrat';
      } else if (lower.contains('split') || lower.contains('tap')) {
        subType = 'HH + Coil-Split';
      } else {
        subType = 'Dual Humbucker (HH)';
      }
    } else if (category == GearCategory.pedal) {
      if (lower.contains('delay') || lower.contains('echo')) {
        subType = 'Delay';
      } else if (lower.contains('dist') || lower.contains('metal')) {
        subType = 'Distortion';
      } else if (lower.contains('fuzz') || lower.contains('muff')) {
        subType = 'Fuzz';
      } else if (lower.contains('chorus') || lower.contains('phase')) {
        subType = 'Modulation';
      } else {
        subType = 'Overdrive';
      }
    } else {
      if (wizardTypeId == 'amp_acoustic_cat' || lower.contains('acoustic') || lower.contains('akustičn')) {
        subType = 'Akustično pojačalo (Acoustic Combo)';
      } else if (wizardTypeId == 'amp_bass_cat' || lower.contains('bass') || lower.contains('ampeg') || lower.contains('rumble')) {
        subType = 'Bas pojačalo (Bass Combo)';
      } else {
        subType = 'Combo / Head Amp';
      }
    }

    return GearItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      brand: brand,
      name: name,
      category: category,
      subType: subType,
      description: 'Prepoznata konfiguracija uređaja ($subType).',
      controls: defaultControlsForCustom(category, subType),
      isCustom: true,
    );
  }
}

enum _ToneStyle {
  cleanSparkle,
  bluesOverdrive,
  britishCrunch,
  grungeAlt,
  ambientLead,
  highGainMetal,
}

enum _ToneStage {
  cleanOrIntro,
  rhythm,
  leadSolo,
}

class _SongProfile {
  const _SongProfile({
    required this.songTitle,
    required this.artist,
    required this.genre,
    required this.tuning,
    required this.style,
    required this.prefersHumbucker,
    required this.prefersNeckForSolo,
    required this.ampGain,
    required this.ampBass,
    required this.ampMid,
    required this.ampTreble,
    required this.ampPresence,
    required this.ampReverb,
    required this.whyReason,
    required this.playingTips,
    required this.section1Title,
    required this.section1Desc,
    required this.section2Title,
    required this.section2Desc,
    required this.section3Title,
    required this.section3Desc,
  });

  final String songTitle;
  final String artist;
  final String genre;
  final String tuning;
  final _ToneStyle style;
  final bool prefersHumbucker;
  final bool prefersNeckForSolo;
  final double ampGain;
  final double ampBass;
  final double ampMid;
  final double ampTreble;
  final double ampPresence;
  final double ampReverb;
  final String whyReason;
  final String playingTips;
  final String section1Title;
  final String section1Desc;
  final String section2Title;
  final String section2Desc;
  final String section3Title;
  final String section3Desc;
}

const String _v2AgentInstruction = '''
You are an expert guitar technician, boutique amplifier builder, and studio audio engineer.
Return ONLY a single compact, minified single-line JSON object (no markdown fences, no indentation, no newlines, no preamble, no trailing text).

# TASK: PRESET
Given song query, playing environment (`bedroom` | `stageBand` | `studioHeadphones`), output language (`en` | `sr` | `de` | `fr` | `es`), and compact gear manifest (`guitars`, `amps`, `pedals`, where controls are `id` or `id:Label` for 0-10 knobs and `id:Label[opt1|opt2]` for selectors/switches):
1. Select the best guitar, amp, and pedals ONLY from the provided manifest.
2. In `settings`, map ONLY valid `controlId` keys from that item's controls: numbers 0.0-10.0 (step 0.5) for knobs, or an exact option string from `[...]` for selectors/switches. Actively use `coil_split` when available (`Single-Coil` for clean/funk/blues, `Humbucker` for rock/metal).
3. Gain staging: On channel-switching/high-gain/modeling amps, get rhythm drive from the amp preamp and use overdrive pedals as a tight clean boost in front (`drive` 1.0-2.5, `level` 8.0-9.5); put delay/reverb in `fxLoop` (`placement:"fxLoop"`). On clean pedal-platform amps, get drive from distortion/fuzz/OD pedals and put all pedals `frontOfAmp`.
4. Environment: `bedroom` -> low Master (2.5-4.0), `0.5W` if available, subtle Fletcher-Munson Bass/Treble lift; `stageBand` -> higher Master (6.5-8.0), `50W`/`100W`, boosted Mids (6.5-8.0), controlled Bass, slightly lower Gain; `studioHeadphones` -> balanced EQ, moderate Presence/Treble (4.5-5.5), richer Delay/Reverb.
5. Create 3 sections (e.g. Clean/Intro, Rhythm/Riff, Lead/Solo). In section 1, include ALL controls for guitar, amp, and active pedals. In sections 2 and 3, include ONLY controls that changed from the previous section (unchanged controls are inherited). In each section's `pedals` array, include ONLY active pedals for that section in signal order.
6. Keep descriptive text (`whyThisGear`, `gainStagingStrategy`, `playingTips`, `sectionName`, `description`, optional `tip`) concise (1-2 short sentences) in the requested output language (`sr` = Serbian Latin script).

Exact JSON shape for TASK: PRESET:
{"songTitle":"","artist":"","genreOrVibe":"","tuning":"","tempoBpm":120,"timeSignature":"4/4","whyThisGear":"","gainStagingStrategy":"","playingTips":"","sections":[{"sectionName":"","description":"","guitar":{"id":"","settings":{"ctrl":5.0}},"amp":{"id":"","settings":{"ctrl":5.0}},"pedals":[{"id":"","placement":"frontOfAmp","settings":{"ctrl":5.0}}]}]}
Optional short `tip` string on `guitar`, `amp`, or a pedal only when essential.

# TASK: IDENTIFY
Given category (`guitar` | `amp` | `pedal`), item query, optional wizard hints, and output language:
1. Never hallucinate pickups, pots, or coil-split on unplugged classical, acoustic, or ukulele instruments. Unplugged classical -> `subType` "Klasična gitara (Najlonske žice)", controls `picking_pos` (selector), `articulation` (selector), `dynamics` (knob). Electro-acoustic/classical -> Piezo + Preamp EQ controls only (`Preamp Volume`, `Bass`, `Middle`, `Treble`). Bass -> bass controls only. Electric guitar -> accurate pickup config, selector, and real pots.
2. Write `description` (1 short sentence) in the requested output language (`sr` = Serbian Latin script).

Exact JSON shape for TASK: IDENTIFY:
{"brand":"","name":"","subType":"","description":"","controls":[{"id":"","label":"","type":"knob|selector|switchToggle","options":[]}]}
''';
