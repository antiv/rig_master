import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/gear_catalog.dart';
import '../models/gear_item.dart';
import '../services/tone_engine_service.dart';
import '../theme.dart';

class GearGarageScreen extends StatelessWidget {
  const GearGarageScreen({
    super.key,
    required this.userGear,
    required this.onAddGear,
    required this.onRemoveGear,
  });

  final List<GearItem> userGear;
  final ValueChanged<GearItem> onAddGear;
  final ValueChanged<String> onRemoveGear;

  @override
  Widget build(BuildContext context) {
    final guitars =
        userGear.where((g) => g.category == GearCategory.guitar).toList();
    final amps =
        userGear.where((g) => g.category == GearCategory.amp).toList();
    final pedals =
        userGear.where((g) => g.category == GearCategory.pedal).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
      children: [
        // Info kartica
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RigColors.bgSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: RigColors.border),
          ),
          child: const Row(
            children: [
              Icon(LucideIcons.slidersHorizontal, color: RigColors.amber, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Unesi svu opremu koju poseduješ. Kada zatražiš pesmu, RigMaster bira najbolju kombinaciju iz tvoje kolekcije i crta tačna podešavanja njenih potenciometara.',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: RigColors.textSecondary,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        _buildCategorySection(
          context: context,
          category: GearCategory.guitar,
          items: guitars,
          accentColor: RigColors.guitarCyan,
          icon: LucideIcons.guitar,
        ),
        const SizedBox(height: 20),

        _buildCategorySection(
          context: context,
          category: GearCategory.amp,
          items: amps,
          accentColor: RigColors.ampGold,
          icon: LucideIcons.speaker,
        ),
        const SizedBox(height: 20),

        _buildCategorySection(
          context: context,
          category: GearCategory.pedal,
          items: pedals,
          accentColor: RigColors.pedalCrimson,
          icon: LucideIcons.slidersVertical,
        ),
      ],
    );
  }

  Widget _buildCategorySection({
    required BuildContext context,
    required GearCategory category,
    required List<GearItem> items,
    required Color accentColor,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: accentColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${category.pluralSr.toUpperCase()} (${items.length})',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textPrimary,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: () => _openAddGearSheet(context, category),
              icon: Icon(LucideIcons.plus, size: 15, color: accentColor),
              label: Text(
                'Dodaj',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: accentColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        if (items.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: RigColors.bgSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: RigColors.borderSubtle),
            ),
            child: Column(
              children: [
                Text(
                  'Nemaš dodatu opremu u kategoriji ${category.pluralSr.toLowerCase()}.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: RigColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _openAddGearSheet(context, category),
                  icon: const Icon(LucideIcons.plus, size: 15),
                  label: Text('Dodaj (${category.labelSr})'),
                ),
              ],
            ),
          )
        else
          ...items.map(
            (item) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: RigColors.bgCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: RigColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.fullName,
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: RigColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              item.subType,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: accentColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => onRemoveGear(item.id),
                        tooltip: 'Ukloni iz opreme',
                        icon: const Icon(
                          LucideIcons.trash2,
                          size: 17,
                          color: RigColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: item.controls
                        .map(
                          (c) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: RigColors.bgSurface,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: RigColors.borderSubtle),
                            ),
                            child: Text(
                              c.label,
                              style: const TextStyle(
                                fontSize: 11,
                                color: RigColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  void _openAddGearSheet(BuildContext context, GearCategory initialCategory) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RigColors.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _AddGearBottomSheet(
        initialCategory: initialCategory,
        ownedIds: userGear.map((e) => e.id).toSet(),
        onAdd: onAddGear,
      ),
    );
  }
}

class _AddGearBottomSheet extends StatefulWidget {
  const _AddGearBottomSheet({
    required this.initialCategory,
    required this.ownedIds,
    required this.onAdd,
  });

  final GearCategory initialCategory;
  final Set<String> ownedIds;
  final ValueChanged<GearItem> onAdd;

  @override
  State<_AddGearBottomSheet> createState() => _AddGearBottomSheetState();
}

class _AddGearBottomSheetState extends State<_AddGearBottomSheet> {
  final _toneEngine = ToneEngineService();
  late GearCategory _category;
  bool _customMode = false;
  String _search = '';
  late Set<String> _ownedIds;
  bool _identifyingAi = false;
  bool _hasCoilSplit = false;
  String _customDescription = 'Ručno dodata oprema';
  List<GearControlSpec>? _aiDetectedControls;

  // Polja za Custom unos
  final _brandCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _subTypeCtrl = TextEditingController();
  final _customKnobsCtrl = TextEditingController(
    text: 'Gain, Bass, Middle, Treble, Volume',
  );

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
    _ownedIds = Set<String>.from(widget.ownedIds);
    _updateDefaultCustomControls(_category);
  }

  void _updateDefaultCustomControls(GearCategory cat) {
    _aiDetectedControls = null;
    _hasCoilSplit = false;
    _customDescription = 'Ručno dodata oprema';
    switch (cat) {
      case GearCategory.guitar:
        _subTypeCtrl.text = 'Single-Coil (SSS) / Strat';
        _customKnobsCtrl.text = 'Volume, Tone 1, Tone 2';
      case GearCategory.amp:
        _subTypeCtrl.text = 'Combo / Head';
        _customKnobsCtrl.text = 'Gain, Bass, Middle, Treble, Reverb, Volume';
      case GearCategory.pedal:
        _subTypeCtrl.text = 'Overdrive';
        _customKnobsCtrl.text = 'Drive, Tone, Level';
    }
  }

  List<({String label, String subType, String knobs, bool coilSplit})>
      _templatesForCategory(GearCategory cat) {
    switch (cat) {
      case GearCategory.guitar:
        return const [
          (
            label: 'Strat kopija (SSS - 3 singla)',
            subType: 'Single-Coil (SSS)',
            knobs: 'Volume, Tone (Neck), Tone (Middle)',
            coilSplit: false,
          ),
          (
            label: 'HH + Push/Pull Coil-Split',
            subType: 'HH + Push/Pull Coil-Split',
            knobs: 'Bridge Vol, Neck Vol, Master Tone',
            coilSplit: true,
          ),
          (
            label: 'Superstrat (HSS)',
            subType: 'HSS Superstrat',
            knobs: 'Volume, Tone',
            coilSplit: false,
          ),
          (
            label: 'Les Paul / SG kopija (HH)',
            subType: 'Dual Humbucker (HH)',
            knobs: 'Neck Vol, Neck Tone, Bridge Vol, Bridge Tone',
            coilSplit: false,
          ),
          (
            label: 'Tele kopija (SS)',
            subType: 'Single-Coil (SS) Tele',
            knobs: 'Volume, Tone',
            coilSplit: false,
          ),
        ];
      case GearCategory.amp:
        return const [
          (
            label: 'Sobno pojačalo (Clean/Drive)',
            subType: 'Solid-State Practice Combo',
            knobs: 'Gain, Bass, Middle, Treble, Volume',
            coilSplit: false,
          ),
          (
            label: 'Lampaško Combo',
            subType: 'Tube Combo Amp',
            knobs: 'Gain, Bass, Middle, Treble, Reverb, Master',
            coilSplit: false,
          ),
          (
            label: 'High-Gain / Višekanalno',
            subType: 'High-Gain Multi-Channel',
            knobs: 'Gain, Bass, Middle, Treble, Presence, Master',
            coilSplit: false,
          ),
        ];
      case GearCategory.pedal:
        return const [
          (
            label: 'No-name Overdrive',
            subType: 'Overdrive',
            knobs: 'Drive, Tone, Level',
            coilSplit: false,
          ),
          (
            label: 'No-name Distortion',
            subType: 'Hard-Clipping Distortion',
            knobs: 'Distortion, Tone, Level',
            coilSplit: false,
          ),
          (
            label: 'No-name Fuzz',
            subType: 'Fuzz',
            knobs: 'Sustain, Tone, Volume',
            coilSplit: false,
          ),
          (
            label: 'No-name Delay / Echo',
            subType: 'Analog / Digital Delay',
            knobs: 'Mix, Feedback, Time',
            coilSplit: false,
          ),
          (
            label: 'No-name Chorus',
            subType: 'Chorus / Modulation',
            knobs: 'Rate, Depth, Level',
            coilSplit: false,
          ),
        ];
    }
  }

  Future<void> _identifyWithAi([String? queryOverride]) async {
    final q = (queryOverride ??
            '${_brandCtrl.text.trim()} ${_nameCtrl.text.trim()}'.trim())
        .trim();
    if (q.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Upiši naziv marke ili modela (npr. Kramer Assault FR) pa klikni na AI Prepoznaj.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _identifyingAi = true;
      _customMode = true;
    });

    try {
      final item = await _toneEngine.identifyGearSpecs(
        query: q,
        category: _category,
      );
      if (!mounted) return;

      final knobs = item.controls
          .where((c) => c.type == ControlType.knob)
          .map((c) => c.label)
          .join(', ');
      final hasSplit = item.controls.any(
            (c) =>
                c.id.toLowerCase().contains('coil') ||
                c.label.toLowerCase().contains('split'),
          ) ||
          item.subType.toLowerCase().contains('split');

      setState(() {
        _identifyingAi = false;
        _brandCtrl.text = item.brand;
        _nameCtrl.text = item.name;
        _subTypeCtrl.text = item.subType;
        if (knobs.isNotEmpty) {
          _customKnobsCtrl.text = knobs;
        }
        _hasCoilSplit = hasSplit;
        _customDescription = item.description;
        _aiDetectedControls = item.controls;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _identifyingAi = false);
    }
  }

  @override
  void dispose() {
    _brandCtrl.dispose();
    _nameCtrl.dispose();
    _subTypeCtrl.dispose();
    _customKnobsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogItems = kBuiltInGearCatalog.where((item) {
      if (item.category != _category) return false;
      if (_search.trim().isEmpty) return true;
      final q = _search.toLowerCase();
      return item.fullName.toLowerCase().contains(q) ||
          item.subType.toLowerCase().contains(q) ||
          item.description.toLowerCase().contains(q);
    }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      minChildSize: 0.55,
      maxChildSize: 0.94,
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 14,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Ručica modala
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: RigColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Dodaj u Moju opremu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(value: false, label: Text('Katalog')),
                      ButtonSegment(value: true, label: Text('Ručni / AI')),
                    ],
                    selected: {_customMode},
                    onSelectionChanged: (s) =>
                        setState(() => _customMode = s.first),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Izbor kategorije (Gitara / Pojačalo / Pedala)
              Row(
                children: GearCategory.values.map((cat) {
                  final selected = cat == _category;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: ChoiceChip(
                        selected: selected,
                        showCheckmark: false,
                        selectedColor: RigColors.amber,
                        backgroundColor: RigColors.bgSurface,
                        onSelected: (_) {
                          setState(() {
                            _category = cat;
                            _updateDefaultCustomControls(cat);
                          });
                        },
                        label: Center(
                          child: Text(
                            cat.pluralSr,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: selected
                                  ? const Color(0xFF111318)
                                  : RigColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 12),

              if (!_customMode) ...[
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: const InputDecoration(
                    hintText:
                        'Pretraži marku ili model (npr. Kramer, Fender, TS9)...',
                    prefixIcon: Icon(LucideIcons.search, size: 18),
                  ),
                ),
                if (_search.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => _identifyWithAi(_search.trim()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: RigColors.amberGlow,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: RigColors.amber.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.sparkles,
                            size: 16,
                            color: RigColors.amberLight,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Nema u katalogu? AI Prepoznaj karakteristike za "${_search.trim()}"',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: RigColors.amberLight,
                              ),
                            ),
                          ),
                          const Icon(
                            LucideIcons.chevronRight,
                            size: 16,
                            color: RigColors.amberLight,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: catalogItems.length,
                    itemBuilder: (context, i) {
                      final item = catalogItems[i];
                      final alreadyOwned = _ownedIds.contains(item.id);
                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: RigColors.bgCard,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: alreadyOwned
                                ? RigColors.ledGreen.withValues(alpha: 0.5)
                                : RigColors.border,
                          ),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          title: Text(
                            item.fullName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: RigColors.textPrimary,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 2),
                              Text(
                                '${item.subType} • ${item.description}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: RigColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          trailing: FilledButton.tonal(
                            onPressed: alreadyOwned
                                ? null
                                : () {
                                    widget.onAdd(item);
                                    setState(() => _ownedIds.add(item.id));
                                  },
                            child: Text(alreadyOwned ? 'Dodato ✓' : 'Dodaj'),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ] else ...[
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      // Brzi šabloni za kopije i no-name opremu
                      const Text(
                        'BRZI ŠABLONI (KOPIJE I NO-NAME OPREMA)',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: RigColors.textMuted,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _templatesForCategory(_category).map((tpl) {
                            return Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ActionChip(
                                backgroundColor: RigColors.bgSurface,
                                side: const BorderSide(color: RigColors.border),
                                label: Text(
                                  tpl.label,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                onPressed: () {
                                  setState(() {
                                    _aiDetectedControls = null;
                                    _subTypeCtrl.text = tpl.subType;
                                    _customKnobsCtrl.text = tpl.knobs;
                                    _hasCoilSplit = tpl.coilSplit;
                                  });
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _brandCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Marka (npr. Kramer, RotmanStraus)',
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Model (npr. Assault FR, Strat)',
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // AI dugme za automatsko pronalaženje kontrola
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed:
                              _identifyingAi ? null : () => _identifyWithAi(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: RigColors.amberLight,
                            side: BorderSide(
                              color: RigColors.amber.withValues(alpha: 0.6),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 11),
                          ),
                          icon: _identifyingAi
                              ? const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: RigColors.amberLight,
                                  ),
                                )
                              : const Icon(LucideIcons.sparkles, size: 16),
                          label: Text(
                            _identifyingAi
                                ? 'AI traži specifikacije i potenciometre...'
                                : 'AI Prepoznaj karakteristike i kontrole modela',
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _subTypeCtrl,
                        decoration: const InputDecoration(
                          labelText:
                              'Tip / Magneti (npr. HH + Coil-Split, SSS Strat, Overdrive)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _customKnobsCtrl,
                        onChanged: (_) => _aiDetectedControls = null,
                        decoration: const InputDecoration(
                          labelText: 'Potenciometri (odvojeni zarezom)',
                          helperText: 'Npr: Bridge Vol, Neck Vol, Master Tone',
                        ),
                      ),
                      if (_category == GearCategory.guitar) ...[
                        const SizedBox(height: 10),
                        SwitchListTile.adaptive(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                          tileColor: RigColors.bgSurface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: const BorderSide(color: RigColors.border),
                          ),
                          activeThumbColor: RigColors.amber,
                          value: _hasCoilSplit,
                          onChanged: (val) {
                            setState(() {
                              _hasCoilSplit = val;
                              if (val &&
                                  !_subTypeCtrl.text
                                      .toLowerCase()
                                      .contains('split')) {
                                _subTypeCtrl.text =
                                    '${_subTypeCtrl.text} + Coil-Split';
                              }
                            });
                          },
                          title: const Text(
                            'Push-Pull Coil-Split (Single-Coil mod)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: RigColors.textPrimary,
                            ),
                          ),
                          subtitle: const Text(
                            'Gasi jedan kalem hambakera tako da radi kao Single-Coil',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: RigColors.textSecondary,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: FilledButton.icon(
                          onPressed: _saveCustomGear,
                          icon: const Icon(LucideIcons.plus, size: 18),
                          label: const Text(
                            'Sačuvaj i dodaj u Moju opremu',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _saveCustomGear() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;

    final brand = _brandCtrl.text.trim();
    final subType = _subTypeCtrl.text.trim().isEmpty
        ? _category.labelSr
        : _subTypeCtrl.text.trim();

    List<GearControlSpec> controls;
    if (_aiDetectedControls != null && _aiDetectedControls!.isNotEmpty) {
      controls = List<GearControlSpec>.from(_aiDetectedControls!);
      if (_category == GearCategory.guitar &&
          _hasCoilSplit &&
          !controls.any((c) => c.id.toLowerCase().contains('coil'))) {
        controls.insert(
          1,
          const GearControlSpec(
            id: 'coil_split',
            label: 'Coil-Split (Push/Pull)',
            type: ControlType.switchToggle,
            options: ['Humbucker (Uvučen)', 'Single-Coil (Izvučen)'],
          ),
        );
      }
    } else {
      final knobLabels = _customKnobsCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      controls = <GearControlSpec>[];
      if (_category == GearCategory.guitar) {
        final is3Way = subType.toLowerCase().contains('hh') ||
            subType.toLowerCase().contains('les paul') ||
            subType.toLowerCase().contains('sg') ||
            _hasCoilSplit;
        controls.add(
          GearControlSpec(
            id: 'pickup',
            label: is3Way ? 'Magnet (3-Way)' : 'Magnet (5-Way)',
            type: ControlType.selector,
            options: is3Way
                ? const ['Bridge', 'Bridge + Neck', 'Neck']
                : const [
                    'Bridge',
                    'Bridge + Mid',
                    'Middle',
                    'Neck + Mid',
                    'Neck'
                  ],
          ),
        );
        if (_hasCoilSplit) {
          controls.add(
            const GearControlSpec(
              id: 'coil_split',
              label: 'Coil-Split (Push/Pull)',
              type: ControlType.switchToggle,
              options: ['Humbucker (Uvučen)', 'Single-Coil (Izvučen)'],
            ),
          );
        }
      } else if (_category == GearCategory.amp) {
        controls.add(
          const GearControlSpec(
            id: 'channel',
            label: 'Kanal',
            type: ControlType.selector,
            options: ['Clean', 'Crunch', 'Lead'],
          ),
        );
      }

      if (knobLabels.isEmpty) {
        controls.addAll(defaultControlsForCustom(_category, subType));
      } else {
        for (final lbl in knobLabels) {
          controls.add(
            GearControlSpec(
              id: lbl.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_'),
              label: lbl,
              type: ControlType.knob,
            ),
          );
        }
      }
    }

    final customItem = GearItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      brand: brand,
      name: name,
      category: _category,
      subType: subType,
      controls: controls,
      description: _customDescription,
      isCustom: true,
    );

    widget.onAdd(customItem);
    Navigator.of(context).pop();
  }
}
