import '../models/gear_item.dart';
import '../services/i18n_service.dart';

/// Katalog najpoznatijih gitara, pojačala i pedala sa njihovim stvarnim kontrolama.
const List<GearItem> kBuiltInGearCatalog = [
  // ===========================================================================
  // GITARE (GUITARS)
  // ===========================================================================
  GearItem(
    id: 'gtr_fender_strat_sss',
    brand: 'Fender',
    name: 'Stratocaster (SSS)',
    category: GearCategory.guitar,
    subType: 'Single-Coil (SSS)',
    description: 'Tri single-coil magneta, 5-polni prekidač, svetao i dinamičan ton.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (5-Way)',
        type: ControlType.selector,
        options: [
          '1: Bridge',
          '2: Bridge + Middle',
          '3: Middle',
          '4: Neck + Middle',
          '5: Neck',
        ],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone_neck', label: 'Tone 1 (Neck)'),
      GearControlSpec(id: 'tone_mid', label: 'Tone 2 (Mid/Bridge)'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_strat_hss',
    brand: 'Fender',
    name: 'Stratocaster (HSS)',
    category: GearCategory.guitar,
    subType: 'Humbucker + Single (HSS)',
    description: 'Humbucker u bridge poziciji za jači drajv i single-coil magneti za clean.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (5-Way)',
        type: ControlType.selector,
        options: [
          '1: Bridge Humbucker',
          '2: Bridge Split + Mid',
          '3: Middle',
          '4: Neck + Middle',
          '5: Neck',
        ],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone_neck', label: 'Tone 1 (Neck)'),
      GearControlSpec(id: 'tone_bridge', label: 'Tone 2 (Mid/Bridge)'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_tele_ss',
    brand: 'Fender',
    name: 'Telecaster (SS)',
    category: GearCategory.guitar,
    subType: 'Single-Coil (SS)',
    description: 'Prepoznatljiv twang i prodornost, 3-polni prekidač.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (3-Way)',
        type: ControlType.selector,
        options: [
          'Bridge',
          'Both (Neck + Bridge)',
          'Neck',
        ],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_jazzmaster',
    brand: 'Fender',
    name: 'Jazzmaster (Offset Single-Coil)',
    category: GearCategory.guitar,
    subType: 'Offset Dual Single-Coil',
    description: 'Veliki široki single-coil magneti, Lead/Rhythm kolo za surf, indie i shoegaze.',
    controls: [
      GearControlSpec(
        id: 'circuit',
        label: 'Kolo (Circuit)',
        type: ControlType.switchToggle,
        options: ['Lead Circuit', 'Rhythm Circuit (Tamniji ton)'],
      ),
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (Lead 3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both (Bridge + Neck)', 'Neck'],
      ),
      GearControlSpec(id: 'volume', label: 'Lead Volume'),
      GearControlSpec(id: 'tone', label: 'Lead Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_jaguar',
    brand: 'Fender',
    name: 'Jaguar (Offset 24" Skala)',
    category: GearCategory.guitar,
    subType: 'Offset Short-Scale Single-Coil',
    description: 'Kratka skala od 24 inča, prekidači za svaki magnet i Strangle (high-pass) filter (Kurt Cobain, Johnny Marr).',
    controls: [
      GearControlSpec(
        id: 'strangle',
        label: 'Strangle Switch (Bass Cut)',
        type: ControlType.switchToggle,
        options: ['Off (Pun bas)', 'On (Srezan bas / Twang)'],
      ),
      GearControlSpec(
        id: 'pickup',
        label: 'Magneti',
        type: ControlType.selector,
        options: ['Bridge On', 'Both On', 'Neck On'],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_gibson_les_paul',
    brand: 'Gibson / Epiphone',
    name: 'Les Paul Standard (HH)',
    category: GearCategory.guitar,
    subType: 'Dual Humbucker (HH)',
    description: 'Topao, pun zvuk sa dugim sustain-om i nezavisnim kontrolama za magnete.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: [
          'Treble (Bridge)',
          'Middle (Both)',
          'Rhythm (Neck)',
        ],
      ),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'neck_tone', label: 'Neck Tone'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'bridge_tone', label: 'Bridge Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_gibson_sg',
    brand: 'Gibson / Epiphone',
    name: 'SG Standard (HH)',
    category: GearCategory.guitar,
    subType: 'Dual Humbucker (HH)',
    description: 'Laganiji trup sa agresivnijim srednjim frekvencijama, ikona hard rocka (Angus Young, Tony Iommi).',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: [
          'Treble (Bridge)',
          'Middle (Both)',
          'Rhythm (Neck)',
        ],
      ),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'neck_tone', label: 'Neck Tone'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'bridge_tone', label: 'Bridge Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_gibson_es335',
    brand: 'Gibson / Epiphone',
    name: 'ES-335 (Semi-Hollow HH)',
    category: GearCategory.guitar,
    subType: 'Semi-Hollow Dual Humbucker',
    description: 'Polu-akustično telo sa centralnim blokom, masivan rezonantan ton za blues, jazz i rock.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge (Treble)', 'Both', 'Neck (Rhythm)'],
      ),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'neck_tone', label: 'Neck Tone'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'bridge_tone', label: 'Bridge Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_gibson_flying_v',
    brand: 'Gibson / Epiphone',
    name: 'Flying V / Explorer (HH)',
    category: GearCategory.guitar,
    subType: 'Dual Humbucker (HH)',
    description: 'Agresivan oblik i moćan humbucker izlaz za hard rock i heavy metal.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_epiphone_casino_p90',
    brand: 'Epiphone / Gibson',
    name: 'Casino / Les Paul Special (P-90)',
    category: GearCategory.guitar,
    subType: 'Dual P-90 Single-Coil',
    description: 'P-90 magneti nude savršen spoj singl-koil definicije i debelog drajva (The Beatles, Gary Clark Jr).',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'neck_tone', label: 'Neck Tone'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'bridge_tone', label: 'Bridge Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_yamaha_pacifica_112v',
    brand: 'Yamaha',
    name: 'Pacifica 112V (HSS + Coil-Tap)',
    category: GearCategory.guitar,
    subType: 'HSS + Push-Pull Coil-Tap',
    description: 'Izuzetno popularna i svestrana gitara sa Push-Pull deljenjem humbuckera na Tone potenciometru.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (5-Way)',
        type: ControlType.selector,
        options: [
          '1: Bridge',
          '2: Bridge + Mid',
          '3: Middle',
          '4: Neck + Mid',
          '5: Neck',
        ],
      ),
      GearControlSpec(
        id: 'coil_split',
        label: 'Coil-Tap (Push/Pull)',
        type: ControlType.switchToggle,
        options: ['Humbucker (Normal)', 'Single-Coil (Split)'],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_gretsch_electromatic',
    brand: 'Gretsch',
    name: 'Electromatic (Filter\'Tron HH)',
    category: GearCategory.guitar,
    subType: 'Semi-Hollow Filter\'Tron HH',
    description: 'Karakterističan svetli humbucker "twang" i dinamika (Malcolm Young AC/DC, Chris Cornell, Brian Setzer).',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(id: 'master_vol', label: 'Master Volume'),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_kramer_assault_fr',
    brand: 'Kramer',
    name: 'Assault FR (HH + Coil-Split)',
    category: GearCategory.guitar,
    subType: 'HH + Push/Pull Coil-Split (Floyd Rose)',
    description:
        'Single-cut mahagoni telo sa 25.5" skalom, 24 praga, Floyd Rose tremolom, Master Volume i Master Tone sa Push/Pull Coil-Split preklopnikom.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (3-Way)',
        type: ControlType.selector,
        options: [
          'Bridge',
          'Bridge + Neck',
          'Neck',
        ],
      ),
      GearControlSpec(
        id: 'coil_split',
        label: 'Coil-Split (Push/Pull)',
        type: ControlType.switchToggle,
        options: [
          'Humbucker (Uvučen)',
          'Single-Coil (Izvučen)',
        ],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_ibanez_rg_hsh',
    brand: 'Ibanez',
    name: 'RG / Superstrat (HSH)',
    category: GearCategory.guitar,
    subType: 'Superstrat (HSH / HH)',
    description: 'Visok izlaz magneta, idealna za solo deonice, rock i metal sa 24 praga.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (5-Way)',
        type: ControlType.selector,
        options: [
          '1: Bridge Humbucker',
          '2: Bridge Inner + Mid',
          '3: Middle Single',
          '4: Neck Inner + Mid',
          '5: Neck Humbucker',
        ],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_jackson_dinky_soloist',
    brand: 'Jackson',
    name: 'Dinky / Soloist (HH Floyd Rose)',
    category: GearCategory.guitar,
    subType: 'Superstrat High-Output HH',
    description: 'Tanak speed vrat, keramički high-output magneti za thrash, shred i moderan metal.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_schecter_hellraiser',
    brand: 'Schecter',
    name: 'Hellraiser / Omen (HH + Split)',
    category: GearCategory.guitar,
    subType: 'Modern Metal HH + Coil-Tap',
    description: 'Odlična za niske i drop štimove sa nezavisnim Push-Pull coil-tap prekidačima.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(
        id: 'coil_split',
        label: 'Coil-Tap (Push/Pull)',
        type: ControlType.switchToggle,
        options: ['Humbucker (Uvučen)', 'Single-Coil (Izvučen)'],
      ),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_charvel_pro_mod',
    brand: 'Charvel',
    name: 'Pro-Mod San Dimas (HH + Split)',
    category: GearCategory.guitar,
    subType: 'Hot-Rodded Superstrat HH',
    description: 'Hot-rodded Seymour Duncan magneti sa 6-way Push/Pull opcijom i No-Load tone kontrolom.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(
        id: 'coil_split',
        label: 'Coil-Split (Push/Pull Volume)',
        type: ControlType.switchToggle,
        options: ['Full Humbucker', 'Single-Coil Split'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'No-Load Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_prs_custom24',
    brand: 'PRS',
    name: 'Custom 24 (HH + Split)',
    category: GearCategory.guitar,
    subType: 'Dual Humbucker + Coil Tap',
    description: 'Svestrana gitara sa mogućnošću deljenja kalemova (Coil Split).',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet',
        type: ControlType.selector,
        options: [
          'Bridge Humbucker',
          'Both Humbuckers',
          'Neck Humbucker',
        ],
      ),
      GearControlSpec(
        id: 'coil_split',
        label: 'Coil Split',
        type: ControlType.switchToggle,
        options: ['Humbucker', 'Single-Coil Split'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_rickenbacker_330',
    brand: 'Rickenbacker',
    name: '330 / 360 (Hi-Gain Single-Coil)',
    category: GearCategory.guitar,
    subType: 'Semi-Acoustic Jangle Single-Coil',
    description: 'Legendarni 60s jangle zvuk (The Beatles, The Byrds, Tom Petty, R.E.M.) sa 5. Blend potenciometrom.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Treble (Bridge)', 'Both', 'Bass (Neck)'],
      ),
      GearControlSpec(id: 'bass_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'treble_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'bass_tone', label: 'Neck Tone'),
      GearControlSpec(id: 'treble_tone', label: 'Bridge Tone'),
      GearControlSpec(id: 'blend', label: '5th Blend Control'),
    ],
  ),

  // ===========================================================================
  // POJAČALA (AMPS)
  // ===========================================================================
  GearItem(
    id: 'amp_boss_katana',
    brand: 'Boss',
    name: 'Katana 50 / 100 (Gen 2 / 3)',
    category: GearCategory.amp,
    subType: 'Modeling Combo',
    description: 'Najpopularnije svestrano pojačalo sa 5 tipova preampa, atenuatorom snage i ugrađenim efektima.',
    controls: [
      GearControlSpec(
        id: 'amp_type',
        label: 'Amp Type',
        type: ControlType.selector,
        options: ['Acoustic', 'Clean', 'Crunch', 'Lead', 'Brown'],
      ),
      GearControlSpec(
        id: 'power_control',
        label: 'Power Control',
        type: ControlType.selector,
        options: ['0.5W', '25W', '50W / 100W'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'master', label: 'Master'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'presence', label: 'Presence'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_yamaha_thr10',
    brand: 'Yamaha',
    name: 'THR10 / THR30II Wireless',
    category: GearCategory.amp,
    subType: 'Desktop VCM Modeling',
    description: 'Kralj sobnih i desktop pojačala sa realističnim VCM modelingom cevnih pretpojačala.',
    controls: [
      GearControlSpec(
        id: 'amp_type',
        label: 'Amp Model',
        type: ControlType.selector,
        options: ['Clean', 'Crunch', 'Lead', 'Brit Hi', 'Modern', 'Bass', 'Aco'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'master', label: 'Master'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'effect', label: 'Effect (Chorus/Flanger/Phaser)'),
      GearControlSpec(id: 'echo_rev', label: 'Echo / Reverb'),
      GearControlSpec(id: 'guitar_vol', label: 'Guitar Output'),
    ],
  ),
  GearItem(
    id: 'amp_positive_grid_spark',
    brand: 'Positive Grid',
    name: 'Spark 40 / MINI',
    category: GearCategory.amp,
    subType: 'Smart Practice Modeling',
    description: 'Pametno pojačalo za vežbanje sa velikom bazom zvukova i USB audio interfejsom.',
    controls: [
      GearControlSpec(
        id: 'amp_type',
        label: 'Amp Type',
        type: ControlType.selector,
        options: ['Acoustic', 'Bass', 'Clean', 'Glassy', 'Crunch', 'Hi-Gain', 'Metal'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Mid'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'master', label: 'Master'),
      GearControlSpec(id: 'mod', label: 'Modulation'),
      GearControlSpec(id: 'delay', label: 'Delay'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
      GearControlSpec(id: 'output', label: 'Output'),
    ],
  ),
  GearItem(
    id: 'amp_marshall_jcm800',
    brand: 'Marshall',
    name: 'JCM800 2203 / Studio SC20',
    category: GearCategory.amp,
    subType: 'Classic British Tube Head',
    description: 'Kultna britanska 100W lampaška glava koja je definisala hard rock i heavy metal (Slash, Zakk Wylde, Slayer).',
    controls: [
      GearControlSpec(
        id: 'input_sensitivity',
        label: 'Ulaz (Sensitivity)',
        type: ControlType.selector,
        options: ['High Sensitivity', 'Low Sensitivity'],
      ),
      GearControlSpec(id: 'gain', label: 'Preamp Volume (Gain)'),
      GearControlSpec(id: 'master', label: 'Master Volume'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'presence', label: 'Presence'),
    ],
  ),
  GearItem(
    id: 'amp_marshall_plexi_1959',
    brand: 'Marshall',
    name: '1959 Super Lead "Plexi" / SV20',
    category: GearCategory.amp,
    subType: 'Vintage British Non-Master Tube',
    description: 'Početak zvuka električne gitare bez master volume-a (Hendrix, Cream, AC/DC, Van Halen).',
    controls: [
      GearControlSpec(id: 'loudness_1', label: 'High Treble Vol (Ch 1)'),
      GearControlSpec(id: 'loudness_2', label: 'Normal Vol (Ch 2)'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'presence', label: 'Presence'),
    ],
  ),
  GearItem(
    id: 'amp_marshall_dsl',
    brand: 'Marshall',
    name: 'DSL40CR / DSL20',
    category: GearCategory.amp,
    subType: 'Dual Super Lead Modern Tube',
    description: 'Svestran dvokanalni britanski lampaš sa 4 režima rada od toplog clean-a do modernog high-gaina.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal / Mode',
        type: ControlType.selector,
        options: ['Classic Clean', 'Classic Crunch', 'Ultra OD1', 'Ultra OD2'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'presence', label: 'Presence'),
      GearControlSpec(id: 'resonance', label: 'Resonance'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_peavey_6505',
    brand: 'Peavey',
    name: '6505 / 5150 Original',
    category: GearCategory.amp,
    subType: 'American High-Gain Metal Head',
    description: 'Zlatni standard za moderni metal, metalcore i thrash sa ekstremno čvrstim basom i zasićenjem.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Rhythm Channel', 'Lead Channel'],
      ),
      GearControlSpec(
        id: 'crunch_switch',
        label: 'Rhythm Crunch Switch',
        type: ControlType.switchToggle,
        options: ['Clean', 'Crunch'],
      ),
      GearControlSpec(
        id: 'bright_switch',
        label: 'Bright Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On'],
      ),
      GearControlSpec(id: 'pre_gain', label: 'Pre Gain'),
      GearControlSpec(id: 'post_gain', label: 'Post Gain (Master)'),
      GearControlSpec(id: 'low', label: 'Low (Bass)'),
      GearControlSpec(id: 'mid', label: 'Mid'),
      GearControlSpec(id: 'high', label: 'High (Treble)'),
      GearControlSpec(id: 'resonance', label: 'Resonance'),
      GearControlSpec(id: 'presence', label: 'Presence'),
    ],
  ),
  GearItem(
    id: 'amp_evh_5150_iii',
    brand: 'EVH',
    name: '5150 III (50W / 100W)',
    category: GearCategory.amp,
    subType: 'Modern 3-Channel High-Gain',
    description: 'Tri nezavisna kanala: kristalni Clean, puni britanski Crunch i ultra-zasićeni Lead.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Channel 1 (Clean)', 'Channel 2 (Crunch)', 'Channel 3 (Lead)'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'low', label: 'Low'),
      GearControlSpec(id: 'mid', label: 'Mid'),
      GearControlSpec(id: 'high', label: 'High'),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'presence', label: 'Presence'),
      GearControlSpec(id: 'resonance', label: 'Resonance'),
    ],
  ),
  GearItem(
    id: 'amp_mesa_rectifier',
    brand: 'Mesa/Boogie',
    name: 'Dual Rectifier / Mark V',
    category: GearCategory.amp,
    subType: 'American Multi-Stage High-Gain',
    description: 'Masivan, širok američki wall-of-sound drajv za metal, grunge i alternativni rock.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Mode',
        type: ControlType.selector,
        options: ['Clean', 'Pushed (Raw)', 'Vintage High-Gain', 'Modern High-Gain'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Mid'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'presence', label: 'Presence'),
      GearControlSpec(id: 'master', label: 'Master'),
    ],
  ),
  GearItem(
    id: 'amp_soldano_slo100',
    brand: 'Soldano',
    name: 'SLO-100 Super Lead Overdrive',
    category: GearCategory.amp,
    subType: 'Boutique High-Gain Tube Head',
    description: 'Butik legenda high-gaina, prepoznatljiv pevački solo sustain i harmonici (Eric Clapton, Gary Moore).',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Normal (Clean/Crunch)', 'Overdrive (Lead)'],
      ),
      GearControlSpec(
        id: 'bright_switch',
        label: 'Bright Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On'],
      ),
      GearControlSpec(id: 'normal_preamp', label: 'Normal Preamp'),
      GearControlSpec(id: 'od_preamp', label: 'OD Preamp'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'normal_master', label: 'Normal Master'),
      GearControlSpec(id: 'od_master', label: 'OD Master'),
      GearControlSpec(id: 'presence', label: 'Presence'),
      GearControlSpec(id: 'depth', label: 'Depth'),
    ],
  ),
  GearItem(
    id: 'amp_fender_twin_deluxe',
    brand: 'Fender',
    name: "'65 Twin Reverb / Deluxe Reverb",
    category: GearCategory.amp,
    subType: 'American Clean Tube (Blackface)',
    description: 'Kristalni američki clean headroom, dubok spring reverb i vrhunska baza za efekt pedale.',
    controls: [
      GearControlSpec(
        id: 'bright',
        label: 'Bright Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_fender_hot_rod_deluxe',
    brand: 'Fender',
    name: 'Hot Rod Deluxe IV',
    category: GearCategory.amp,
    subType: 'American 40W Club Tube Combo',
    description: 'Najpopularnije klupsko lampaško pojačalo na svetu sa 40W 6L6 snage i 12" Celestion zvučnikom.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Clean', 'Drive', 'More Drive'],
      ),
      GearControlSpec(
        id: 'bright',
        label: 'Bright Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On'],
      ),
      GearControlSpec(id: 'volume', label: 'Clean Volume'),
      GearControlSpec(id: 'drive', label: 'Drive'),
      GearControlSpec(id: 'master', label: 'Drive Master'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
      GearControlSpec(id: 'presence', label: 'Presence'),
    ],
  ),
  GearItem(
    id: 'amp_fender_bassman_59',
    brand: 'Fender',
    name: "'59 Bassman LTD (4x10 Tweed)",
    category: GearCategory.amp,
    subType: 'Vintage Tweed Tube Combo',
    description: 'Legendarni tweed ton koji je poslužio kao osnova za prvi Marshall, topao i organski.',
    controls: [
      GearControlSpec(id: 'vol_normal', label: 'Normal Volume'),
      GearControlSpec(id: 'vol_bright', label: 'Bright Volume'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'presence', label: 'Presence'),
    ],
  ),
  GearItem(
    id: 'amp_fender_princeton',
    brand: 'Fender',
    name: "'65 / '68 Princeton Reverb",
    category: GearCategory.amp,
    subType: 'Studio 12W Tube Combo',
    description: 'Mali 12W lampaš savršen za studijsko snimanje sa pravim lampaškim tremolom (vibratom) i spring reverbom.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
      GearControlSpec(id: 'speed', label: 'Speed (Tremolo)'),
      GearControlSpec(id: 'intensity', label: 'Intensity (Tremolo)'),
    ],
  ),
  GearItem(
    id: 'amp_fender_blues_jr',
    brand: 'Fender',
    name: 'Blues Junior IV',
    category: GearCategory.amp,
    subType: 'Boutique Tube Combo',
    description: 'Toplo 15W EL84 lampaško pojačalo sa FAT prekidačem za prirodni blues drajv.',
    controls: [
      GearControlSpec(
        id: 'fat_switch',
        label: 'FAT Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On (Mid Boost)'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume (Preamp Gain)'),
      GearControlSpec(id: 'master', label: 'Master'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_vox_ac30',
    brand: 'Vox',
    name: 'AC30 Custom (2x12 Top Boost)',
    category: GearCategory.amp,
    subType: 'British Chime Tube',
    description: 'Prepoznatljivi britanski zvonki ton (chime) i dinamički overdrive (The Beatles, Queen, The Edge).',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Normal', 'Top Boost'],
      ),
      GearControlSpec(id: 'volume', label: 'Channel Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'tone_cut', label: 'Tone Cut (High Filter)'),
      GearControlSpec(id: 'master', label: 'Master Vol'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
      GearControlSpec(id: 'trem_speed', label: 'Tremolo Speed'),
      GearControlSpec(id: 'trem_depth', label: 'Tremolo Depth'),
    ],
  ),
  GearItem(
    id: 'amp_vox_ac15',
    brand: 'Vox',
    name: 'AC15 Custom (1x12 Tube Combo)',
    category: GearCategory.amp,
    subType: 'British 15W Tube Combo',
    description: '15W verzija AC30 pojačala, lakša za prelamanje lampi na umerenijoj glasnoći.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Normal', 'Top Boost'],
      ),
      GearControlSpec(id: 'top_boost_vol', label: 'Top Boost Vol'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'tone_cut', label: 'Tone Cut'),
      GearControlSpec(id: 'master', label: 'Master Volume'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_roland_jc120',
    brand: 'Roland',
    name: 'JC-120 Jazz Chorus',
    category: GearCategory.amp,
    subType: 'Legendary Stereo Solid-State',
    description: 'Najpoznatiji solid-state clean na svetu sa ugrađenim pravim analognim stereo chorusom (Metallica, The Cure, The Police).',
    controls: [
      GearControlSpec(
        id: 'bright',
        label: 'Bright Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'distortion', label: 'Distortion'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
      GearControlSpec(
        id: 'chorus_mode',
        label: 'Chorus / Vibrato Mode',
        type: ControlType.selector,
        options: ['Off', 'Fixed Chorus (Stereo)', 'Manual Vibrato'],
      ),
      GearControlSpec(id: 'speed', label: 'Speed'),
      GearControlSpec(id: 'depth', label: 'Depth'),
    ],
  ),
  GearItem(
    id: 'amp_orange_crush',
    brand: 'Orange',
    name: 'Crush Pro / Rockerverb',
    category: GearCategory.amp,
    subType: 'British Thick Crunch',
    description: 'Gust, kremast drajv sa izraženim srednjim tonovima i agresivnim britanskim karakterom.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Clean', 'Dirty'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_orange_tiny_terror',
    brand: 'Orange',
    name: 'Tiny Terror / Rocker 15',
    category: GearCategory.amp,
    subType: 'Lunchbox Tube Amp',
    description: 'Jednostavan, sirov lampaški crunch sa samo 3 kontrole, pionir "lunchbox" glava.',
    controls: [
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'volume', label: 'Volume'),
    ],
  ),
  GearItem(
    id: 'amp_blackstar_ht',
    brand: 'Blackstar',
    name: 'HT Stage / Club 40',
    category: GearCategory.amp,
    subType: 'Modern Versatile Amp',
    description: 'ISF kontrola omogućava bešavan prelaz između američkog (0) i britanskog (10) karaktera.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Voice / Kanal',
        type: ControlType.selector,
        options: ['Clean Warm', 'Clean Bright', 'Crunch', 'OD1', 'OD2'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'isf', label: 'ISF (0=US, 10=UK)'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),

  // ===========================================================================
  // PEDALE - OVERDRIVE & BOOST
  // ===========================================================================
  GearItem(
    id: 'pdl_ibanez_ts9',
    brand: 'Ibanez',
    name: 'TS9 / TS808 Tube Screamer',
    category: GearCategory.pedal,
    subType: 'Overdrive',
    description: 'Klasik za mid-boost, blues drajv ili zatezanje lampaškog pojačala (SRV, John Mayer).',
    controls: [
      GearControlSpec(id: 'drive', label: 'Drive'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'level', label: 'Level'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_sd1',
    brand: 'Boss',
    name: 'SD-1 Super OverDrive',
    category: GearCategory.pedal,
    subType: 'Overdrive',
    description: 'Asimetrični overdrive za topao lampaški grit i tight boost ispred metal pojačala (Zakk Wylde).',
    controls: [
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'drive', label: 'Drive'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_bd2',
    brand: 'Boss',
    name: 'BD-2 Blues Driver',
    category: GearCategory.pedal,
    subType: 'Overdrive',
    description: 'Širok frekventni opseg od blagog breakup-a do skoro fuzz distorzije pri maksimalnom gainu.',
    controls: [
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'gain', label: 'Gain'),
    ],
  ),
  GearItem(
    id: 'pdl_fulltone_ocd',
    brand: 'Fulltone',
    name: 'OCD (Obsessive Compulsive Drive)',
    category: GearCategory.pedal,
    subType: 'Overdrive / Distortion',
    description: 'Dinamičan MOSFET overdrive sa HP/LP prekidačem za prelaz iz transparentnog u britanski stack drajv.',
    controls: [
      GearControlSpec(
        id: 'mode',
        label: 'Peak Mode (HP / LP)',
        type: ControlType.switchToggle,
        options: ['LP (Low Peak / Transparent)', 'HP (High Peak / Boosted Mid)'],
      ),
      GearControlSpec(id: 'drive', label: 'Drive'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'volume', label: 'Volume'),
    ],
  ),
  GearItem(
    id: 'pdl_klon_centaur',
    brand: 'Klon / Wampler / EHX',
    name: 'Klon Centaur / Tumnus',
    category: GearCategory.pedal,
    subType: 'Transparent Overdrive',
    description: 'Kultni transparentni overdrive koji meša čisti signal sa drajvom, čuvajući dinamiku.',
    controls: [
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'output', label: 'Output'),
    ],
  ),
  GearItem(
    id: 'pdl_ehx_soul_food',
    brand: 'Electro-Harmonix',
    name: 'Soul Food',
    category: GearCategory.pedal,
    subType: 'Transparent Overdrive',
    description: 'Pristupačna i verna Klon rekreacija sa internim multiplikatorom napona za veliki headroom.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'drive', label: 'Drive'),
      GearControlSpec(id: 'treble', label: 'Treble'),
    ],
  ),
  GearItem(
    id: 'pdl_marshall_bluesbreaker',
    brand: 'Marshall / King of Tone',
    name: 'Bluesbreaker / King of Tone',
    category: GearCategory.pedal,
    subType: 'Transparent Low-Gain Overdrive',
    description: 'Blag, topao i muzikalan drajv bez preteranog mid-boosta (John Mayer "Continuum").',
    controls: [
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'volume', label: 'Volume'),
    ],
  ),
  GearItem(
    id: 'pdl_jhs_morning_glory',
    brand: 'JHS',
    name: 'Morning Glory V4',
    category: GearCategory.pedal,
    subType: 'Boutique Transparent Overdrive',
    description: 'Poboljšani Bluesbreaker krug sa High-Gain prekidačem i prekidačem za sečenje visokih tonova.',
    controls: [
      GearControlSpec(
        id: 'gain_toggle',
        label: 'Gain Toggle',
        type: ControlType.switchToggle,
        options: ['Standard (Low-Gain)', 'Boosted (High-Gain)'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'drive', label: 'Drive'),
      GearControlSpec(id: 'tone', label: 'Tone'),
    ],
  ),
  GearItem(
    id: 'pdl_tc_spark',
    brand: 'TC Electronic',
    name: 'Spark Booster (4-Knob)',
    category: GearCategory.pedal,
    subType: 'Clean & Mid Booster',
    description: 'Do 26dB čistog pojačanja signala sa aktivnim 2-band EQ-om i Voice selektorom.',
    controls: [
      GearControlSpec(
        id: 'voice',
        label: 'Voice',
        type: ControlType.selector,
        options: ['Clean', 'Fat (Bass Boost)', 'Mid (Lead Boost)'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'treble', label: 'Treble'),
    ],
  ),
  GearItem(
    id: 'pdl_xotic_ep_booster',
    brand: 'Xotic',
    name: 'EP Booster',
    category: GearCategory.pedal,
    subType: 'Vintage Preamp Booster',
    description: 'Topli diskretni FET preamp baziran na legendarnom Echoplex EP-3 magnetofonskom ehu.',
    controls: [
      GearControlSpec(id: 'gain', label: 'Gain (+0dB do +20dB)'),
    ],
  ),

  // ===========================================================================
  // PEDALE - DISTORTION & FUZZ
  // ===========================================================================
  GearItem(
    id: 'pdl_boss_ds1',
    brand: 'Boss',
    name: 'DS-1 Distortion',
    category: GearCategory.pedal,
    subType: 'Distortion',
    description: 'Oštar hard-clipping distorzion, standard za grunge i 80s/90s rock (Kurt Cobain, Joe Satriani).',
    controls: [
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'dist', label: 'Dist'),
    ],
  ),
  GearItem(
    id: 'pdl_proco_rat2',
    brand: 'ProCo',
    name: 'RAT 2',
    category: GearCategory.pedal,
    subType: 'Distortion / Fuzz',
    description: 'Od prljavog blues drajva do masivnog fuzz-distortion tona (Filter radi suprotno od Tone).',
    controls: [
      GearControlSpec(id: 'distortion', label: 'Distortion'),
      GearControlSpec(id: 'filter', label: 'Filter (0=Oštro, 10=Tamno)'),
      GearControlSpec(id: 'volume', label: 'Volume'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_mt2_metal_zone',
    brand: 'Boss',
    name: 'MT-2 Metal Zone',
    category: GearCategory.pedal,
    subType: 'High-Gain Metal Distortion',
    description: 'Ekstremno moćan semi-parametrički EQ koji omogućava precizno oblikovanje srednjih frekvencija.',
    controls: [
      GearControlSpec(id: 'dist', label: 'Dist'),
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'high', label: 'High EQ'),
      GearControlSpec(id: 'low', label: 'Low EQ'),
      GearControlSpec(id: 'mid', label: 'Middle Level'),
      GearControlSpec(id: 'mid_freq', label: 'Mid Frequency (200Hz-5kHz)'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_hm2_heavy_metal',
    brand: 'Boss',
    name: 'HM-2 / HM-2W Heavy Metal',
    category: GearCategory.pedal,
    subType: 'Swedish Chainsaw Distortion',
    description: 'Kultni "Swedish Chainsaw" ton death metala i shoegaze zvuka (sve kontrole odvrnute na 10).',
    controls: [
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'color_l', label: 'Color Mix Low'),
      GearControlSpec(id: 'color_h', label: 'Color Mix High'),
      GearControlSpec(id: 'dist', label: 'Dist'),
    ],
  ),
  GearItem(
    id: 'pdl_ehx_big_muff',
    brand: 'Electro-Harmonix',
    name: 'Big Muff Pi (NYC)',
    category: GearCategory.pedal,
    subType: 'Fuzz',
    description: 'Violin-like beskonačni sustain i kremasti masivni fuzz (David Gilmour, Smashing Pumpkins).',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'sustain', label: 'Sustain'),
    ],
  ),
  GearItem(
    id: 'pdl_ehx_green_russian',
    brand: 'Electro-Harmonix',
    name: 'Green Russian Big Muff',
    category: GearCategory.pedal,
    subType: 'Fuzz / Heavy Distortion',
    description: 'Sovjetska varijacija sa više niskih bas frekvencija i manje agresivnim visokim (The Black Keys).',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'sustain', label: 'Sustain'),
    ],
  ),
  GearItem(
    id: 'pdl_fuzz_face',
    brand: 'Dunlop',
    name: 'Fuzz Face (Silicon / Germanium)',
    category: GearCategory.pedal,
    subType: 'Vintage Fuzz',
    description: 'Jednostavno dvotranzistorsko kolo koje neverovatno reaguje na Volume potenciometar gitare (Jimi Hendrix).',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'fuzz', label: 'Fuzz'),
    ],
  ),
  GearItem(
    id: 'pdl_mxr_distortion_plus',
    brand: 'MXR',
    name: 'Distortion+',
    category: GearCategory.pedal,
    subType: 'Vintage Hard-Clipping Distortion',
    description: 'Germanijumsko sečenje signala, definicija ranog heavy metal zvuka (Randy Rhoads kod Ozzyja).',
    controls: [
      GearControlSpec(id: 'output', label: 'Output'),
      GearControlSpec(id: 'distortion', label: 'Distortion'),
    ],
  ),

  // ===========================================================================
  // PEDALE - MODULATION (CHORUS, FLANGER, PHASER, TREMOLO)
  // ===========================================================================
  GearItem(
    id: 'pdl_boss_ce2w',
    brand: 'Boss',
    name: 'CE-2W / CH-1 Super Chorus',
    category: GearCategory.pedal,
    subType: 'Chorus / Modulation',
    description: 'Standard za baršunasti 80s clean i prostornu modulaciju gitare.',
    controls: [
      GearControlSpec(id: 'rate', label: 'Rate'),
      GearControlSpec(id: 'depth', label: 'Depth'),
      GearControlSpec(id: 'level', label: 'E.Level'),
    ],
  ),
  GearItem(
    id: 'pdl_ehx_small_clone',
    brand: 'Electro-Harmonix',
    name: 'Small Clone Chorus',
    category: GearCategory.pedal,
    subType: 'Analog Chorus',
    description: 'Prepoznatljiv vodeni analogni chorus (Kurt Cobain u "Come As You Are").',
    controls: [
      GearControlSpec(
        id: 'depth',
        label: 'Depth Switch',
        type: ControlType.switchToggle,
        options: ['Mellow (Blag)', 'Deep (Dubok vodeni talas)'],
      ),
      GearControlSpec(id: 'rate', label: 'Rate (Speed)'),
    ],
  ),
  GearItem(
    id: 'pdl_mxr_phase90',
    brand: 'MXR',
    name: 'Phase 90 (Script / Block)',
    category: GearCategory.pedal,
    subType: 'Phaser / Modulation',
    description: 'Jedan Speed potenciometar za legendaran rotary / jet sweep zvuk (Eddie Van Halen na solo deonicama).',
    controls: [
      GearControlSpec(id: 'speed', label: 'Speed'),
    ],
  ),
  GearItem(
    id: 'pdl_mxr_univibe',
    brand: 'Dunlop / MXR',
    name: 'Uni-Vibe / Rotary Chorus',
    category: GearCategory.pedal,
    subType: 'Photocell Uni-Vibe Modulation',
    description: 'Psihodelična modulacija koja simulira rotirajući zvučnik i optički fazni pomak (Jimi Hendrix, Gilmour "Breathe").',
    controls: [
      GearControlSpec(
        id: 'mode',
        label: 'Mode',
        type: ControlType.switchToggle,
        options: ['Chorus (Vibe)', 'Vibrato (Pitch Shift)'],
      ),
      GearControlSpec(id: 'speed', label: 'Speed'),
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'depth', label: 'Depth'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_tr2',
    brand: 'Boss',
    name: 'TR-2 Tremolo',
    category: GearCategory.pedal,
    subType: 'Tremolo Modulation',
    description: 'Klasičan vintage lampaški tremolo sa podešavanjem talasa od mekog trougla do oštrog helikoptera.',
    controls: [
      GearControlSpec(id: 'wave', label: 'Wave (Triangle do Square)'),
      GearControlSpec(id: 'rate', label: 'Rate'),
      GearControlSpec(id: 'depth', label: 'Depth'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_bf3_flanger',
    brand: 'Boss',
    name: 'BF-3 Flanger',
    category: GearCategory.pedal,
    subType: 'Flanger Modulation',
    description: 'Duboki mlazni flanger zvukovi sa posebnim Ultra i Gate/Pan režimima.',
    controls: [
      GearControlSpec(id: 'manual', label: 'Manual'),
      GearControlSpec(id: 'depth', label: 'Depth'),
      GearControlSpec(id: 'rate', label: 'Rate'),
      GearControlSpec(id: 'resonance', label: 'Resonance'),
    ],
  ),

  // ===========================================================================
  // PEDALE - DELAY & REVERB
  // ===========================================================================
  GearItem(
    id: 'pdl_boss_dd8',
    brand: 'Boss',
    name: 'DD-8 Digital Delay',
    category: GearCategory.pedal,
    subType: 'Digital Delay',
    description: 'Industrijski standard sa 11 režima uključujući Analogue, Tape, Shimmer i Warp.',
    controls: [
      GearControlSpec(
        id: 'mode',
        label: 'Mode',
        type: ControlType.selector,
        options: ['Standard', 'Analog', 'Tape', 'Warm', 'Reverse', 'Shimmer'],
      ),
      GearControlSpec(id: 'level', label: 'E.Level (Mix)'),
      GearControlSpec(id: 'feedback', label: 'Feedback'),
      GearControlSpec(id: 'time', label: 'Time (Tempo)'),
    ],
  ),
  GearItem(
    id: 'pdl_mxr_carbon_copy',
    brand: 'MXR',
    name: 'Carbon Copy Analog Delay',
    category: GearCategory.pedal,
    subType: 'Bucket-Brigade Analog Delay',
    description: 'Topla, tamna i prirodna analogni ponavljanja sa opcionom modulacijom tape fluttera.',
    controls: [
      GearControlSpec(
        id: 'mod',
        label: 'Modulation Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On'],
      ),
      GearControlSpec(id: 'regen', label: 'Regen (Feedback)'),
      GearControlSpec(id: 'mix', label: 'Mix'),
      GearControlSpec(id: 'delay', label: 'Delay Time'),
    ],
  ),
  GearItem(
    id: 'pdl_ehx_memory_man',
    brand: 'Electro-Harmonix',
    name: 'Deluxe Memory Man',
    category: GearCategory.pedal,
    subType: 'Analog Delay + Chorus/Vibrato',
    description: 'Kralj analognih eho pedala sa ugrađenom modulacijom na ehu (The Edge, Radiohead).',
    controls: [
      GearControlSpec(id: 'blend', label: 'Blend (Dry/Wet)'),
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'feedback', label: 'Feedback'),
      GearControlSpec(id: 'delay', label: 'Delay Time'),
      GearControlSpec(id: 'depth', label: 'Chorus/Vibrato Depth'),
    ],
  ),
  GearItem(
    id: 'pdl_tc_flashback',
    brand: 'TC Electronic',
    name: 'Flashback 2 Delay',
    category: GearCategory.pedal,
    subType: 'Digital & Tape Delay',
    description: 'Priznati algoritmi sa MASH prekidačem i kristalnim 2290 digitalnim odjecima.',
    controls: [
      GearControlSpec(
        id: 'type',
        label: 'Delay Type',
        type: ControlType.selector,
        options: ['2290', 'Tape', 'Analog', 'Dynamic', 'Mod', 'Crystal'],
      ),
      GearControlSpec(id: 'delay_time', label: 'Delay Time'),
      GearControlSpec(id: 'feedback', label: 'Feedback'),
      GearControlSpec(id: 'fx_level', label: 'FX Level'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_rv6',
    brand: 'Boss',
    name: 'RV-6 Reverb',
    category: GearCategory.pedal,
    subType: 'Multi-Algorithm Reverb',
    description: 'Vrhunski prostorni reverb sa studijskim algoritmima od springa do ambijentalnog shimmera.',
    controls: [
      GearControlSpec(
        id: 'mode',
        label: 'Mode',
        type: ControlType.selector,
        options: ['Spring', 'Plate', 'Hall', 'Room', 'Modulate', 'Shimmer'],
      ),
      GearControlSpec(id: 'level', label: 'E.Level (Mix)'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'time', label: 'Time (Decay)'),
    ],
  ),
  GearItem(
    id: 'pdl_strymon_bluesky',
    brand: 'Strymon',
    name: 'BlueSky Reverberator',
    category: GearCategory.pedal,
    subType: 'Boutique Ambient Reverb',
    description: 'Etalon za moderni ambijentalni zvuk, bujni shimmer i kristalne stereo dvorane.',
    controls: [
      GearControlSpec(
        id: 'type',
        label: 'Reverb Type',
        type: ControlType.selector,
        options: ['Plate', 'Room', 'Spring'],
      ),
      GearControlSpec(
        id: 'mode',
        label: 'Mode',
        type: ControlType.selector,
        options: ['Normal', 'Mod', 'Shimmer'],
      ),
      GearControlSpec(id: 'decay', label: 'Decay'),
      GearControlSpec(id: 'mix', label: 'Mix'),
      GearControlSpec(id: 'pre_delay', label: 'Pre-Delay'),
      GearControlSpec(id: 'low', label: 'Low EQ'),
      GearControlSpec(id: 'high', label: 'High EQ'),
    ],
  ),
  GearItem(
    id: 'pdl_tc_hall_of_fame',
    brand: 'TC Electronic',
    name: 'Hall of Fame 2 Reverb',
    category: GearCategory.pedal,
    subType: 'Reverb',
    description: 'Popularni fleksibilni reverb sa novim Shimmer algoritmom i MASH ekspresijom.',
    controls: [
      GearControlSpec(
        id: 'type',
        label: 'Type',
        type: ControlType.selector,
        options: ['Hall', 'Spring', 'Plate', 'Church', 'Room', 'Shimmer'],
      ),
      GearControlSpec(id: 'decay', label: 'Decay'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'fx_level', label: 'FX Level'),
    ],
  ),
  GearItem(
    id: 'pdl_line6_dl4',
    brand: 'Line 6',
    name: 'DL4 Delay Modeler (Green Box)',
    category: GearCategory.pedal,
    subType: 'Multi-Delay Modeler',
    description: 'Legendarna "zelena kutija" koja se nalazi na stotinama profesionalnih pedalboardova.',
    controls: [
      GearControlSpec(
        id: 'model',
        label: 'Delay Model',
        type: ControlType.selector,
        options: ['Tube Echo', 'Tape Echo', 'Analog Echo', 'Digital', 'Reverse', 'Sweep'],
      ),
      GearControlSpec(id: 'delay_time', label: 'Delay Time'),
      GearControlSpec(id: 'repeats', label: 'Repeats'),
      GearControlSpec(id: 'tweak', label: 'Tweak'),
      GearControlSpec(id: 'tweez', label: 'Tweez'),
      GearControlSpec(id: 'mix', label: 'Mix'),
    ],
  ),

  // ===========================================================================
  // PEDALE - DINAMIKA, FILTER, PITCH & UTILITY
  // ===========================================================================
  GearItem(
    id: 'pdl_crybaby_wah',
    brand: 'Dunlop',
    name: 'Cry Baby GCB95 Wah',
    category: GearCategory.pedal,
    subType: 'Wah / Filter',
    description: 'Najpoznatiji wah-wah na svetu, neizostavan za funk i rock solo deonice (Hendrix, Kirk Hammett).',
    controls: [
      GearControlSpec(id: 'sweep', label: 'Pozicija pedale (0=Peta, 10=Prsti)'),
    ],
  ),
  GearItem(
    id: 'pdl_digitech_whammy',
    brand: 'DigiTech',
    name: 'Whammy (V / DT)',
    category: GearCategory.pedal,
    subType: 'Pitch Shifter / Expression',
    description: 'Ekspresivni pitch shifter za 2 oktave gore/dole i dive-bomb efekte (Tom Morello, Jack White, Radiohead).',
    controls: [
      GearControlSpec(
        id: 'mode',
        label: 'Whammy / Harmony Mode',
        type: ControlType.selector,
        options: ['+2 Oct Up', '+1 Oct Up', '-1 Oct Down', '-2 Oct Down', 'Detune Shallow', 'Detune Deep'],
      ),
      GearControlSpec(id: 'position', label: 'Pozicija pedale (0-10)'),
    ],
  ),
  GearItem(
    id: 'pdl_ehx_pog',
    brand: 'Electro-Harmonix',
    name: 'Micro POG / POG2',
    category: GearCategory.pedal,
    subType: 'Polyphonic Octave Generator',
    description: 'Polifonični oktav generator za zvukove 12-žičane gitare, bas zida ili crkvenih orgulja (Royal Blood).',
    controls: [
      GearControlSpec(id: 'dry', label: 'Dry Signal'),
      GearControlSpec(id: 'sub_octave', label: 'Sub Octave (-1 Oct)'),
      GearControlSpec(id: 'octave_up', label: 'Octave Up (+1 Oct)'),
    ],
  ),
  GearItem(
    id: 'pdl_mxr_dynacomp',
    brand: 'MXR',
    name: 'Dyna Comp',
    category: GearCategory.pedal,
    subType: 'Vintage OTA Compressor',
    description: 'Ujednačava dinamiku i pruža prepoznatljiv "percussive squash" za funk i country.',
    controls: [
      GearControlSpec(id: 'output', label: 'Output (Level)'),
      GearControlSpec(id: 'sensitivity', label: 'Sensitivity (Sustain/Squash)'),
    ],
  ),
  GearItem(
    id: 'pdl_keeley_compressor',
    brand: 'Keeley',
    name: 'Compressor Plus',
    category: GearCategory.pedal,
    subType: 'Studio-Grade Compressor',
    description: 'Moderni studijski kompresor sa Blend kontrolom koja čuva prirodni napad trzalice.',
    controls: [
      GearControlSpec(
        id: 'pickup_mode',
        label: 'Single-Coil / Humbucker Prekidač',
        type: ControlType.switchToggle,
        options: ['Single-Coil (Brži attack)', 'Humbucker (Prilagođen za jači izlaz)'],
      ),
      GearControlSpec(id: 'sustain', label: 'Sustain'),
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'blend', label: 'Blend (Dry/Wet)'),
      GearControlSpec(id: 'tone', label: 'Tone'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_cs3',
    brand: 'Boss',
    name: 'CS-3 Compression Sustainer',
    category: GearCategory.pedal,
    subType: 'Compressor / Sustainer',
    description: 'Kompresuje jake signale i pojačava tihe tonove za gladak sustain bez izobličenja.',
    controls: [
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'attack', label: 'Attack'),
      GearControlSpec(id: 'sustain', label: 'Sustain'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_ns2',
    brand: 'Boss',
    name: 'NS-2 Noise Suppressor',
    category: GearCategory.pedal,
    subType: 'Noise Gate / Suppressor',
    description: 'Neophodna pedala za tišinu između rifova pri visokom gainu bez sečenja tona gitare.',
    controls: [
      GearControlSpec(
        id: 'mode',
        label: 'Mode',
        type: ControlType.switchToggle,
        options: ['Reduction', 'Mute'],
      ),
      GearControlSpec(id: 'threshold', label: 'Threshold'),
      GearControlSpec(id: 'decay', label: 'Decay'),
    ],
  ),

  // ===========================================================================
  // DODATNE ELEKTRIČNE GITARE (SQUIER, ESP, TELE DELUXE)
  // ===========================================================================
  GearItem(
    id: 'gtr_squier_cv_strat',
    brand: 'Squier by Fender',
    name: 'Classic Vibe / Affinity Stratocaster',
    category: GearCategory.guitar,
    subType: 'Single-Coil (SSS)',
    description: 'Alnico single-coil magneti sa klasičnim 50s/60s Fender tonom i 5-polnim prekidačem.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (5-Way)',
        type: ControlType.selector,
        options: [
          '1: Bridge',
          '2: Bridge + Middle',
          '3: Middle',
          '4: Neck + Middle',
          '5: Neck',
        ],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone_neck', label: 'Tone 1 (Neck)'),
      GearControlSpec(id: 'tone_mid', label: 'Tone 2 (Middle)'),
    ],
  ),
  GearItem(
    id: 'gtr_squier_cv_tele',
    brand: 'Squier by Fender',
    name: "Classic Vibe '50s / Affinity Telecaster",
    category: GearCategory.guitar,
    subType: 'Single-Coil (SS)',
    description: 'Klasični butterscotch Tele twang sa 3-polnim prekidačem i jednostavnim kontrolama.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Magnet (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both (Neck + Bridge)', 'Neck'],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_tele_deluxe_hh',
    brand: 'Fender',
    name: "'72 Telecaster Deluxe (Wide-Range HH)",
    category: GearCategory.guitar,
    subType: 'Dual Humbucker (HH) Tele',
    description: 'Telecaster telo sa dva Wide-Range humbuckera i Les Paul rasporedom od 4 potenciometra.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'neck_tone', label: 'Neck Tone'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'bridge_tone', label: 'Bridge Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_esp_ltd_ec1000',
    brand: 'ESP LTD',
    name: 'EC-1000 / EC-256 Eclipse (HH)',
    category: GearCategory.guitar,
    subType: 'Modern Single-Cut HH',
    description: 'Moderna single-cut gitara sa 24 praga, snažnim humbuckerima za rock i metal.',
    controls: [
      GearControlSpec(
        id: 'pickup',
        label: 'Prekidač (3-Way)',
        type: ControlType.selector,
        options: ['Bridge', 'Both', 'Neck'],
      ),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Volume'),
      GearControlSpec(id: 'neck_vol', label: 'Neck Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),

  // ===========================================================================
  // AKUSTIČNE GITARE - OBIČNE (UNPLUGGED / BEZ ELEKTRONIKE)
  // ===========================================================================
  GearItem(
    id: 'gtr_martin_d28_acoustic',
    brand: 'Martin',
    name: 'D-28 / D-18 Standard (Dreadnought)',
    category: GearCategory.guitar,
    subType: 'Akustična gitara (Dreadnought)',
    description: 'Etalon akustičnog Dreadnought zvuka sa dubokim basom, glasnom projekcijom i bogatim harmonicima.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Kod kobilice (Bright / Twang)',
          'Iznad rozete (Balansirano)',
          'Bliže vratu (Toplo / Meko)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja',
        type: ControlType.selector,
        options: [
          'Trzalica (Strumming / Flatpicking)',
          'Prsti (Fingerstyle)',
          'Hibridno (Prsti + Trzalica)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_yamaha_fg800_acoustic',
    brand: 'Yamaha',
    name: 'FG800 / F310 (Western Dreadnought)',
    category: GearCategory.guitar,
    subType: 'Akustična gitara (Dreadnought)',
    description: 'Najpopularnija akustična gitara na svetu sa prednjom pločom od smreke i čistom projekcijom.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Kod kobilice (Bright / Twang)',
          'Iznad rozete (Balansirano)',
          'Bliže vratu (Toplo / Meko)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja',
        type: ControlType.selector,
        options: [
          'Trzalica (Strumming / Flatpicking)',
          'Prsti (Fingerstyle)',
          'Hibridno (Prsti + Trzalica)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_cd60s_acoustic',
    brand: 'Fender',
    name: 'CD-60S (All-Mahogany / Spruce)',
    category: GearCategory.guitar,
    subType: 'Akustična gitara (Dreadnought)',
    description: 'Topla i prijatna dreadnought akustična gitara, odlična za akorde, pop i rock pratnju.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Kod kobilice (Bright / Twang)',
          'Iznad rozete (Balansirano)',
          'Bliže vratu (Toplo / Meko)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja',
        type: ControlType.selector,
        options: [
          'Trzalica (Strumming / Flatpicking)',
          'Prsti (Fingerstyle)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_martin_00018_auditorium',
    brand: 'Martin',
    name: '000-18 / OM-28 (Concert / Auditorium)',
    category: GearCategory.guitar,
    subType: 'Akustična gitara (Concert / OM)',
    description: 'Fokusirani srednji tonovi i izbalansirane žice, idealna za fingerstyle i blues (Eric Clapton Unplugged).',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Kod kobilice (Fokusirano / Blues)',
          'Iznad rozete (Balansirano)',
          'Bliže vratu (Toplo / Intimno)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja',
        type: ControlType.selector,
        options: [
          'Prsti (Fingerstyle)',
          'Trzalica (Flatpicking)',
          'Palac + Prsti (Travis Picking)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_yamaha_fs800_concert',
    brand: 'Yamaha',
    name: 'FS800 / Taylor Academy 12 (Concert)',
    category: GearCategory.guitar,
    subType: 'Akustična gitara (Concert / OM)',
    description: 'Manji i udobniji Concert korpus sa izuzetnom artikulacijom pojedinačnih tonova.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Kod kobilice (Bright)',
          'Iznad rozete (Balansirano)',
          'Bliže vratu (Toplo)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja',
        type: ControlType.selector,
        options: ['Prsti (Fingerstyle)', 'Trzalica (Strumming)'],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_gibson_j45_jumbo',
    brand: 'Gibson / Epiphone',
    name: 'J-45 Standard / SJ-200 (Jumbo)',
    category: GearCategory.guitar,
    subType: 'Akustična gitara (Jumbo)',
    description: 'Kralj ritam akustičnih gitara ("The Workhorse"), drvenast, topao i udaran ton.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Kod kobilice (Punchy)',
          'Iznad rozete (Pun akord)',
          'Bliže vratu (Meki bas)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja',
        type: ControlType.selector,
        options: ['Trzalica (Strumming)', 'Prsti (Fingerstyle)'],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_guild_12string_acoustic',
    brand: 'Guild / Takamine',
    name: 'F-2512E / GD30CE-12 (12-žičana akustična)',
    category: GearCategory.guitar,
    subType: 'Akustična 12-žičana gitara',
    description: 'Bogat, orkestarski zvuk sa udvojenim oktavnim žicama (Wish You Were Here, Hotel California).',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Kod kobilice (Zvonki Chime)',
          'Iznad rozete (Širok Chorus ton)',
          'Bliže vratu (Toplo)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
    ],
  ),

  // ===========================================================================
  // AKUSTIČNE GITARE - OZVUČENE (ELECTRO-ACOUSTIC SA PREAMPOM)
  // ===========================================================================
  GearItem(
    id: 'gtr_takamine_gd30ce_electro',
    brand: 'Takamine',
    name: 'GD30CE / GN93CE (TP-4TD Preamp)',
    category: GearCategory.guitar,
    subType: 'Ozvučena akustična (Dreadnought EQ)',
    description: 'Ozvučena akustična gitara sa čuvenim Takamine TP-4TD 3-pojasnim ekvilajzerom za binu.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Preamp Gain / Volume'),
      GearControlSpec(id: 'bass', label: 'Bass EQ'),
      GearControlSpec(id: 'middle', label: 'Middle EQ'),
      GearControlSpec(id: 'treble', label: 'Treble EQ'),
    ],
  ),
  GearItem(
    id: 'gtr_yamaha_apx600_electro',
    brand: 'Yamaha',
    name: 'APX600 / FGX800C (System 65/66 EQ)',
    category: GearCategory.guitar,
    subType: 'Ozvučena akustična (Cutaway EQ)',
    description: 'Tanak i udoban korpus otporan na mikrofoniju sa 3-band EQ-om i podesivom Mid frekvencijom.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Low (Bass)'),
      GearControlSpec(id: 'middle', label: 'Mid Level'),
      GearControlSpec(id: 'mid_freq', label: 'Mid Freq (AMF)'),
      GearControlSpec(id: 'treble', label: 'High (Treble)'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_cd60sce_electro',
    brand: 'Fender',
    name: 'CD-60SCE / Redondo (Fishman Preamp)',
    category: GearCategory.guitar,
    subType: 'Ozvučena akustična (Fishman EQ)',
    description: 'Dreadnought sa cutaway izrezom i ugrađenom Fishman elektronikom (Volume, Bass, Treble, Phase).',
    controls: [
      GearControlSpec(
        id: 'phase',
        label: 'Phase (Anti-Feedback)',
        type: ControlType.switchToggle,
        options: ['Normal', 'Phase Inverted (Protiv mikrofonije)'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'treble', label: 'Treble'),
    ],
  ),
  GearItem(
    id: 'gtr_taylor_214ce_electro',
    brand: 'Taylor',
    name: '214ce / 114ce (Expression System 2)',
    category: GearCategory.guitar,
    subType: 'Ozvučena akustična (Grand Auditorium ES2)',
    description: 'Vrhunska Grand Auditorium ozvučena gitara sa Taylor ES2 senzorima iza sedla kobilice.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'bass', label: 'Active Bass'),
      GearControlSpec(id: 'treble', label: 'Active Treble'),
    ],
  ),
  GearItem(
    id: 'gtr_martin_gpc11e_electro',
    brand: 'Martin',
    name: 'GPC-11E / D-X2E (Fishman MX)',
    category: GearCategory.guitar,
    subType: 'Ozvučena akustična (Auditorium)',
    description: 'Prirodan Martin akustični ton sa diskretnim kontrolama unutar rozete (Volume i Tone).',
    controls: [
      GearControlSpec(id: 'volume', label: 'Soundhole Volume'),
      GearControlSpec(id: 'tone', label: 'Soundhole Tone (Contour)'),
    ],
  ),
  GearItem(
    id: 'gtr_ibanez_aw54ce_electro',
    brand: 'Ibanez',
    name: 'AW54CE Artwood / AEG50 (AEQ Preamp)',
    category: GearCategory.guitar,
    subType: 'Ozvučena akustična (Cutaway EQ)',
    description: 'Toplo mahagoni telo sa Ibanez T-bar piezo magnetom i aktivnim predpojačalom.',
    controls: [
      GearControlSpec(
        id: 'shape',
        label: 'Shape / Contour Switch',
        type: ControlType.switchToggle,
        options: ['Flat (Prirodno)', 'Scooped (Naglašeni bas i visoki)'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'treble', label: 'Treble'),
    ],
  ),

  // ===========================================================================
  // KLASIČNE GITARE (NAJLONSKE ŽICE - AKUSTIČNE I OZVUČENE)
  // ===========================================================================
  GearItem(
    id: 'gtr_yamaha_c40_classical',
    brand: 'Yamaha',
    name: 'C40 / CG122MC (Klasična 4/4)',
    category: GearCategory.guitar,
    subType: 'Klasična gitara (Najlonske žice)',
    description: 'Standardna klasična gitara sa najlonskim žicama, širokim vratom i toplim zaobljenim tonom.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Sul Ponticello (Kod kobilice - svetao/metalni ton)',
          'Ordinario (Iznad rozete - pun klasični ton)',
          'Sul Tasto (Iznad vrata - topao, nežan ton)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja (Prsti)',
        type: ControlType.selector,
        options: [
          'Tirando (Slobodan udarac / Arpeggio)',
          'Apoyando (Naslonjeni udarac za melodiju)',
          'Rasgueado (Flamenco akordski udarac)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Projekcija (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_cordoba_c5_classical',
    brand: 'Córdoba',
    name: 'C5 / C7 (Španska klasična - Kedar/Smreka)',
    category: GearCategory.guitar,
    subType: 'Klasična gitara (Najlonske žice)',
    description: 'Španska konstrukcija sa punom pločom od kanadskog kedra za bogat, topao koncertni i bossa nova zvuk.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Sul Ponticello (Kod kobilice)',
          'Ordinario (Iznad rozete)',
          'Sul Tasto (Bliže vratu)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika okidanja',
        type: ControlType.selector,
        options: ['Tirando (Arpeggio / Bossa)', 'Apoyando (Solo melodija)', 'Rasgueado'],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Projekcija (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_alhambra_1c_classical',
    brand: 'Alhambra',
    name: '1C / 4P (Tradicionalna španska klasična)',
    category: GearCategory.guitar,
    subType: 'Klasična gitara (Najlonske žice)',
    description: 'Ručno rađena u Španiji sa dubokom rezonancom i dugim trajanjem tona.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija desne ruke',
        type: ControlType.selector,
        options: [
          'Sul Ponticello (Kod kobilice)',
          'Ordinario (Iznad rozete)',
          'Sul Tasto (Bliže vratu)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Projekcija (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_yamaha_ntx1_electro_classical',
    brand: 'Yamaha',
    name: 'NTX1 / NCX1 (Ozvučena klasična)',
    category: GearCategory.guitar,
    subType: 'Ozvučena klasična gitara (Piezo + EQ)',
    description: 'Moderna ozvučena klasična gitara sa cutaway izrezom i 3-pojasnim aktivnim ekvilajzerom za binu.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Preamp Volume'),
      GearControlSpec(id: 'bass', label: 'Low (Bass)'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'High (Treble)'),
    ],
  ),
  GearItem(
    id: 'gtr_cordoba_stage_classical',
    brand: 'Córdoba',
    name: 'Stage / GK Studio (Ozvučena Flamenco/Klasična)',
    category: GearCategory.guitar,
    subType: 'Ozvučena klasična gitara (Fishman)',
    description: 'Scenska najlonska gitara sa Fishman sistemom koji kombinuje piezo i mikrofon tela (Body Blend).',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'eq_tone', label: 'EQ (Flat do Scooped)'),
      GearControlSpec(id: 'body_blend', label: 'Body Blend (Piezo <-> Mic)'),
    ],
  ),

  // ===========================================================================
  // BAS GITARE (BASS GUITARS)
  // ===========================================================================
  GearItem(
    id: 'gtr_fender_precision_bass',
    brand: 'Fender',
    name: 'Player / American Precision Bass (P-Bass)',
    category: GearCategory.guitar,
    subType: 'Bas gitara (Precision Split-Coil)',
    description: 'Najviše snimana bas gitara u istoriji — pun, čvrst split-coil ton koji savršeno leži u miksu.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone (0=Duboko/Motown, 10=Growl)'),
    ],
  ),
  GearItem(
    id: 'gtr_squier_cv_pbass',
    brand: 'Squier by Fender',
    name: "Classic Vibe '60s / '70s Precision Bass",
    category: GearCategory.guitar,
    subType: 'Bas gitara (Precision Split-Coil)',
    description: 'Klasičan P-Bass punch za rock, punk, soul i pop.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_yamaha_bb434_pjbass',
    brand: 'Yamaha',
    name: 'BB434 / BB234 / TRBX174 (PJ Bass)',
    category: GearCategory.guitar,
    subType: 'Bas gitara (PJ Konfiguracija)',
    description: 'Kombinuje P-Bass split magnet kod vrata za dubinu i J-Bass bridge magnet za definiciju i režanje.',
    controls: [
      GearControlSpec(id: 'neck_vol', label: 'P-Pickup Vol (Neck)'),
      GearControlSpec(id: 'bridge_vol', label: 'J-Pickup Vol (Bridge)'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_jazz_bass',
    brand: 'Fender',
    name: 'Player / American Jazz Bass (J-Bass)',
    category: GearCategory.guitar,
    subType: 'Bas gitara (Jazz Dual Single-Coil)',
    description: 'Dva single-coil magneta za prepoznatljiv "growl", slap definiciju i brze funk/rock linije.',
    controls: [
      GearControlSpec(id: 'neck_vol', label: 'Neck Pickup Volume'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Pickup Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),
  GearItem(
    id: 'gtr_sire_marcus_miller_v7',
    brand: 'Sire',
    name: 'Marcus Miller V7 (Active/Passive J-Bass)',
    category: GearCategory.guitar,
    subType: 'Bas gitara (Aktivni/Pasivni Jazz Bass)',
    description: 'Svestrani J-Bass sa Heritage-3 aktivnim preampom i mogućnošću prebacivanja u pasivni režim.',
    controls: [
      GearControlSpec(
        id: 'active_passive',
        label: 'Mode Prekidač',
        type: ControlType.switchToggle,
        options: ['Active Preamp', 'Passive Mode'],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
      GearControlSpec(id: 'blend', label: 'Pickup Blender (Neck <-> Bridge)'),
      GearControlSpec(id: 'bass', label: 'Active Bass'),
      GearControlSpec(id: 'middle', label: 'Active Middle'),
      GearControlSpec(id: 'treble', label: 'Active Treble'),
    ],
  ),
  GearItem(
    id: 'gtr_musicman_stingray_bass',
    brand: 'Music Man / Sterling',
    name: 'StingRay Ray34 / SUB Ray4 (Active H)',
    category: GearCategory.guitar,
    subType: 'Bas gitara (Aktivni Humbucker)',
    description: 'Snažan bridge humbucker sa aktivnim EQ-om, ikona funk, slap, rock i rage zvuka (Flea, Tim Commerford).',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'treble', label: 'Active Treble'),
      GearControlSpec(id: 'middle', label: 'Active Middle'),
      GearControlSpec(id: 'bass', label: 'Active Bass'),
    ],
  ),
  GearItem(
    id: 'gtr_ibanez_sr500e_bass',
    brand: 'Ibanez',
    name: 'SR300E / SR500E Soundgear (Active HH)',
    category: GearCategory.guitar,
    subType: 'Bas gitara (Modern Active HH)',
    description: 'Moderan bas sa tankim vratom, 2 humbuckera, 3-pojasnim EQ-om i Power Tap prekidačem.',
    controls: [
      GearControlSpec(
        id: 'power_tap',
        label: 'Power Tap (3-Way)',
        type: ControlType.selector,
        options: ['Series (Full Humbucker)', 'Tap (Single-Coil)', 'Power Tap (Single + Low End)'],
      ),
      GearControlSpec(id: 'volume', label: 'Master Volume'),
      GearControlSpec(id: 'balancer', label: 'Balancer (Neck <-> Bridge)'),
      GearControlSpec(id: 'bass', label: 'Bass Boost/Cut'),
      GearControlSpec(id: 'middle', label: 'Mid Boost/Cut'),
      GearControlSpec(id: 'treble', label: 'Treble Boost/Cut'),
    ],
  ),
  GearItem(
    id: 'gtr_epiphone_thunderbird_bass',
    brand: 'Gibson / Epiphone',
    name: 'Thunderbird IV / Embassy Bass (HH)',
    category: GearCategory.guitar,
    subType: 'Bas gitara (Rock Humbucker)',
    description: 'Masivan, dubok i prodoran rock/metal bas sa dva humbucker magneta (Nikki Sixx, Krist Novoselic, System of a Down).',
    controls: [
      GearControlSpec(id: 'neck_vol', label: 'Neck Volume'),
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Volume'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
    ],
  ),

  // ===========================================================================
  // UKULELE (AKUSTIČNI I OZVUČENI)
  // ===========================================================================
  GearItem(
    id: 'gtr_kala_ka15s_ukulele',
    brand: 'Kala',
    name: 'KA-15S / KA-C (Soprano / Concert Mahogany)',
    category: GearCategory.guitar,
    subType: 'Ukulele (Akustični Soprano/Concert)',
    description: 'Najpoznatiji ukulele od mahagonija sa vedrim havajskim tonom (G-C-E-A štim).',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija okidanja',
        type: ControlType.selector,
        options: [
          'Kod spoja vrata i tela (Sweet Spot - najtopliji ton)',
          'Iznad rozete (Glasno / Balansirano)',
          'Bliže kobilici (Svetlo / Perkusiono)',
        ],
      ),
      GearControlSpec(
        id: 'articulation',
        label: 'Tehnika sviranja',
        type: ControlType.selector,
        options: [
          'Kažiprst Strumming (Island Strum)',
          'Palac (Meki topli ton)',
          'Fingerpicking (Arpeggio)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Jačina (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_flight_nus310_ukulele',
    brand: 'Flight',
    name: 'NUS310 / TUC Travel (Soprano Ukulele)',
    category: GearCategory.guitar,
    subType: 'Ukulele (Akustični Soprano)',
    description: ' svetao i rezonantan soprano ukulele savršen za ritmičku pratnju i putovanja.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija okidanja',
        type: ControlType.selector,
        options: [
          'Kod spoja vrata i tela (Toplo)',
          'Iznad rozete (Balansirano)',
          'Bliže kobilici (Svetlo)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Jačina (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_ortega_tenor_ukulele',
    brand: 'Ortega / Lanikai',
    name: 'RU5 / Tenor Ukulele (High-G / Low-G)',
    category: GearCategory.guitar,
    subType: 'Ukulele (Akustični Tenor)',
    description: 'Veći Tenor korpus sa punijim basom i većim razmakom između pragova za solo melodije.',
    controls: [
      GearControlSpec(
        id: 'picking_pos',
        label: 'Pozicija okidanja',
        type: ControlType.selector,
        options: [
          'Kod spoja vrata i tela (Sweet Spot)',
          'Iznad rozete (Pun projekcioni ton)',
          'Kod kobilice (Fokusiran solo)',
        ],
      ),
      GearControlSpec(id: 'dynamics', label: 'Dinamika / Jačina (0-10)'),
    ],
  ),
  GearItem(
    id: 'gtr_kala_kate_electro_ukulele',
    brand: 'Kala',
    name: 'KA-TE / Tenor EQ (Ozvučeni Ukulele)',
    category: GearCategory.guitar,
    subType: 'Ukulele (Ozvučeni sa EQ)',
    description: 'Ozvučeni ukulele sa aktivnim piezo predpojačalom za priključivanje u akustično pojačalo ili razglas.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Preamp Volume'),
      GearControlSpec(id: 'bass', label: 'Bass EQ'),
      GearControlSpec(id: 'treble', label: 'Treble EQ'),
    ],
  ),
  GearItem(
    id: 'gtr_fender_fullerton_uke',
    brand: 'Fender',
    name: 'Fullerton Strat / Tele / Jazzmaster Ukulele',
    category: GearCategory.guitar,
    subType: 'Ukulele (Ozvučeni sa Preampom)',
    description: 'Elektro-akustični ukulele u obliku čuvenih Fender gitara sa ugrađenim FE-U01 preampom.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'Tone'),
    ],
  ),

  // ===========================================================================
  // NOVA POJAČALA - AKUSTIČNA, BAS I SOBNA
  // ===========================================================================
  GearItem(
    id: 'amp_fender_mustang_lt25',
    brand: 'Fender',
    name: 'Mustang LT25 / GTX50',
    category: GearCategory.amp,
    subType: 'Sobno Modeling Combo',
    description: 'Popularno Fender modeling pojačalo za vežbanje sa 20+ modela pojačala i efektima.',
    controls: [
      GearControlSpec(
        id: 'amp_type',
        label: 'Amp Model',
        type: ControlType.selector,
        options: ['Fender Clean', 'Tweed Blues', 'Brit 60s (Vox)', 'Brit 80s (Marshall)', 'High-Gain Metal'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'master', label: 'Master'),
    ],
  ),
  GearItem(
    id: 'amp_fishman_loudbox_mini',
    brand: 'Fishman',
    name: 'Loudbox Mini / Artist (Acoustic Amp)',
    category: GearCategory.amp,
    subType: 'Akustično pojačalo (Acoustic Combo)',
    description: 'Industrijski standard za ozvučene akustične, klasične gitare i ukulele sa kristalno prirodnim tonom.',
    controls: [
      GearControlSpec(
        id: 'phase',
        label: 'Phase (Anti-Feedback)',
        type: ControlType.switchToggle,
        options: ['Normal', 'Inverted (Smanjuje mikrofoniju)'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain (Instrument)'),
      GearControlSpec(id: 'low', label: 'Low (Bass)'),
      GearControlSpec(id: 'mid', label: 'Mid'),
      GearControlSpec(id: 'high', label: 'High (Treble)'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
      GearControlSpec(id: 'chorus', label: 'Chorus'),
      GearControlSpec(id: 'master', label: 'Master Volume'),
    ],
  ),
  GearItem(
    id: 'amp_boss_acoustic_singer',
    brand: 'Boss',
    name: 'Acoustic Singer Live / Pro',
    category: GearCategory.amp,
    subType: 'Akustično pojačalo (Bi-Amp Acoustic)',
    description: 'Napredno bi-amp akustično pojačalo sa Acoustic Resonance procesorom koji vraća prirodni ton drveta.',
    controls: [
      GearControlSpec(
        id: 'acoustic_resonance',
        label: 'Acoustic Resonance',
        type: ControlType.switchToggle,
        options: ['Off', 'On (Prirodna rezonanca drveta)'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'anti_feedback', label: 'Anti-Feedback Notch'),
      GearControlSpec(id: 'chorus', label: 'Chorus / Delay'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
      GearControlSpec(id: 'master', label: 'Master'),
    ],
  ),
  GearItem(
    id: 'amp_marshall_as50d',
    brand: 'Marshall',
    name: 'AS50D Acoustic Soloist (2x8")',
    category: GearCategory.amp,
    subType: 'Akustično pojačalo (Acoustic Combo)',
    description: 'Toplo akustično pojačalo sa dva 8-inčna zvučnika, visokotoncem, Chorusom i Reverbom.',
    controls: [
      GearControlSpec(
        id: 'phase',
        label: 'Phase Switch',
        type: ControlType.switchToggle,
        options: ['Out', 'In (Anti-Feedback)'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'chorus_depth', label: 'Chorus Depth'),
      GearControlSpec(id: 'reverb', label: 'Reverb Balance'),
      GearControlSpec(id: 'master', label: 'Master Volume'),
    ],
  ),
  GearItem(
    id: 'amp_fender_acoustic_100',
    brand: 'Fender',
    name: 'Acoustic 100 / Acoustic Junior',
    category: GearCategory.amp,
    subType: 'Akustično pojačalo (Acoustic Combo)',
    description: 'Drveno kućište sa full-range Whizzer zvučnikom i studijskim efektima za akustične instrumente.',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'low', label: 'Low'),
      GearControlSpec(id: 'mid', label: 'Mid'),
      GearControlSpec(id: 'high', label: 'High'),
      GearControlSpec(id: 'fx_level', label: 'FX Level (Reverb/Delay)'),
    ],
  ),
  GearItem(
    id: 'amp_ampeg_svt_rb',
    brand: 'Ampeg',
    name: 'SVT Classic / Rocket Bass RB-112',
    category: GearCategory.amp,
    subType: 'Bas pojačalo (Classic Bass Amp)',
    description: 'Legendarni Ampeg bas ton sa Ultra-Hi / Ultra-Lo prekidačima i SGT (Super Grit Technology) overdrive kolima.',
    controls: [
      GearControlSpec(
        id: 'sgt_drive',
        label: 'SGT Overdrive',
        type: ControlType.switchToggle,
        options: ['Off (Clean Bass)', 'On (Ampeg Tube Grit)'],
      ),
      GearControlSpec(
        id: 'ultra_lo',
        label: 'Ultra-Lo Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On (Deep Bass Boost)'],
      ),
      GearControlSpec(id: 'grit', label: 'Grit (Drive)'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Midrange'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'volume', label: 'Volume / Master'),
    ],
  ),
  GearItem(
    id: 'amp_fender_rumble_100',
    brand: 'Fender',
    name: 'Rumble 40 / 100 / 500 (Bass Combo)',
    category: GearCategory.amp,
    subType: 'Bas pojačalo (Bass Combo + Overdrive)',
    description: 'Najpopularnije moderno bas combo pojačalo sa 3-dugmenceta za boju tona (Bright, Contour, Vintage) i Overdrive kanalom.',
    controls: [
      GearControlSpec(
        id: 'voicing',
        label: 'Voicing Mode',
        type: ControlType.selector,
        options: ['Flat (Natural)', 'Vintage (Warm Tube)', 'Contour (Slap Scoop)', 'Bright'],
      ),
      GearControlSpec(
        id: 'overdrive',
        label: 'Overdrive Kanal',
        type: ControlType.switchToggle,
        options: ['Off (Clean)', 'On (Drive)'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'drive', label: 'Drive'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'low_mid', label: 'Low-Mid'),
      GearControlSpec(id: 'high_mid', label: 'High-Mid'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'master', label: 'Master Volume'),
    ],
  ),
  GearItem(
    id: 'amp_markbass_little_mark',
    brand: 'Markbass',
    name: 'Little Mark IV / CMD 102P',
    category: GearCategory.amp,
    subType: 'Bas pojačalo (Hi-Fi Bass Head/Combo)',
    description: 'Izuzetno čisto, brzo i definisano bas pojačalo sa čuvenim VLE i VPF filterima za oblikovanje tona.',
    controls: [
      GearControlSpec(id: 'gain', label: 'Input Gain'),
      GearControlSpec(id: 'low', label: 'Low (40Hz)'),
      GearControlSpec(id: 'mid_low', label: 'Mid Low (360Hz)'),
      GearControlSpec(id: 'mid_high', label: 'Mid High (800Hz)'),
      GearControlSpec(id: 'high', label: 'High (10kHz)'),
      GearControlSpec(id: 'old_school', label: 'Old School / VLE (Vintage Filter)'),
      GearControlSpec(id: 'master', label: 'Master Volume'),
    ],
  ),
  GearItem(
    id: 'amp_aguilar_tone_hammer',
    brand: 'Aguilar / Darkglass',
    name: 'Tone Hammer 500 / Microtubes',
    category: GearCategory.amp,
    subType: 'Bas pojačalo (Modern Bass Amp)',
    description: 'Butik bas glava sa Drive kontrolom i polu-parametričkim srednjim frekvencijama za studijski i live ton.',
    controls: [
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'drive', label: 'Drive (AGS Saturation)'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'mid_level', label: 'Mid Level'),
      GearControlSpec(id: 'mid_freq', label: 'Mid Freq'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'master', label: 'Master'),
    ],
  ),

  // ===========================================================================
  // NOVE PEDALE ZA BAS I AKUSTIČNU GITARU
  // ===========================================================================
  GearItem(
    id: 'pdl_tech21_sansamp_bass',
    brand: 'Tech 21',
    name: 'SansAmp Bass Driver DI',
    category: GearCategory.pedal,
    subType: 'Bas Preamp / Drive DI',
    description: 'Nezaobilazna bas pedala za snimanje i nastupe — simulira Ampeg lampaški drajv uz Blend čistog signala.',
    controls: [
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'blend', label: 'Blend (Dry <-> SansAmp)'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'presence', label: 'Presence'),
      GearControlSpec(id: 'drive', label: 'Drive'),
      GearControlSpec(id: 'mid', label: 'Mid'),
      GearControlSpec(id: 'bass', label: 'Bass'),
    ],
  ),
  GearItem(
    id: 'pdl_lr_baggs_venue_di',
    brand: 'LR Baggs / Fishman',
    name: 'Venue DI / Platinum Stage Acoustic Preamp',
    category: GearCategory.pedal,
    subType: 'Akustični Preamp / EQ DI',
    description: 'Akustični podni preamp sa Notch filterom protiv mikrofonije i finim EQ podešavanjem za ozvučene gitare.',
    controls: [
      GearControlSpec(
        id: 'phase',
        label: 'Phase Invert',
        type: ControlType.switchToggle,
        options: ['Normal', 'Inverted'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'low_mid', label: 'Low Mid'),
      GearControlSpec(id: 'hi_mid', label: 'Hi Mid'),
      GearControlSpec(id: 'presence', label: 'Presence / Treble'),
      GearControlSpec(id: 'notch', label: 'Anti-Feedback Notch'),
    ],
  ),
];

// =============================================================================
// STRUKTURA WIZARD-A ZA DODAVANJE OPREME (KORAK 1 -> KORAK 2 -> KORAK 3)
// =============================================================================

/// Korak 2 u Wizardu: konkretni oblik/podtip (npr. Strat, Tele, Les Paul ili Marshall, Fender, Vox)
class GearWizardSubtype {
  const GearWizardSubtype({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.itemIds,
    required this.defaultBrand,
    required this.defaultCustomName,
    required this.defaultSubType,
    required this.defaultKnobsCsv,
    this.defaultHasCoilSplit = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<String> itemIds;
  final String defaultBrand;
  final String defaultCustomName;
  final String defaultSubType;
  final String defaultKnobsCsv;
  final bool defaultHasCoilSplit;

  String localizedTitle(AppLanguage lang) =>
      I18nService.instance.localizeWizardSubtypeTitle(id, title, lang);

  String localizedSubtitle(AppLanguage lang) =>
      I18nService.instance.localizeWizardSubtypeSubtitle(id, subtitle, lang);

  String localizedCustomName(AppLanguage lang) =>
      I18nService.instance.localizeGearName(defaultCustomName, lang);
}

/// Korak 1 u Wizardu: glavna vrsta uređaja u okviru kategorije
/// (npr. Električna gitara, Akustična obična, Akustična ozvučena, Klasična, Bas gitara, Ukulele;
/// ili za pojačala: Sobno, Combo, Glava+Kabinet, Akustično, Bas).
class GearWizardType {
  const GearWizardType({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.emoji,
    required this.subtypes,
  });

  final String id;
  final String title;
  final String subtitle;
  final String emoji;
  final List<GearWizardSubtype> subtypes;

  String localizedTitle(AppLanguage lang) =>
      I18nService.instance.localizeWizardTypeTitle(id, title, lang);

  String localizedSubtitle(AppLanguage lang) =>
      I18nService.instance.localizeWizardTypeSubtitle(id, subtitle, lang);
}

List<GearWizardType> wizardStepsForCategory(GearCategory category) {
  switch (category) {
    case GearCategory.guitar:
      return const [
        GearWizardType(
          id: 'el_guitar',
          title: 'Električna gitara',
          subtitle: 'Stratocaster, Telecaster, Les Paul, SG, Superstrat, Poluakustična...',
          emoji: '🎸',
          subtypes: [
            GearWizardSubtype(
              id: 'strat',
              title: 'Stratocaster (SSS / HSS)',
              subtitle: 'Fender, Squier, Yamaha Pacifica i sve Strat kopije',
              itemIds: [
                'gtr_fender_strat_sss',
                'gtr_fender_strat_hss',
                'gtr_squier_cv_strat',
                'gtr_yamaha_pacifica_112v',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Stratocaster (SSS)',
              defaultSubType: 'Single-Coil (SSS) Strat',
              defaultKnobsCsv: 'Volume, Tone 1 (Neck), Tone 2 (Mid)',
            ),
            GearWizardSubtype(
              id: 'tele',
              title: 'Telecaster (SS / HH)',
              subtitle: 'Fender, Squier i sve Telecaster varijante',
              itemIds: [
                'gtr_fender_tele_ss',
                'gtr_squier_cv_tele',
                'gtr_fender_tele_deluxe_hh',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Telecaster (SS)',
              defaultSubType: 'Single-Coil (SS) Tele',
              defaultKnobsCsv: 'Volume, Tone',
            ),
            GearWizardSubtype(
              id: 'lp',
              title: 'Les Paul / Single-Cut (HH / P-90)',
              subtitle: 'Gibson, Epiphone, Kramer Assault, ESP LTD i LP kopije',
              itemIds: [
                'gtr_gibson_les_paul',
                'gtr_kramer_assault_fr',
                'gtr_esp_ltd_ec1000',
                'gtr_epiphone_casino_p90',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Les Paul (HH)',
              defaultSubType: 'Dual Humbucker (HH)',
              defaultKnobsCsv: 'Neck Vol, Neck Tone, Bridge Vol, Bridge Tone',
            ),
            GearWizardSubtype(
              id: 'sg_doublecut',
              title: 'SG / Double-Cut (HH / Coil-Split)',
              subtitle: 'Gibson SG, PRS Custom 24 i dvostruki izrez',
              itemIds: [
                'gtr_gibson_sg',
                'gtr_prs_custom24',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'SG Standard (HH)',
              defaultSubType: 'Dual Humbucker (HH)',
              defaultKnobsCsv: 'Neck Vol, Neck Tone, Bridge Vol, Bridge Tone',
            ),
            GearWizardSubtype(
              id: 'superstrat_metal',
              title: 'Superstrat / Metal (HSH / HH Floyd Rose)',
              subtitle: 'Ibanez RG, Jackson, Schecter, Charvel, Flying V / Explorer',
              itemIds: [
                'gtr_ibanez_rg_hsh',
                'gtr_jackson_dinky_soloist',
                'gtr_schecter_hellraiser',
                'gtr_charvel_pro_mod',
                'gtr_gibson_flying_v',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Superstrat (HH / HSH)',
              defaultSubType: 'Superstrat HH + Coil-Split',
              defaultKnobsCsv: 'Master Volume, Master Tone',
              defaultHasCoilSplit: true,
            ),
            GearWizardSubtype(
              id: 'offset',
              title: 'Offset (Jazzmaster / Jaguar)',
              subtitle: 'Fender Jazzmaster, Jaguar, Mustang za indie, surf i grunge',
              itemIds: [
                'gtr_fender_jazzmaster',
                'gtr_fender_jaguar',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Offset Guitar',
              defaultSubType: 'Offset Single-Coil',
              defaultKnobsCsv: 'Master Volume, Master Tone',
            ),
            GearWizardSubtype(
              id: 'hollow',
              title: 'Poluakustična / Hollowbody (ES-335 / Gretsch)',
              subtitle: 'Gibson ES-335, Gretsch Electromatic, Rickenbacker',
              itemIds: [
                'gtr_gibson_es335',
                'gtr_gretsch_electromatic',
                'gtr_rickenbacker_330',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Semi-Hollow (ES-335 stil)',
              defaultSubType: 'Semi-Hollow Dual Humbucker',
              defaultKnobsCsv: 'Neck Vol, Neck Tone, Bridge Vol, Bridge Tone',
            ),
          ],
        ),
        GearWizardType(
          id: 'acoustic_unplugged',
          title: 'Akustična gitara (Obična)',
          subtitle: 'Čelične žice bez elektronike — Dreadnought, Concert, Jumbo, 12-žičana',
          emoji: '🪕',
          subtypes: [
            GearWizardSubtype(
              id: 'aco_dread',
              title: 'Dreadnought / Western',
              subtitle: 'Martin D-28, Yamaha FG800/F310, Fender CD-60S',
              itemIds: [
                'gtr_martin_d28_acoustic',
                'gtr_yamaha_fg800_acoustic',
                'gtr_fender_cd60s_acoustic',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Akustična Dreadnought',
              defaultSubType: 'Akustična gitara (Dreadnought)',
              defaultKnobsCsv: 'Dinamika / Attack (0-10)',
            ),
            GearWizardSubtype(
              id: 'aco_concert',
              title: 'Concert / Auditorium (OM / Fingerstyle)',
              subtitle: 'Martin 000-18, Yamaha FS800, Taylor Academy',
              itemIds: [
                'gtr_martin_00018_auditorium',
                'gtr_yamaha_fs800_concert',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Akustična Concert / OM',
              defaultSubType: 'Akustična gitara (Concert / OM)',
              defaultKnobsCsv: 'Dinamika / Attack (0-10)',
            ),
            GearWizardSubtype(
              id: 'aco_jumbo_12',
              title: 'Jumbo & 12-žičana (12-String)',
              subtitle: 'Gibson J-45 / SJ-200, Guild / Takamine 12-String',
              itemIds: [
                'gtr_gibson_j45_jumbo',
                'gtr_guild_12string_acoustic',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Akustična Jumbo / 12-String',
              defaultSubType: 'Akustična gitara (Jumbo)',
              defaultKnobsCsv: 'Dinamika / Attack (0-10)',
            ),
          ],
        ),
        GearWizardType(
          id: 'acoustic_electro',
          title: 'Akustična gitara (Ozvučena)',
          subtitle: 'Sa ugrađenim preampom, piezo magnetom i EQ kontrolama na telu',
          emoji: '🔌',
          subtypes: [
            GearWizardSubtype(
              id: 'eaco_cutaway',
              title: 'Ozvučena sa 3-Band EQ Preampom',
              subtitle: 'Takamine GD30CE, Yamaha APX600/FGX, Fender CD-60SCE, Ibanez',
              itemIds: [
                'gtr_takamine_gd30ce_electro',
                'gtr_yamaha_apx600_electro',
                'gtr_fender_cd60sce_electro',
                'gtr_ibanez_aw54ce_electro',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Ozvučena Akustična (EQ)',
              defaultSubType: 'Ozvučena akustična (Cutaway EQ)',
              defaultKnobsCsv: 'Preamp Volume, Bass, Middle, Treble',
            ),
            GearWizardSubtype(
              id: 'eaco_auditorium',
              title: 'Grand Auditorium / Soundhole Preamp',
              subtitle: 'Taylor 214ce/114ce (ES2), Martin GPC-11E / D-X2E',
              itemIds: [
                'gtr_taylor_214ce_electro',
                'gtr_martin_gpc11e_electro',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Ozvučena Auditorium',
              defaultSubType: 'Ozvučena akustična (Auditorium)',
              defaultKnobsCsv: 'Master Volume, Active Bass, Active Treble',
            ),
          ],
        ),
        GearWizardType(
          id: 'classical_guitar',
          title: 'Klasična gitara (Najlonske žice)',
          subtitle: 'Tradicionalna španska, koncertna ili ozvučena klasična / flamenco',
          emoji: '🎶',
          subtypes: [
            GearWizardSubtype(
              id: 'cls_acoustic',
              title: 'Standardna klasična (Akustična)',
              subtitle: 'Yamaha C40 / CG, Córdoba C5, Alhambra 1C/4P',
              itemIds: [
                'gtr_yamaha_c40_classical',
                'gtr_cordoba_c5_classical',
                'gtr_alhambra_1c_classical',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Klasična gitara 4/4',
              defaultSubType: 'Klasična gitara (Najlonske žice)',
              defaultKnobsCsv: 'Dinamika / Projekcija (0-10)',
            ),
            GearWizardSubtype(
              id: 'cls_electro',
              title: 'Ozvučena klasična / Flamenco',
              subtitle: 'Yamaha NTX1/NCX1, Córdoba Stage / GK Studio',
              itemIds: [
                'gtr_yamaha_ntx1_electro_classical',
                'gtr_cordoba_stage_classical',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Ozvučena Klasična (EQ)',
              defaultSubType: 'Ozvučena klasična gitara (Piezo + EQ)',
              defaultKnobsCsv: 'Preamp Volume, Bass, Middle, Treble',
            ),
          ],
        ),
        GearWizardType(
          id: 'bass_guitar',
          title: 'Bas gitara',
          subtitle: 'Precision (P-Bass), Jazz (J-Bass), PJ i moderni aktivni 4/5-žičani bas',
          emoji: '🔊',
          subtypes: [
            GearWizardSubtype(
              id: 'bass_p_pj',
              title: 'Precision Bass (P-Bass / PJ)',
              subtitle: 'Fender P-Bass, Squier Classic Vibe, Yamaha BB (PJ)',
              itemIds: [
                'gtr_fender_precision_bass',
                'gtr_squier_cv_pbass',
                'gtr_yamaha_bb434_pjbass',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Precision Bass (P-Bass)',
              defaultSubType: 'Bas gitara (Precision Split-Coil)',
              defaultKnobsCsv: 'Master Volume, Master Tone',
            ),
            GearWizardSubtype(
              id: 'bass_jazz',
              title: 'Jazz Bass (J-Bass)',
              subtitle: 'Fender Jazz Bass, Sire Marcus Miller V7',
              itemIds: [
                'gtr_fender_jazz_bass',
                'gtr_sire_marcus_miller_v7',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Jazz Bass (J-Bass)',
              defaultSubType: 'Bas gitara (Jazz Dual Single-Coil)',
              defaultKnobsCsv: 'Neck Vol, Bridge Vol, Master Tone',
            ),
            GearWizardSubtype(
              id: 'bass_modern',
              title: 'Aktivni / Humbucker Bas',
              subtitle: 'Music Man StingRay, Ibanez SR Soundgear, Thunderbird',
              itemIds: [
                'gtr_musicman_stingray_bass',
                'gtr_ibanez_sr500e_bass',
                'gtr_epiphone_thunderbird_bass',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Aktivni Bas (3-Band EQ)',
              defaultSubType: 'Bas gitara (Modern Active HH)',
              defaultKnobsCsv: 'Volume, Balancer, Bass, Middle, Treble',
            ),
          ],
        ),
        GearWizardType(
          id: 'ukulele_inst',
          title: 'Ukulele',
          subtitle: 'Soprano, Concert i Tenor ukulele (akustični ili sa preampom)',
          emoji: '🏝️',
          subtypes: [
            GearWizardSubtype(
              id: 'uke_aco',
              title: 'Akustični Ukulele (Soprano / Concert / Tenor)',
              subtitle: 'Kala KA-15S, Flight NUS310, Ortega Tenor',
              itemIds: [
                'gtr_kala_ka15s_ukulele',
                'gtr_flight_nus310_ukulele',
                'gtr_ortega_tenor_ukulele',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Ukulele (Soprano / Concert)',
              defaultSubType: 'Ukulele (Akustični Soprano/Concert)',
              defaultKnobsCsv: 'Dinamika / Jačina (0-10)',
            ),
            GearWizardSubtype(
              id: 'uke_elec',
              title: 'Ozvučeni Ukulele (Sa Preampom)',
              subtitle: 'Kala KA-TE EQ, Fender Fullerton Ukulele',
              itemIds: [
                'gtr_kala_kate_electro_ukulele',
                'gtr_fender_fullerton_uke',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Ozvučeni Ukulele (EQ)',
              defaultSubType: 'Ukulele (Ozvučeni sa EQ)',
              defaultKnobsCsv: 'Preamp Volume, Bass, Treble',
            ),
          ],
        ),
      ];

    case GearCategory.amp:
      return const [
        GearWizardType(
          id: 'amp_practice_modeling',
          title: 'Sobno / Modeling pojačalo',
          subtitle: 'Za kuću, vežbanje i snimanje (Boss Katana, Yamaha THR, Spark, Mustang...)',
          emoji: '🏠',
          subtypes: [
            GearWizardSubtype(
              id: 'prac_boss_yamaha',
              title: 'Boss & Yamaha',
              subtitle: 'Boss Katana 50/100, Yamaha THR10/THR30II',
              itemIds: [
                'amp_boss_katana',
                'amp_yamaha_thr10',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Modeling Combo Amp',
              defaultSubType: 'Modeling Combo',
              defaultKnobsCsv: 'Gain, Bass, Middle, Treble, Reverb, Master',
            ),
            GearWizardSubtype(
              id: 'prac_spark_fender',
              title: 'Positive Grid & Fender',
              subtitle: 'Spark 40 / MINI, Fender Mustang LT25 / GTX',
              itemIds: [
                'amp_positive_grid_spark',
                'amp_fender_mustang_lt25',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Practice Amp (10W-25W)',
              defaultSubType: 'Solid-State Practice Combo',
              defaultKnobsCsv: 'Gain, Bass, Middle, Treble, Volume',
            ),
          ],
        ),
        GearWizardType(
          id: 'amp_combo_stage',
          title: 'Combo pojačalo (Lampaško / Tranzistorsko)',
          subtitle: 'Klasična 1x12 i 2x12 pojačala za probe, klubove i studio',
          emoji: '🔊',
          subtypes: [
            GearWizardSubtype(
              id: 'combo_fender',
              title: 'Fender (Clean / Blues / Tweed)',
              subtitle: 'Twin Reverb, Hot Rod Deluxe, Blues Jr, Princeton, Bassman',
              itemIds: [
                'amp_fender_twin_deluxe',
                'amp_fender_hot_rod_deluxe',
                'amp_fender_blues_jr',
                'amp_fender_princeton',
                'amp_fender_bassman_59',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Clean Tube Combo',
              defaultSubType: 'American Clean Tube',
              defaultKnobsCsv: 'Volume, Treble, Middle, Bass, Reverb',
            ),
            GearWizardSubtype(
              id: 'combo_vox',
              title: 'Vox (British Chime)',
              subtitle: 'Vox AC30 Custom, Vox AC15 Top Boost',
              itemIds: [
                'amp_vox_ac30',
                'amp_vox_ac15',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'British Chime Combo',
              defaultSubType: 'British Chime Tube',
              defaultKnobsCsv: 'Volume, Bass, Treble, Tone Cut, Master, Reverb',
            ),
            GearWizardSubtype(
              id: 'combo_marshall_orange',
              title: 'Marshall, Orange & Blackstar',
              subtitle: 'Marshall DSL40CR, Orange Crush/Rocker, Blackstar HT',
              itemIds: [
                'amp_marshall_dsl',
                'amp_orange_crush',
                'amp_blackstar_ht',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Crunch Combo Amp',
              defaultSubType: 'British Crunch Combo',
              defaultKnobsCsv: 'Gain, Bass, Middle, Treble, Presence, Master, Reverb',
            ),
            GearWizardSubtype(
              id: 'combo_roland',
              title: 'Roland (Stereo Solid-State)',
              subtitle: 'Roland JC-120 Jazz Chorus',
              itemIds: [
                'amp_roland_jc120',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Stereo Clean Combo',
              defaultSubType: 'Stereo Solid-State Combo',
              defaultKnobsCsv: 'Volume, Treble, Middle, Bass, Reverb, Chorus',
            ),
          ],
        ),
        GearWizardType(
          id: 'amp_head_cabinet',
          title: 'Glava + Kabinet (Stack)',
          subtitle: 'Snažne lampaške glave i 2x12 / 4x12 kabineti za rock i metal',
          emoji: '⚡',
          subtypes: [
            GearWizardSubtype(
              id: 'stack_marshall',
              title: 'Marshall & Orange (British Stack)',
              subtitle: 'JCM800 2203, 1959 Super Lead Plexi, Orange Tiny Terror',
              itemIds: [
                'amp_marshall_jcm800',
                'amp_marshall_plexi_1959',
                'amp_orange_tiny_terror',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'British Tube Head + Cab',
              defaultSubType: 'Classic British Tube Head',
              defaultKnobsCsv: 'Gain, Bass, Middle, Treble, Presence, Master',
            ),
            GearWizardSubtype(
              id: 'stack_high_gain',
              title: 'Mesa/Boogie, Peavey, EVH & Soldano',
              subtitle: 'Dual Rectifier, Peavey 6505, EVH 5150 III, Soldano SLO-100',
              itemIds: [
                'amp_mesa_rectifier',
                'amp_peavey_6505',
                'amp_evh_5150_iii',
                'amp_soldano_slo100',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'High-Gain Metal Head',
              defaultSubType: 'American High-Gain Metal Head',
              defaultKnobsCsv: 'Gain, Bass, Middle, Treble, Presence, Resonance, Master',
            ),
          ],
        ),
        GearWizardType(
          id: 'amp_acoustic_cat',
          title: 'Akustično pojačalo',
          subtitle: 'Za ozvučene akustične, klasične gitare i ukulele',
          emoji: '🌿',
          subtypes: [
            GearWizardSubtype(
              id: 'aco_fishman_boss',
              title: 'Fishman & Boss Acoustic',
              subtitle: 'Fishman Loudbox Mini/Artist, Boss Acoustic Singer',
              itemIds: [
                'amp_fishman_loudbox_mini',
                'amp_boss_acoustic_singer',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Acoustic Combo Amp',
              defaultSubType: 'Akustično pojačalo (Acoustic Combo)',
              defaultKnobsCsv: 'Gain, Low, Mid, High, Chorus, Reverb, Master',
            ),
            GearWizardSubtype(
              id: 'aco_marshall_fender',
              title: 'Marshall & Fender Acoustic',
              subtitle: 'Marshall AS50D, Fender Acoustic 100',
              itemIds: [
                'amp_marshall_as50d',
                'amp_fender_acoustic_100',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Acoustic Amp',
              defaultSubType: 'Akustično pojačalo (Acoustic Combo)',
              defaultKnobsCsv: 'Volume, Bass, Middle, Treble, Reverb',
            ),
          ],
        ),
        GearWizardType(
          id: 'amp_bass_cat',
          title: 'Bas pojačalo',
          subtitle: 'Combo i glave sa kabinetom za bas gitaru',
          emoji: '🎸',
          subtypes: [
            GearWizardSubtype(
              id: 'bass_ampeg_fender',
              title: 'Ampeg & Fender Rumble',
              subtitle: 'Ampeg SVT / Rocket Bass, Fender Rumble 40/100/500',
              itemIds: [
                'amp_ampeg_svt_rb',
                'amp_fender_rumble_100',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Bass Combo Amp',
              defaultSubType: 'Bas pojačalo (Bass Combo)',
              defaultKnobsCsv: 'Gain, Drive, Bass, Low-Mid, High-Mid, Treble, Master',
            ),
            GearWizardSubtype(
              id: 'bass_markbass_aguilar',
              title: 'Markbass & Aguilar / Darkglass',
              subtitle: 'Markbass Little Mark, Aguilar Tone Hammer',
              itemIds: [
                'amp_markbass_little_mark',
                'amp_aguilar_tone_hammer',
              ],
              defaultBrand: 'No-Name / Custom',
              defaultCustomName: 'Bass Head + Cab',
              defaultSubType: 'Bas pojačalo (Modern Bass Amp)',
              defaultKnobsCsv: 'Gain, Bass, Mid Low, Mid High, Treble, Master',
            ),
          ],
        ),
      ];

    case GearCategory.pedal:
      return const [
        GearWizardType(
          id: 'pdl_od_boost',
          title: 'Overdrive & Boost',
          subtitle: 'Blagi lampaški drajv, blues i zatezanje pojačala (Tight Boost)',
          emoji: '🔥',
          subtypes: [
            GearWizardSubtype(
              id: 'od_screamer',
              title: 'Tube Screamer & Boss Drive',
              subtitle: 'Ibanez TS9/TS808, Boss SD-1, Boss BD-2 Blues Driver',
              itemIds: [
                'pdl_ibanez_ts9',
                'pdl_boss_sd1',
                'pdl_boss_bd2',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Overdrive',
              defaultSubType: 'Overdrive',
              defaultKnobsCsv: 'Drive, Tone, Level',
            ),
            GearWizardSubtype(
              id: 'od_transparent',
              title: 'Transparentni Overdrive (Klon / Bluesbreaker)',
              subtitle: 'Klon Centaur, EHX Soul Food, Bluesbreaker, Morning Glory, OCD',
              itemIds: [
                'pdl_klon_centaur',
                'pdl_ehx_soul_food',
                'pdl_marshall_bluesbreaker',
                'pdl_jhs_morning_glory',
                'pdl_fulltone_ocd',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Transparent Overdrive',
              defaultSubType: 'Transparent Overdrive',
              defaultKnobsCsv: 'Gain, Treble, Output',
            ),
            GearWizardSubtype(
              id: 'od_booster',
              title: 'Clean & Preamp Booster',
              subtitle: 'TC Electronic Spark, Xotic EP Booster',
              itemIds: [
                'pdl_tc_spark',
                'pdl_xotic_ep_booster',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Clean Booster',
              defaultSubType: 'Clean & Mid Booster',
              defaultKnobsCsv: 'Gain, Bass, Treble, Level',
            ),
          ],
        ),
        GearWizardType(
          id: 'pdl_distortion',
          title: 'Distortion (Rock / Grunge / Metal)',
          subtitle: 'Snažno zasićenje za hard rock, grunge i heavy metal',
          emoji: '⚡',
          subtypes: [
            GearWizardSubtype(
              id: 'dist_classic',
              title: 'Rock & Grunge Distortion',
              subtitle: 'Boss DS-1, ProCo RAT 2, MXR Distortion+',
              itemIds: [
                'pdl_boss_ds1',
                'pdl_proco_rat2',
                'pdl_mxr_distortion_plus',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Distortion',
              defaultSubType: 'Distortion',
              defaultKnobsCsv: 'Distortion, Tone, Level',
            ),
            GearWizardSubtype(
              id: 'dist_metal',
              title: 'High-Gain Metal Distortion',
              subtitle: 'Boss MT-2 Metal Zone, Boss HM-2 Heavy Metal',
              itemIds: [
                'pdl_boss_mt2_metal_zone',
                'pdl_boss_hm2_heavy_metal',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Metal Distortion',
              defaultSubType: 'High-Gain Metal Distortion',
              defaultKnobsCsv: 'Dist, Low, Mid, High, Level',
            ),
          ],
        ),
        GearWizardType(
          id: 'pdl_fuzz_cat',
          title: 'Fuzz',
          subtitle: 'Debeli sustain i vintage psihodelični zvuk',
          emoji: '🌀',
          subtypes: [
            GearWizardSubtype(
              id: 'fuzz_all',
              title: 'Big Muff & Fuzz Face',
              subtitle: 'EHX Big Muff Pi, Green Russian, Dunlop Fuzz Face',
              itemIds: [
                'pdl_ehx_big_muff',
                'pdl_ehx_green_russian',
                'pdl_fuzz_face',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Fuzz Pedal',
              defaultSubType: 'Fuzz',
              defaultKnobsCsv: 'Sustain, Tone, Volume',
            ),
          ],
        ),
        GearWizardType(
          id: 'pdl_modulation',
          title: 'Modulacija (Chorus / Phaser / Tremolo)',
          subtitle: 'Prostorno širenje, rotacija i talasanje tona',
          emoji: '🌊',
          subtypes: [
            GearWizardSubtype(
              id: 'mod_chorus_sub',
              title: 'Chorus',
              subtitle: 'Boss CE-2W / CH-1, EHX Small Clone',
              itemIds: [
                'pdl_boss_ce2w',
                'pdl_ehx_small_clone',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Chorus',
              defaultSubType: 'Chorus / Modulation',
              defaultKnobsCsv: 'Rate, Depth, Level',
            ),
            GearWizardSubtype(
              id: 'mod_phase_flange_trem',
              title: 'Phaser, Uni-Vibe, Flanger & Tremolo',
              subtitle: 'MXR Phase 90, Uni-Vibe, Boss BF-3 Flanger, Boss TR-2 Tremolo',
              itemIds: [
                'pdl_mxr_phase90',
                'pdl_mxr_univibe',
                'pdl_boss_bf3_flanger',
                'pdl_boss_tr2',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Phaser / Tremolo',
              defaultSubType: 'Phaser / Modulation',
              defaultKnobsCsv: 'Speed, Depth, Level',
            ),
          ],
        ),
        GearWizardType(
          id: 'pdl_delay_reverb',
          title: 'Delay & Reverb (Eho i Prostor)',
          subtitle: 'Analogni i digitalni odjeci, spring i hall reverb',
          emoji: '⏱️',
          subtypes: [
            GearWizardSubtype(
              id: 'time_delay',
              title: 'Delay / Echo (Analog & Digital)',
              subtitle: 'Boss DD-8, MXR Carbon Copy, EHX Memory Man, TC Flashback, Line 6 DL4',
              itemIds: [
                'pdl_boss_dd8',
                'pdl_mxr_carbon_copy',
                'pdl_ehx_memory_man',
                'pdl_tc_flashback',
                'pdl_line6_dl4',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Delay / Echo',
              defaultSubType: 'Analog / Digital Delay',
              defaultKnobsCsv: 'Mix, Feedback, Time',
            ),
            GearWizardSubtype(
              id: 'time_reverb',
              title: 'Reverb (Prostor)',
              subtitle: 'Boss RV-6, Strymon BlueSky, TC Hall of Fame 2',
              itemIds: [
                'pdl_boss_rv6',
                'pdl_strymon_bluesky',
                'pdl_tc_hall_of_fame',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Reverb',
              defaultSubType: 'Reverb',
              defaultKnobsCsv: 'Mix, Tone, Decay',
            ),
          ],
        ),
        GearWizardType(
          id: 'pdl_dyn_utility',
          title: 'Wah, Kompresor, Bas & Akustik DI',
          subtitle: 'Filteri, pitch shifteri, kompresori, noise gate i DI pretpojačala',
          emoji: '🎛️',
          subtypes: [
            GearWizardSubtype(
              id: 'util_wah_pitch',
              title: 'Wah & Pitch / Octave',
              subtitle: 'Dunlop Cry Baby Wah, DigiTech Whammy, EHX Micro POG',
              itemIds: [
                'pdl_crybaby_wah',
                'pdl_digitech_whammy',
                'pdl_ehx_pog',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Wah / Filter',
              defaultSubType: 'Wah / Filter',
              defaultKnobsCsv: 'Pozicija pedale (0-10)',
            ),
            GearWizardSubtype(
              id: 'util_comp_gate',
              title: 'Kompresor & Noise Gate',
              subtitle: 'MXR Dyna Comp, Keeley Compressor, Boss CS-3, Boss NS-2',
              itemIds: [
                'pdl_mxr_dynacomp',
                'pdl_keeley_compressor',
                'pdl_boss_cs3',
                'pdl_boss_ns2',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Compressor',
              defaultSubType: 'Compressor / Sustainer',
              defaultKnobsCsv: 'Level, Tone, Sustain',
            ),
            GearWizardSubtype(
              id: 'util_di_preamp',
              title: 'Bas & Akustični Preamp / DI',
              subtitle: 'Tech 21 SansAmp Bass Driver, LR Baggs / Fishman Acoustic DI',
              itemIds: [
                'pdl_tech21_sansamp_bass',
                'pdl_lr_baggs_venue_di',
              ],
              defaultBrand: 'No-Name',
              defaultCustomName: 'Preamp / DI Box',
              defaultSubType: 'Preamp / EQ DI',
              defaultKnobsCsv: 'Volume, Bass, Mid, Treble, Drive',
            ),
          ],
        ),
      ];
  }
}

/// Podrazumevane kontrole za ručno unetu (Custom) opremu na osnovu kategorije i podtipa.
List<GearControlSpec> defaultControlsForCustom(
  GearCategory category,
  String subType,
) {
  final lower = subType.toLowerCase();
  switch (category) {
    case GearCategory.guitar:
      if ((lower.contains('klasič') || lower.contains('classic')) &&
          !lower.contains('ozvučen') &&
          !lower.contains('electro')) {
        return const [
          GearControlSpec(
            id: 'picking_pos',
            label: 'Pozicija desne ruke',
            type: ControlType.selector,
            options: [
              'Sul Ponticello (Kod kobilice)',
              'Ordinario (Iznad rozete)',
              'Sul Tasto (Bliže vratu)',
            ],
          ),
          GearControlSpec(
            id: 'articulation',
            label: 'Tehnika okidanja',
            type: ControlType.selector,
            options: ['Tirando (Arpeggio)', 'Apoyando (Melodija)', 'Rasgueado'],
          ),
          GearControlSpec(id: 'dynamics', label: 'Dinamika / Projekcija (0-10)'),
        ];
      }
      if (lower.contains('ukulele') &&
          !lower.contains('ozvučen') &&
          !lower.contains('electro') &&
          !lower.contains('eq')) {
        return const [
          GearControlSpec(
            id: 'picking_pos',
            label: 'Pozicija okidanja',
            type: ControlType.selector,
            options: [
              'Kod spoja vrata i tela (Toplo)',
              'Iznad rozete (Balansirano)',
              'Bliže kobilici (Svetlo)',
            ],
          ),
          GearControlSpec(id: 'dynamics', label: 'Dinamika / Jačina (0-10)'),
        ];
      }
      if ((lower.contains('akustič') || lower.contains('acoustic')) &&
          !lower.contains('ozvučen') &&
          !lower.contains('electro')) {
        return const [
          GearControlSpec(
            id: 'picking_pos',
            label: 'Pozicija desne ruke',
            type: ControlType.selector,
            options: [
              'Kod kobilice (Bright / Twang)',
              'Iznad rozete (Balansirano)',
              'Bliže vratu (Toplo / Meko)',
            ],
          ),
          GearControlSpec(
            id: 'articulation',
            label: 'Tehnika okidanja',
            type: ControlType.selector,
            options: ['Trzalica (Strumming)', 'Prsti (Fingerstyle)'],
          ),
          GearControlSpec(id: 'dynamics', label: 'Dinamika / Attack (0-10)'),
        ];
      }
      if (lower.contains('ozvučen') ||
          lower.contains('electro') ||
          lower.contains('piezo')) {
        return const [
          GearControlSpec(id: 'volume', label: 'Preamp Volume'),
          GearControlSpec(id: 'bass', label: 'Bass EQ'),
          GearControlSpec(id: 'middle', label: 'Middle EQ'),
          GearControlSpec(id: 'treble', label: 'Treble EQ'),
        ];
      }
      if (lower.contains('bas') || lower.contains('bass')) {
        if (lower.contains('jazz') || lower.contains('pj')) {
          return const [
            GearControlSpec(id: 'neck_vol', label: 'Neck Pickup Vol'),
            GearControlSpec(id: 'bridge_vol', label: 'Bridge Pickup Vol'),
            GearControlSpec(id: 'tone', label: 'Master Tone'),
          ];
        }
        if (lower.contains('active') || lower.contains('aktivni')) {
          return const [
            GearControlSpec(id: 'volume', label: 'Master Volume'),
            GearControlSpec(id: 'balancer', label: 'Pickup Balancer'),
            GearControlSpec(id: 'bass', label: 'Active Bass'),
            GearControlSpec(id: 'middle', label: 'Active Middle'),
            GearControlSpec(id: 'treble', label: 'Active Treble'),
          ];
        }
        return const [
          GearControlSpec(id: 'volume', label: 'Master Volume'),
          GearControlSpec(id: 'tone', label: 'Master Tone'),
        ];
      }
      if (lower.contains('hh') || lower.contains('les paul')) {
        return const [
          GearControlSpec(
            id: 'pickup',
            label: 'Prekidač (3-Way)',
            type: ControlType.selector,
            options: ['Bridge', 'Both (Middle)', 'Neck'],
          ),
          GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
          GearControlSpec(id: 'neck_tone', label: 'Neck Tone'),
          GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
          GearControlSpec(id: 'bridge_tone', label: 'Bridge Tone'),
        ];
      }
      return const [
        GearControlSpec(
          id: 'pickup',
          label: 'Magnet',
          type: ControlType.selector,
          options: [
            '1: Bridge',
            '2: Bridge + Middle',
            '3: Middle',
            '4: Neck + Middle',
            '5: Neck',
          ],
        ),
        GearControlSpec(id: 'volume', label: 'Volume'),
        GearControlSpec(id: 'tone', label: 'Tone'),
      ];

    case GearCategory.amp:
      if (lower.contains('akustično') || lower.contains('acoustic')) {
        return const [
          GearControlSpec(id: 'volume', label: 'Gain / Volume'),
          GearControlSpec(id: 'bass', label: 'Bass'),
          GearControlSpec(id: 'middle', label: 'Middle'),
          GearControlSpec(id: 'treble', label: 'Treble'),
          GearControlSpec(id: 'chorus', label: 'Chorus'),
          GearControlSpec(id: 'reverb', label: 'Reverb'),
          GearControlSpec(id: 'master', label: 'Master'),
        ];
      }
      if (lower.contains('bas')) {
        return const [
          GearControlSpec(id: 'gain', label: 'Gain'),
          GearControlSpec(id: 'drive', label: 'Drive / Grit'),
          GearControlSpec(id: 'bass', label: 'Bass'),
          GearControlSpec(id: 'middle', label: 'Middle'),
          GearControlSpec(id: 'treble', label: 'Treble'),
          GearControlSpec(id: 'master', label: 'Master Volume'),
        ];
      }
      return const [
        GearControlSpec(
          id: 'channel',
          label: 'Kanal',
          type: ControlType.selector,
          options: ['Clean', 'Crunch', 'Lead / Hi-Gain'],
        ),
        GearControlSpec(id: 'gain', label: 'Gain'),
        GearControlSpec(id: 'bass', label: 'Bass'),
        GearControlSpec(id: 'middle', label: 'Middle'),
        GearControlSpec(id: 'treble', label: 'Treble'),
        GearControlSpec(id: 'presence', label: 'Presence'),
        GearControlSpec(id: 'reverb', label: 'Reverb'),
        GearControlSpec(id: 'volume', label: 'Master Vol'),
      ];

    case GearCategory.pedal:
      if (lower.contains('delay')) {
        return const [
          GearControlSpec(id: 'mix', label: 'Mix / Level'),
          GearControlSpec(id: 'feedback', label: 'Feedback'),
          GearControlSpec(id: 'time', label: 'Time'),
        ];
      }
      if (lower.contains('reverb')) {
        return const [
          GearControlSpec(id: 'mix', label: 'Mix / Level'),
          GearControlSpec(id: 'tone', label: 'Tone'),
          GearControlSpec(id: 'decay', label: 'Decay'),
        ];
      }
      if (lower.contains('chorus') || lower.contains('mod')) {
        return const [
          GearControlSpec(id: 'rate', label: 'Rate'),
          GearControlSpec(id: 'depth', label: 'Depth'),
          GearControlSpec(id: 'level', label: 'Level'),
        ];
      }
      return const [
        GearControlSpec(id: 'drive', label: 'Drive / Gain'),
        GearControlSpec(id: 'tone', label: 'Tone'),
        GearControlSpec(id: 'level', label: 'Level'),
      ];
  }
}

/// Početni set opreme (kada korisnik prvi put pokrene aplikaciju) da može odmah da testira.
List<GearItem> defaultStarterGear() {
  return [
    kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_kramer_assault_fr'),
    kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_fender_strat_sss'),
    kBuiltInGearCatalog.firstWhere((g) => g.id == 'gtr_gibson_les_paul'),
    kBuiltInGearCatalog.firstWhere((g) => g.id == 'amp_boss_katana'),
    kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_ibanez_ts9'),
    kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_boss_ds1'),
    kBuiltInGearCatalog.firstWhere((g) => g.id == 'pdl_boss_dd8'),
  ];
}
