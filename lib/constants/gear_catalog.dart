import '../models/gear_item.dart';

/// Katalog najpoznatijih gitara, pojačala i pedala sa njihovim stvarnim kontrolama.
const List<GearItem> kBuiltInGearCatalog = [
  // ===========================================================================
  // GITARE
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
    description: 'Oštar srednji opseg i agresivan rock ugriz.',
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
    id: 'gtr_ibanez_rg_hsh',
    brand: 'Ibanez',
    name: 'RG / Superstrat (HSH)',
    category: GearCategory.guitar,
    subType: 'Superstrat (HSH / HH)',
    description: 'Visok izlaz magneta, idealna za solo deonice, rock i metal.',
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
    id: 'gtr_kramer_assault_fr',
    brand: 'Kramer',
    name: 'Assault FR (HH + Coil-Split)',
    category: GearCategory.guitar,
    subType: 'HH + Push/Pull Coil-Split (Floyd Rose)',
    description:
        'Single-cut mahagoni sa 25.5" skalom, 24 praga, Floyd Rose tremolom i Push-Pull Coil-Split opcijom (Humbucker ili Single-Coil).',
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
      GearControlSpec(id: 'bridge_vol', label: 'Bridge Vol'),
      GearControlSpec(id: 'neck_vol', label: 'Neck Vol'),
      GearControlSpec(id: 'tone', label: 'Master Tone'),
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

  // ===========================================================================
  // POJAČALA (AMPS)
  // ===========================================================================
  GearItem(
    id: 'amp_boss_katana',
    brand: 'Boss',
    name: 'Katana 50 / 100',
    category: GearCategory.amp,
    subType: 'Modeling Combo',
    description: 'Najpopularnije svestrano pojačalo sa 5 tipova preampa i ugrađenim efektima.',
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
    id: 'amp_marshall_dsl',
    brand: 'Marshall',
    name: 'DSL40CR / JCM800',
    category: GearCategory.amp,
    subType: 'British Tube Amp',
    description: 'Klasičan britanski lampaški crunch i high-gain.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Classic Clean', 'Crunch', 'OD1 (Lead)', 'OD2 (Hi-Gain)'],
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
    id: 'amp_fender_twin_deluxe',
    brand: 'Fender',
    name: "'65 Twin / Deluxe Reverb",
    category: GearCategory.amp,
    subType: 'American Clean Tube',
    description: 'Kristalni američki clean, dubok spring reverb i odlična baza za pedale.',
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
    id: 'amp_fender_blues_jr',
    brand: 'Fender',
    name: 'Blues Junior IV',
    category: GearCategory.amp,
    subType: 'Boutique Tube Combo',
    description: 'Toplo EL84 lampaško pojačalo sa FAT prekidačem za prirodni blues drajv.',
    controls: [
      GearControlSpec(
        id: 'fat_switch',
        label: 'FAT Switch',
        type: ControlType.switchToggle,
        options: ['Off', 'On (Mid Boost)'],
      ),
      GearControlSpec(id: 'volume', label: 'Volume (Gain)'),
      GearControlSpec(id: 'Master', label: 'Master'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Middle'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_vox_ac30',
    brand: 'Vox',
    name: 'AC15 / AC30 Top Boost',
    category: GearCategory.amp,
    subType: 'British Chime Tube',
    description: 'Prepoznatljivi britanski chime i dinamički overdrive.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Kanal',
        type: ControlType.selector,
        options: ['Normal', 'Top Boost'],
      ),
      GearControlSpec(id: 'volume', label: 'Top Boost Vol'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'tone_cut', label: 'Tone Cut'),
      GearControlSpec(id: 'master', label: 'Master Vol'),
      GearControlSpec(id: 'reverb', label: 'Reverb'),
    ],
  ),
  GearItem(
    id: 'amp_orange_crush',
    brand: 'Orange',
    name: 'Crush / Rockerverb',
    category: GearCategory.amp,
    subType: 'British Thick Crunch',
    description: 'Gust, kremast drajv sa izraženim srednjim tonovima.',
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
    id: 'amp_blackstar_ht',
    brand: 'Blackstar',
    name: 'HT Stage / ID:Core',
    category: GearCategory.amp,
    subType: 'Modern Versatile Amp',
    description: 'ISF kontrola omogućava prelaz između američkog (0) i britanskog (10) karaktera.',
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
  GearItem(
    id: 'amp_mesa_rectifier',
    brand: 'Mesa/Boogie',
    name: 'Dual Rectifier / Mark V',
    category: GearCategory.amp,
    subType: 'American High-Gain',
    description: 'Masivan američki high-gain za metal, hard rock i kristalni lead.',
    controls: [
      GearControlSpec(
        id: 'channel',
        label: 'Mode',
        type: ControlType.selector,
        options: ['Clean', 'Pushed', 'Vintage Hi-Gain', 'Modern Hi-Gain'],
      ),
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'bass', label: 'Bass'),
      GearControlSpec(id: 'middle', label: 'Mid'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'presence', label: 'Presence'),
      GearControlSpec(id: 'master', label: 'Master'),
    ],
  ),

  // ===========================================================================
  // PEDALE (PEDALS)
  // ===========================================================================
  GearItem(
    id: 'pdl_ibanez_ts9',
    brand: 'Ibanez',
    name: 'TS9 / TS808 Tube Screamer',
    category: GearCategory.pedal,
    subType: 'Overdrive',
    description: 'Klasik za mid-boost, blues drajv ili zatezanje lampaškog pojačala.',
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
    description: 'Asimetrični overdrive za topao grit i fokusirane solo deonice.',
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
    description: 'Pun opseg frekvencija od blagog breakup-a do jakog crunch-a.',
    controls: [
      GearControlSpec(id: 'level', label: 'Level'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'gain', label: 'Gain'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_ds1',
    brand: 'Boss',
    name: 'DS-1 Distortion',
    category: GearCategory.pedal,
    subType: 'Distortion',
    description: 'Oštar hard-clipping distorzion, standard za grunge i 80s/90s rock.',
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
    description: 'Od overdrive-a do masivnog fuzz-distortion tona (Filter radi obrnuto od Tone).',
    controls: [
      GearControlSpec(id: 'distortion', label: 'Distortion'),
      GearControlSpec(id: 'filter', label: 'Filter'),
      GearControlSpec(id: 'volume', label: 'Volume'),
    ],
  ),
  GearItem(
    id: 'pdl_ehx_big_muff',
    brand: 'Electro-Harmonix',
    name: 'Big Muff Pi',
    category: GearCategory.pedal,
    subType: 'Fuzz',
    description: 'Violin-like sustain i kremasti fuzz (Gilmour, Smashing Pumpkins, Jack White).',
    controls: [
      GearControlSpec(id: 'volume', label: 'Volume'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'sustain', label: 'Sustain'),
    ],
  ),
  GearItem(
    id: 'pdl_klon_centaur',
    brand: 'Wampler / EHX',
    name: 'Tumnus / Soul Food (Klon)',
    category: GearCategory.pedal,
    subType: 'Transparent Overdrive',
    description: 'Transparentni boost i overdrive koji čuva prirodni karakter gitare.',
    controls: [
      GearControlSpec(id: 'gain', label: 'Gain'),
      GearControlSpec(id: 'treble', label: 'Treble'),
      GearControlSpec(id: 'output', label: 'Output'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_ce2w',
    brand: 'Boss',
    name: 'CE-2W / CH-1 Chorus',
    category: GearCategory.pedal,
    subType: 'Chorus / Modulation',
    description: 'Širok, kristalni 80s clean i prostorna modulacija.',
    controls: [
      GearControlSpec(id: 'rate', label: 'Rate'),
      GearControlSpec(id: 'depth', label: 'Depth'),
      GearControlSpec(id: 'level', label: 'E.Level'),
    ],
  ),
  GearItem(
    id: 'pdl_mxr_phase90',
    brand: 'MXR',
    name: 'Phase 90',
    category: GearCategory.pedal,
    subType: 'Phaser / Modulation',
    description: 'Jednostavan, legendarni phaser sa jednim Speed potenciometrom.',
    controls: [
      GearControlSpec(id: 'speed', label: 'Speed'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_dd8',
    brand: 'Boss / MXR',
    name: 'DD-8 / Carbon Copy Delay',
    category: GearCategory.pedal,
    subType: 'Delay',
    description: 'Eho i prostorno ponavljanje za ambijentalne uvodne deonice i solo.',
    controls: [
      GearControlSpec(id: 'level', label: 'E.Level (Mix)'),
      GearControlSpec(id: 'feedback', label: 'Feedback'),
      GearControlSpec(id: 'delay_time', label: 'Delay Time'),
    ],
  ),
  GearItem(
    id: 'pdl_boss_rv6',
    brand: 'Boss / TC',
    name: 'RV-6 / Hall of Fame Reverb',
    category: GearCategory.pedal,
    subType: 'Reverb',
    description: 'Prostorni reverb (Spring, Plate, Hall, Ambient).',
    controls: [
      GearControlSpec(
        id: 'mode',
        label: 'Mode',
        type: ControlType.selector,
        options: ['Spring', 'Plate', 'Hall', 'Room', 'Modulate'],
      ),
      GearControlSpec(id: 'level', label: 'E.Level'),
      GearControlSpec(id: 'tone', label: 'Tone'),
      GearControlSpec(id: 'time', label: 'Time (Decay)'),
    ],
  ),
  GearItem(
    id: 'pdl_mxr_dynacomp',
    brand: 'MXR / Boss',
    name: 'Dyna Comp / CS-3 Compressor',
    category: GearCategory.pedal,
    subType: 'Compressor',
    description: 'Ujednačava dinamiku za funk, clean arpeđa i duži sustain.',
    controls: [
      GearControlSpec(id: 'output', label: 'Output / Level'),
      GearControlSpec(id: 'sensitivity', label: 'Sensitivity / Sustain'),
    ],
  ),
  GearItem(
    id: 'pdl_crybaby_wah',
    brand: 'Dunlop',
    name: 'Cry Baby Wah',
    category: GearCategory.pedal,
    subType: 'Wah / Filter',
    description: 'Ekspresivni wah filter za funk i rock solo deonice.',
    controls: [
      GearControlSpec(id: 'sweep', label: 'Intenzitet / Pozicija'),
    ],
  ),
];

/// Podrazumevane kontrole za ručno unetu (Custom) opremu na osnovu kategorije i podtipa.
List<GearControlSpec> defaultControlsForCustom(
  GearCategory category,
  String subType,
) {
  switch (category) {
    case GearCategory.guitar:
      if (subType.toLowerCase().contains('hh') ||
          subType.toLowerCase().contains('les paul')) {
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
      final lower = subType.toLowerCase();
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
