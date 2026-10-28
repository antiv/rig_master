import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';

const String _geminiApiKey = String.fromEnvironment('GEMINI_API_KEY');
const String _geminiModel = 'gemini-2.5-flash';

/// Servis koji na osnovu korisnikove opreme i željene pesme bira optimalnu
/// gitaru, pojačalo i pedale, određuje redosled povezivanja (Signal Chain)
/// i precizne vrednosti svih potenciometara po sekcijama pesme.
class ToneEngineService {
  Future<SongRigPreset> generatePreset({
    required String songQuery,
    required List<GearItem> availableGear,
  }) async {
    final guitars =
        availableGear.where((g) => g.category == GearCategory.guitar).toList();
    final amps =
        availableGear.where((g) => g.category == GearCategory.amp).toList();
    final pedals =
        availableGear.where((g) => g.category == GearCategory.pedal).toList();

    if (guitars.isEmpty || amps.isEmpty) {
      throw Exception(
        'Dodaj bar jednu gitaru i jedno pojačalo u "Moja oprema" pre traženja tona.',
      );
    }

    // Pokušaj AI generisanje ako postoji API ključ
    if (_geminiApiKey.isNotEmpty) {
      try {
        final aiPreset = await _generateWithGemini(
          songQuery: songQuery,
          guitars: guitars,
          amps: amps,
          pedals: pedals,
        );
        if (aiPreset != null) return aiPreset;
      } catch (e) {
        debugPrint('Gemini ToneEngine fallback na lokalni algoritam: $e');
      }
    }

    // Deterministički / algoritamski proračun na osnovu raspoložive opreme i profila pesme
    return buildAlgorithmicPreset(
      songQuery: songQuery,
      guitars: guitars,
      amps: amps,
      pedals: pedals,
    );
  }

  Future<SongRigPreset?> _generateWithGemini({
    required String songQuery,
    required List<GearItem> guitars,
    required List<GearItem> amps,
    required List<GearItem> pedals,
  }) async {
    final gearManifest = {
      'guitars': guitars.map((g) => g.toJson()).toList(),
      'amps': amps.map((a) => a.toJson()).toList(),
      'pedals': pedals.map((p) => p.toJson()).toList(),
    };

    final prompt = '''
Ti si vrhunski gitarski tehničar i studijski inženjer zvuka.
Korisnik želi da odsvira pesmu / dobije zvuk: "$songQuery".

Korisnik poseduje ISKLJUČIVO sledeću opremu (JSON sa tačnim kontrolama svakog uređaja):
${jsonEncode(gearManifest)}

ZADATAK:
1. Izaberi NAJBOLJU gitaru i NAJBOLJE pojačalo iz korisnikove liste za ovu pesmu.
2. Izaberi pedale iz korisnikove liste koje doprinose ovom zvuku (ako korisnik ima odgovarajuće pedale).
3. Za svaku izabranu opremu koristi ISKLJUČIVO njene stvarne kontrole (`controls` lista tog uređaja).
   - Za `knob` tip kontrole: daj `numericValue` od 0.0 do 10.0 (korak 0.5).
   - Za `selector` ili `switchToggle` tip kontrole: u `selectedOption` upiši jednu od ponuđenih opcija iz `options` tog uređaja.
4. Kreiraj 2 ili 3 sekcije pesme (npr. "Clean / Uvod", "Ritam / Riff", "Lead / Solo") prilagođene konkretnoj pesmi.
   - U svakoj sekciji navedi koje pedale su upaljene (`isActive: true`), a koje ugašene (`isActive: false`), i kako se menja magnet ili Volume na gitari.
5. Sve opise (`whyThisGear`, `playingTips`, `description`, `tip`) piši na jasnom srpskom jeziku (latinica).
''';

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 25),
        receiveTimeout: const Duration(seconds: 40),
      ),
    );

    final response = await dio.post<Map<String, dynamic>>(
      'https://generativelanguage.googleapis.com/v1beta/models/$_geminiModel:generateContent',
      queryParameters: {'key': _geminiApiKey},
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
          'responseSchema': _geminiResponseSchema,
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

    final parsed = jsonDecode(rawText) as Map<String, dynamic>;
    final sectionsRaw = parsed['sections'] as List<dynamic>? ?? const [];
    if (sectionsRaw.isEmpty) return null;

    return SongRigPreset(
      id: 'preset_${DateTime.now().millisecondsSinceEpoch}',
      songTitle: parsed['songTitle'] as String? ?? songQuery,
      artist: parsed['artist'] as String? ?? '',
      genreOrVibe: parsed['genreOrVibe'] as String? ?? 'Rock',
      tuning: parsed['tuning'] as String? ?? 'E Standard (EADGBE)',
      whyThisGear: parsed['whyThisGear'] as String? ?? '',
      playingTips: parsed['playingTips'] as String? ?? '',
      signalChain: (parsed['signalChain'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      sections: sectionsRaw
          .map((s) => SongSectionPreset.fromJson(s as Map<String, dynamic>))
          .toList(),
      createdAt: DateTime.now(),
      isAiGenerated: true,
    );
  }

  /// Deterministički generator tona koji mapira karakteristike pesme/žanra
  /// na stvarne potenciometre i prekidače opreme koju korisnik poseduje.
  SongRigPreset buildAlgorithmicPreset({
    required String songQuery,
    required List<GearItem> guitars,
    required List<GearItem> amps,
    required List<GearItem> pedals,
  }) {
    final profile = _analyzeSongProfile(songQuery);

    // 1. Izbor gitare: Humbucker za High-Gain/Hard Rock/Metal, Single-Coil za Clean/Funk/Strat Blues
    final chosenGuitar = _selectBestGuitar(guitars, profile.prefersHumbucker);

    // 2. Izbor pojačala
    final chosenAmp = _selectBestAmp(amps, profile);

    // 3. Izbor pedala iz kolekcije korisnika
    final chosenPedals = _selectBestPedals(pedals, profile);

    // 4. Sklapanje Signal Chain niza
    final frontPedals = chosenPedals
        .where((p) => !_isTimeBasedPedal(p))
        .map((p) => p.fullName)
        .toList();
    final loopPedals = chosenPedals
        .where(_isTimeBasedPedal)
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
        pedals: chosenPedals,
        stage: _ToneStage.cleanOrIntro,
        profile: profile,
      ),
      _buildSection(
        sectionName: profile.section2Title,
        description: profile.section2Desc,
        guitar: chosenGuitar,
        amp: chosenAmp,
        pedals: chosenPedals,
        stage: _ToneStage.rhythm,
        profile: profile,
      ),
      _buildSection(
        sectionName: profile.section3Title,
        description: profile.section3Desc,
        guitar: chosenGuitar,
        amp: chosenAmp,
        pedals: chosenPedals,
        stage: _ToneStage.leadSolo,
        profile: profile,
      ),
    ];

    final pedalNames = chosenPedals.isEmpty
        ? 'bez dodatnih pedala (direktno u pojačalo)'
        : 'uz ${chosenPedals.map((p) => p.fullName).join(', ')}';

    return SongRigPreset(
      id: 'preset_${DateTime.now().millisecondsSinceEpoch}',
      songTitle: profile.songTitle,
      artist: profile.artist,
      genreOrVibe: profile.genre,
      tuning: profile.tuning,
      whyThisGear:
          'Iz tvoje kolekcije izabrana je gitara ${chosenGuitar.fullName} (${chosenGuitar.subType}) u kombinaciji sa pojačalom ${chosenAmp.fullName} $pedalNames. ${profile.whyReason}',
      playingTips: profile.playingTips,
      signalChain: signalChain,
      sections: sections,
      createdAt: DateTime.now(),
      isAiGenerated: false,
    );
  }

  GearItem _selectBestGuitar(List<GearItem> guitars, bool prefersHumbucker) {
    if (prefersHumbucker) {
      for (final g in guitars) {
        final st = '${g.name} ${g.subType}'.toLowerCase();
        if (st.contains('hh') ||
            st.contains('humbucker') ||
            st.contains('les paul') ||
            st.contains('sg') ||
            st.contains('hsh') ||
            st.contains('hss')) {
          return g;
        }
      }
    } else {
      for (final g in guitars) {
        final st = '${g.name} ${g.subType}'.toLowerCase();
        if (st.contains('sss') ||
            st.contains('single') ||
            st.contains('strat') ||
            st.contains('tele')) {
          return g;
        }
      }
    }
    return guitars.first;
  }

  GearItem _selectBestAmp(List<GearItem> amps, _SongProfile profile) {
    for (final a in amps) {
      final name = '${a.brand} ${a.name} ${a.subType}'.toLowerCase();
      if (profile.style == _ToneStyle.highGainMetal &&
          (name.contains('mesa') ||
              name.contains('marshall') ||
              name.contains('katana') ||
              name.contains('blackstar'))) {
        return a;
      }
      if (profile.style == _ToneStyle.britishCrunch &&
          (name.contains('marshall') ||
              name.contains('orange') ||
              name.contains('vox') ||
              name.contains('katana'))) {
        return a;
      }
      if ((profile.style == _ToneStyle.cleanSparkle ||
              profile.style == _ToneStyle.bluesOverdrive) &&
          (name.contains('fender') ||
              name.contains('vox') ||
              name.contains('katana'))) {
        return a;
      }
    }
    return amps.first;
  }

  List<GearItem> _selectBestPedals(
    List<GearItem> pedals,
    _SongProfile profile,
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
      final comp = findByKeywords(['comp']);
      if (comp != null) selected.add(comp);
    }

    // Drive / Distortion / Fuzz
    if (profile.style == _ToneStyle.ambientLead) {
      final fuzzOrDist =
          findByKeywords(['muff', 'fuzz', 'rat', 'ds-1', 'dist', 'ts9', 'sd-1']);
      if (fuzzOrDist != null) selected.add(fuzzOrDist);
    } else if (profile.style == _ToneStyle.grungeAlt ||
        profile.style == _ToneStyle.highGainMetal) {
      final dist = findByKeywords(['ds-1', 'rat', 'dist', 'ts9', 'sd-1', 'od']);
      if (dist != null) selected.add(dist);
    } else {
      final od =
          findByKeywords(['ts9', 'screamer', 'sd-1', 'bd-2', 'klon', 'tumnus', 'overdrive']);
      if (od != null) selected.add(od);
    }

    // Modulation (Chorus / Phaser)
    final mod = findByKeywords(['chorus', 'ce-2', 'phase']);
    if (mod != null &&
        (profile.style == _ToneStyle.grungeAlt ||
            profile.style == _ToneStyle.cleanSparkle ||
            profile.style == _ToneStyle.ambientLead)) {
      selected.add(mod);
    }

    // Delay / Reverb
    final delay = findByKeywords(['delay', 'dd-', 'carbon']);
    if (delay != null) selected.add(delay);

    final reverb = findByKeywords(['reverb', 'rv-', 'hall']);
    if (reverb != null && !selected.contains(reverb)) selected.add(reverb);

    return selected;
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
    required List<GearItem> pedals,
    required _ToneStage stage,
    required _SongProfile profile,
  }) {
    // 1. Podesi gitaru za ovu sekciju
    final guitarSettings = guitar.controls.map((ctrl) {
      if (ctrl.type != ControlType.knob) {
        final opts = ctrl.options;
        String chosen = opts.isNotEmpty ? opts.first : 'Bridge';
        if (stage == _ToneStage.cleanOrIntro && opts.isNotEmpty) {
          // Za clean obično Neck ili Neck+Mid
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

    // 2. Podesi pojačalo
    final ampSettings = amp.controls.map((ctrl) {
      if (ctrl.type != ControlType.knob) {
        final opts = ctrl.options;
        String chosen = opts.isNotEmpty ? opts.first : 'Clean';
        if (stage == _ToneStage.cleanOrIntro) {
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
      if (id.contains('gain')) {
        if (stage == _ToneStage.cleanOrIntro) {
          val = 3.0;
        } else if (stage == _ToneStage.rhythm) {
          val = profile.ampGain;
        } else {
          val = (profile.ampGain + 1.5).clamp(3.5, 9.0);
        }
      } else if (id.contains('bass')) {
        val = profile.ampBass;
      } else if (id.contains('mid')) {
        val = stage == _ToneStage.leadSolo
            ? (profile.ampMid + 1.0).clamp(3.0, 9.5)
            : profile.ampMid;
      } else if (id.contains('treb')) {
        val = profile.ampTreble;
      } else if (id.contains('pres')) {
        val = profile.ampPresence;
      } else if (id.contains('rev')) {
        val = stage == _ToneStage.leadSolo
            ? (profile.ampReverb + 1.0).clamp(2.0, 7.5)
            : profile.ampReverb;
      } else if (id.contains('vol') || id.contains('master')) {
        val = 6.5;
      }
      return ControlSetting(
        controlId: ctrl.id,
        label: ctrl.label,
        type: ctrl.type,
        numericValue: val,
      );
    }).toList();

    // 3. Podesi pedale
    final pedalSetups = pedals.map((pedal) {
      final pText = '${pedal.name} ${pedal.subType}'.toLowerCase();
      final isDrive = pText.contains('overdrive') ||
          pText.contains('dist') ||
          pText.contains('fuzz') ||
          pText.contains('ts9') ||
          pText.contains('rat') ||
          pText.contains('muff');
      final isDelay = pText.contains('delay');
      final isMod = pText.contains('chorus') || pText.contains('phase');

      bool isActive = true;
      if (stage == _ToneStage.cleanOrIntro) {
        isActive = !isDrive; // U clean delu drajv pedale su ugašene
      } else if (stage == _ToneStage.rhythm) {
        if (profile.style == _ToneStyle.cleanSparkle) {
          isActive = !isDrive;
        } else if (isDelay) {
          isActive = false; // Delay u ritmu obično ugašen da ne muti rif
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
            val = stage == _ToneStage.leadSolo ? 6.5 : 4.5;
          } else if (cid.contains('tone') || cid.contains('filter')) {
            val = 6.0;
          } else if (cid.contains('level') ||
              cid.contains('vol') ||
              cid.contains('out')) {
            val = stage == _ToneStage.leadSolo ? 7.5 : 6.5;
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

      return GearSetup(
        gearId: pedal.id,
        gearName: pedal.fullName,
        category: GearCategory.pedal,
        subType: pedal.subType,
        isActive: isActive,
        placement: _isTimeBasedPedal(pedal)
            ? SignalPlacement.fxLoop
            : SignalPlacement.frontOfAmp,
        settings: pSettings,
        tip: isActive
            ? (isDrive
                ? 'Uključena za saturaciju i fokus srednjih tonova'
                : 'Uključena za prostornu širinu tona')
            : 'Isključena (Bypass) u ovoj sekciji pesme',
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
        tip: 'Baza zvuka podešena za ${sectionName.toLowerCase()}',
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
            'Za čvrst metal rif neophodan je Humbucker u bridge poziciji i "tight" high-gain zvuk sa blago spuštenim srednjim tonovima (mid-scoop). Ako koristiš Overdrive pedalu ispred pojačala, stavi Drive na 0–2, a Level na 8–9 kako bi zategao basove.',
        playingTips:
            'Precizan downpicking i čvrst palm-muting desnom rukom na kobilici. Smanji reverb u ritmu da brzi rifovi ostanu čitljivi.',
        section1Title: 'Clean Intro (Baladni uvod)',
        section1Desc:
            'Neck ili Middle magnet, kristalno čist kanal pojačala (uz blagi Chorus ako ga imaš).',
        section2Title: 'Tight Rhythm (Glavni Riff)',
        section2Desc:
            'Bridge Humbucker, High-Gain kanal, niski srednji (Mid ~3.5) i zategnut bas za udarac pri palm-mutingu.',
        section3Title: ' Kirk / Lead Solo',
        section3Desc:
            'Dodaj srednje tonove kroz Overdrive boost i uključi Delay za brzinu i prodornost kroz miks.',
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
            'Uključi blagi Overdrive / Boost sa niskim Gain-om da istakneš srednje frekvencije i produžiš sustain.',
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

    // Default: Classic / Hard Rock (AC/DC, Guns N' Roses, Led Zeppelin, Riblja Čorba, EKV, Smak...)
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
    'whyThisGear': {'type': 'STRING'},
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
