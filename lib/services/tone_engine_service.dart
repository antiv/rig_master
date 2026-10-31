import 'dart:convert';
import 'dart:io' show Platform;

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../constants/gear_catalog.dart';
import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import 'i18n_service.dart';

const String _mateBaseUrlEnv = String.fromEnvironment(
  'MATE_BASE_URL',
  defaultValue: 'http://localhost:8000',
);
const String _matePatEnv = String.fromEnvironment('MATE_PAT');
const String _mateTokenEnv = String.fromEnvironment('MATE_TOKEN');
const String _mateAgentNameEnv = String.fromEnvironment(
  'MATE_AGENT_NAME',
  defaultValue: 'rig_master_agent',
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
    _mateAgentNameEnv.trim().isEmpty ? 'rig_master_agent' : _mateAgentNameEnv.trim();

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
    AppLanguage language = AppLanguage.sr,
  }) async {
    final guitars =
        availableGear.where((g) => g.category == GearCategory.guitar).toList();
    final userAmps =
        availableGear.where((g) => g.category == GearCategory.amp).toList();
    final pedals =
        availableGear.where((p) => p.category == GearCategory.pedal).toList();

    final hasAcousticInst = guitars.any(isUnpluggedCapableInstrument);
    final amps = (userAmps.isEmpty && hasAcousticInst)
        ? <GearItem>[_kUnpluggedAcousticSpaceAmp]
        : userAmps;

    if (guitars.isEmpty || amps.isEmpty) {
      throw Exception(
        'Dodaj bar jednu gitaru i jedno pojačalo u "Moja oprema" pre traženja tona.',
      );
    }

    final aiPreset = await _generateWithLlmCascade(
      songQuery: songQuery,
      guitars: guitars,
      amps: amps,
      pedals: pedals,
      environment: environment,
      language: language,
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

  /// Jedinstveni poziv ka aktivnom LLM-u po prioritetu:
  /// 1) MATE (`/v1/chat/completions`) -> 2) Gemini (`gemini-flash-latest`) -> null (lokalni fallback)
  Future<({Map<String, dynamic> data, String provider})?> _callLlmStructured({
    required String prompt,
    required Map<String, dynamic> schema,
  }) async {
    // 1. Prvi prioritet: MATE platforma (ako je podešen MATE_PAT ili MATE_TOKEN)
    final mateToken = _activeMateToken;
    if (mateToken.isNotEmpty) {
      try {
        final parsed = await _callMateEndpoint(
          token: mateToken,
          prompt: prompt,
          schema: schema,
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
          schema: schema,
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

  Future<Map<String, dynamic>?> _callMateEndpoint({
    required String token,
    required String prompt,
    required Map<String, dynamic> schema,
  }) async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );

    // Jedinstveni session prefix sprečava mešanje sesija na MATE ADK serveru
    final sessionTag = '[session: rig_${DateTime.now().microsecondsSinceEpoch}]';
    final fullContent = '''
$sessionTag
$prompt

OBAVEZAN FORMAT ODGOVORA:
Vrati ISKLJUČIVO validan JSON objekat (bez markdown ```json blokova i bez dodatnog teksta) koji striktno prati sledeću JSON šemu:
${jsonEncode(schema)}
''';

    final response = await dio.post<Map<String, dynamic>>(
      '$_activeMateBaseUrl/v1/chat/completions',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ),
      data: {
        'model': _activeMateAgent,
        'messages': [
          {'role': 'user', 'content': fullContent},
        ],
        'stream': false,
      },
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
    required Map<String, dynamic> schema,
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
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'responseMimeType': 'application/json',
          'responseSchema': schema,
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

  Future<SongRigPreset?> _generateWithLlmCascade({
    required String songQuery,
    required List<GearItem> guitars,
    required List<GearItem> amps,
    required List<GearItem> pedals,
    required PlayingEnvironment environment,
    required AppLanguage language,
  }) async {
    final gearManifest = {
      'guitars': guitars.map((g) => g.toJson()).toList(),
      'amps': amps.map((a) => a.toJson()).toList(),
      'pedals': pedals.map((p) => p.toJson()).toList(),
    };

    final langRule = switch (language) {
      AppLanguage.en =>
        'Write all descriptions (whyThisGear, gainStagingStrategy, playingTips, section names, and tips) in clear, professional English.',
      AppLanguage.de =>
        'Schreibe alle Beschreibungen (whyThisGear, gainStagingStrategy, playingTips, Sektionsnamen und Tipps) auf professionellem Deutsch.',
      AppLanguage.fr =>
        'Rédigez toutes les descriptions (whyThisGear, gainStagingStrategy, playingTips, noms de sections et conseils) en français professionnel.',
      AppLanguage.es =>
        'Escribe todas las descripciones (whyThisGear, gainStagingStrategy, playingTips, nombres de sección y consejos) en español claro y profesional.',
      AppLanguage.sr =>
        'Sve opise (whyThisGear, gainStagingStrategy, playingTips, description, tip) piši na jasnom srpskom jeziku (latinica).',
    };

    final prompt = '''
Ti si vrhunski gitarski tehničar i studijski inženjer zvuka.
Korisnik želi da odsvira pesmu / dobije zvuk: "$songQuery".
Režim glasnoće i okruženje u kom korisnik svira: "${environment.fullTitleSr}" (${environment.acousticGuideSr}).

Korisnik poseduje ISKLJUČIVO sledeću opremu (JSON sa tačnim fizičkim kontrolama svakog uređaja):
${jsonEncode(gearManifest)}

OBAVEZNA PRAVILA ZA GAIN-STAGING I AKUSTIKU:
1. Izaberi NAJBOLJU gitaru i NAJBOLJE pojačalo iz korisnikove liste za ovu pesmu, kao i odgovarajuće pedale.
2. Za svaku izabranu opremu koristi ISKLJUČIVO njene stvarne kontrole (`controls` lista tog uređaja):
   - Za `knob` tip kontrole: daj `numericValue` od 0.0 do 10.0 (korak 0.5).
   - Za `selector` ili `switchToggle` tip kontrole: u `selectedOption` upiši jednu od ponuđenih opcija iz `options` tog uređaja.
   - Ako gitara poseduje `Coil-Split` / `Coil Tap` (Push/Pull) kontrolu (npr. Kramer Assault FR, PRS Custom 24), aktivno je koristi: za čiste (Clean/Arpeggio), funk, blues ili Strat-stil deonice izaberi `Single-Coil` (izvučen pot), a za čvrst rock/metal rif i masni solo izaberi `Humbucker` (uvučen pot).
3. INTERAKCIJA POJAČALA I DRAJV PEDALA (Gain-Staging):
   - Ako izabrano pojačalo ima sopstveni Crunch / Lead / High-Gain / Brown kanal (npr. Boss Katana, Marshall DSL/JCM800, Mesa, Peavey 6505, Orange, Blackstar), glavni ritam drajv pravi na pojačalu, a Overdrive pedalu (npr. Tube Screamer TS9, SD-1, Klon) koristi kao TIGHT CLEAN BOOST ispred pojačala (`Drive: 1.0–2.5`, `Level: 8.0–9.5`, `Tone: 6.0–7.0`) za zatezanje basova i solo fokus.
   - Ako izabrano pojačalo NEMA high-gain kanal (npr. Fender Twin Reverb, Blues Junior), drži pojačalo na Clean / Edge-of-Breakup, a glavnu distorziju/fuz dobij iz Distortion/Fuzz/Overdrive pedale (`Distortion/Drive/Sustain: 6.5–8.5`).
   - Vremenske efekte (Delay, Reverb) stavi u `fxLoop` ako pojačalo koristi svoj drajv, ili u `frontOfAmp` ako je pojačalo čisto.
4. PRILAGOĐAVANJE REŽIMU GLASNOĆE ("${environment.shortLabelSr}"):
   - Za "Soba (Tiho)": postavi niži Master Volume (npr. 2.5–4.0) i ako pojačalo ima Power Control/Attenuator (npr. Boss Katana) izaberi `0.5W`. Blago kompenzuj Bass i Treble za tiho slušanje.
   - Za "Bina / Bend": postavi viši Master Volume (6.5–8.0) i `50W` ili `100W`, pojačaj srednje tonove (`Middle: 6.5–8.0`), blago spusti Gain za bolju definiciju i smanji Bass da se ne sudara sa basistom.
   - Za "Slušalice / Studio": postavi umeren Presence/Treble (4.5–5.5) da ne para uši na slušalicama i obogati prostornu sliku (Delay/Reverb).
5. Kreiraj 3 sekcije pesme (npr. "Clean / Uvod", "Ritam / Riff", "Lead / Solo") prilagođene konkretnoj pesmi.
6. Odredi tačan ili preporučeni tempo numere u BPM (`tempoBpm`, ceo broj između 40 i 240) i takt (`timeSignature`, npr. "4/4", "3/4", "6/8", "12/8"), kao i odgovarajući štim (`tuning`) za izabrani instrument.
7. $langRule
''';

    final llmResult = await _callLlmStructured(
      prompt: prompt,
      schema: _geminiResponseSchema,
    );
    if (llmResult == null) return null;

    final parsed = llmResult.data;
    final sectionsRaw = parsed['sections'] as List<dynamic>? ?? const [];
    if (sectionsRaw.isEmpty) return null;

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
      signalChain: (parsed['signalChain'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      sections: sectionsRaw
          .map((s) => SongSectionPreset.fromJson(s as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.now(),
      playingEnvironment: environment,
      isAiGenerated: true,
      aiProvider: llmResult.provider,
    );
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
      throw Exception('Unesi naziv marke i modela (npr. Kramer Assault FR).');
    }

    final contextInfo = [
      if (wizardTypeTitle != null && wizardTypeTitle.isNotEmpty)
        'Izabrana vrsta u čarobnjaku: "$wizardTypeTitle" (id: $wizardTypeId)',
      if (wizardSubtypeTitle != null && wizardSubtypeTitle.isNotEmpty)
        'Izabrani podtip u čarobnjaku: "$wizardSubtypeTitle" (id: $wizardSubtypeId)',
      if (subTypeHint != null && subTypeHint.trim().isNotEmpty)
        'Trenutni tip u formi: "${subTypeHint.trim()}"',
    ].join('\n');

    final llmResult = await _callLlmStructured(
      prompt: '''
Ti si vrhunski stručnjak za muzičke instrumente (klasične, akustične, ozvučene akustične, električne i bas gitare, ukulele), pojačala i efekt pedale.
Korisnik unosi komad opreme u kategoriji "${category.labelSr}": "$trimmed".
${contextInfo.isNotEmpty ? '\nKONTEKST KOJI JE KORISNIK VEĆ IZABRAO:\n$contextInfo\n' : ''}
STRIKTNA PRAVILA PROTIV HALUCINACIJA (OBAVEZNO POŠTUJ):
1. Ako je instrument KLASIČNA GITARA bez elektronike (npr. Musima Classic / Euro Classic, Yamaha C40/CG, Alhambra, Córdoba C5, Hora, Admira, Kremona, Hohner HC06) ili je u kontekstu izabrana klasična/akustična gitara bez ozvuke:
   - ZABRANJENO je izmišljati magnete (Humbucker, Single-Coil, P-90), Coil-Split ili elektronske potenciometre (Volume, Tone)!
   - `subType` MORA biti "Klasična gitara (Najlonske žice)" (za klasičnu) ili "Akustična gitara (Dreadnought)" / "Akustična gitara (Concert / OM)" (za akustičnu sa čeličnim žicama).
   - `controls` za neozvučenu klasičnu/akustičnu gitaru i ukulele MORAJU biti isključivo akustični parametri sviranja:
     * `id: "picking_pos"`, `label: "Pozicija desne ruke (Otvor vs Kobilica)"`, `type: "selector"`, `options: ["Dolce / Tasto (Iznad vrata - toplo)", "Normale (Iznad otvora - balansirano)", "Ponticello (Blizu kobilice - oštro)"]`
     * `id: "attack_style"`, `label: "Tehnika okidanja (Prsti / Nokti)"`, `type: "selector"`, `options: ["Apoyando (Pun solo udarac)", "Tirando (Slobodni prsti - arpeđo)", "Strumming (Ritam / Akordi)"]`
     * `id: "dynamics"`, `label: "Dinamika / Projekcija (0-10)"`, `type: "knob"`
2. Ako je instrument OZVUČENA AKUSTIČNA ili OZVUČENA KLASIČNA gitara (samo kada model stvarno ima preamp/piezo, npr. CE, SCE, NTX, NCX, APX, Stage, EQ) ili je korisnik izabrao ozvučenu kategoriju:
   - ZABRANJENO je stavljati Humbucker / Single-Coil preklopnike ili Coil-Split!
   - `subType` je "Ozvučena akustična (Piezo + Preamp EQ)" ili "Ozvučena klasična gitara (Piezo + EQ)".
   - `controls` su kontrole ugrađenog predpojačala (`Preamp Volume`, `Bass`, `Middle`, `Treble`).
3. Ako je instrument BAS GITARA (Precision, Jazz Bass, StingRay, Ibanez SR, Yamaha BB...):
   - `subType` mora počinjati sa "Bas gitara (...)".
   - Navedi stvarne bas kontrole (`Master Volume`, `Master Tone`, `Pickup Blend` ili aktivni EQ), bez gitarskih 5-way preklopnika.
4. Samo za ELEKTRIČNE GITARE navedi tačnu konfiguraciju magneta (`Single-Coil (SSS)`, `HSS`, `Dual Humbucker (HH)`, `HH + Push/Pull Coil-Split`), preklopnik magneta i stvarne fizičke potenciometre tog modela.
5. Za pojačala i pedale navedi tačan `subType` i stvarne fizičke kontrole na tom modelu.
6. Napiši kratak, tačan `description` na srpskom jeziku (latinica, 1 rečenica).
''',
      schema: _geminiGearIdentifySchema,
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

const Map<String, dynamic> _geminiResponseSchema = {
  'type': 'OBJECT',
  'properties': {
    'songTitle': {'type': 'STRING'},
    'artist': {'type': 'STRING'},
    'genreOrVibe': {'type': 'STRING'},
    'tuning': {'type': 'STRING'},
    'tempoBpm': {'type': 'INTEGER'},
    'timeSignature': {'type': 'STRING'},
    'whyThisGear': {'type': 'STRING'},
    'gainStagingStrategy': {'type': 'STRING'},
    'playingTips': {'type': 'STRING'},
    'signalChain': {
      'type': 'ARRAY',
      'items': {'type': 'STRING'},
    },
    'sections': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'sectionName': {'type': 'STRING'},
          'description': {'type': 'STRING'},
          'guitarSetup': _gearSetupSchema,
          'ampSetup': _gearSetupSchema,
          'pedalSetups': {
            'type': 'ARRAY',
            'items': _gearSetupSchema,
          },
        },
        'required': ['sectionName', 'description', 'guitarSetup', 'ampSetup'],
      },
    },
  },
  'required': [
    'songTitle',
    'artist',
    'genreOrVibe',
    'tuning',
    'whyThisGear',
    'gainStagingStrategy',
    'playingTips',
    'signalChain',
    'sections',
  ],
};

const Map<String, dynamic> _gearSetupSchema = {
  'type': 'OBJECT',
  'properties': {
    'gearId': {'type': 'STRING'},
    'gearName': {'type': 'STRING'},
    'category': {'type': 'STRING'},
    'subType': {'type': 'STRING'},
    'isActive': {'type': 'BOOLEAN'},
    'placement': {'type': 'STRING'},
    'tip': {'type': 'STRING'},
    'settings': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'controlId': {'type': 'STRING'},
          'label': {'type': 'STRING'},
          'type': {'type': 'STRING'},
          'numericValue': {'type': 'NUMBER'},
          'selectedOption': {'type': 'STRING'},
        },
        'required': ['controlId', 'label', 'type'],
      },
    },
  },
  'required': ['gearId', 'gearName', 'category', 'settings'],
};

const Map<String, dynamic> _geminiGearIdentifySchema = {
  'type': 'OBJECT',
  'properties': {
    'brand': {'type': 'STRING'},
    'name': {'type': 'STRING'},
    'subType': {'type': 'STRING'},
    'description': {'type': 'STRING'},
    'controls': {
      'type': 'ARRAY',
      'items': {
        'type': 'OBJECT',
        'properties': {
          'id': {'type': 'STRING'},
          'label': {'type': 'STRING'},
          'type': {
            'type': 'STRING',
            'enum': ['knob', 'selector', 'switchToggle'],
          },
          'options': {
            'type': 'ARRAY',
            'items': {'type': 'STRING'},
          },
        },
        'required': ['id', 'label', 'type'],
      },
    },
  },
  'required': ['brand', 'name', 'subType', 'description', 'controls'],
};
