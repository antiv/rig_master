import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/gear_catalog.dart';
import '../models/gear_item.dart';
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
  late GearCategory _category;
  bool _customMode = false;
  String _search = '';
  late Set<String> _ownedIds;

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
    switch (cat) {
      case GearCategory.guitar:
        _subTypeCtrl.text = 'Humbucker / Single-Coil';
        _customKnobsCtrl.text = 'Volume, Tone';
      case GearCategory.amp:
        _subTypeCtrl.text = 'Combo / Head';
        _customKnobsCtrl.text = 'Gain, Bass, Middle, Treble, Reverb, Volume';
      case GearCategory.pedal:
        _subTypeCtrl.text = 'Overdrive / Effect';
        _customKnobsCtrl.text = 'Drive, Tone, Level';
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
                      ButtonSegment(value: true, label: Text('Ručni unos')),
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
                    hintText: 'Pretraži marku ili model (npr. Fender, TS9, Katana)...',
                    prefixIcon: Icon(LucideIcons.search, size: 18),
                  ),
                ),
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
                      TextField(
                        controller: _brandCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Proizvođač / Marka (npr. Yamaha, Peavey, Behringer)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _nameCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Naziv modela (npr. Pacifica 112V, Bandit 112)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _subTypeCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tip (npr. HSS Strat, Tube Combo, Overdrive, Delay)',
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _customKnobsCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Potenciometri (odvojeni zarezom)',
                          helperText: 'Npr: Gain, Bass, Middle, Treble, Volume',
                        ),
                      ),
                      const SizedBox(height: 20),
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

    final knobLabels = _customKnobsCtrl.text
        .split(',')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    final controls = <GearControlSpec>[];
    if (_category == GearCategory.guitar) {
      controls.add(
        const GearControlSpec(
          id: 'pickup',
          label: 'Magnet',
          type: ControlType.selector,
          options: ['Bridge', 'Bridge + Mid', 'Middle', 'Neck + Mid', 'Neck'],
        ),
      );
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

    final customItem = GearItem(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      brand: brand,
      name: name,
      category: _category,
      subType: subType,
      controls: controls,
      description: 'Ručno dodata oprema',
      isCustom: true,
    );

    widget.onAdd(customItem);
    Navigator.of(context).pop();
  }
}
