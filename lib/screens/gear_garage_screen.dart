import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/gear_catalog.dart';
import '../models/gear_item.dart';
import '../services/i18n_service.dart';
import '../services/store_partner_service.dart';
import '../services/tone_engine_service.dart';
import '../theme.dart';
import '../widgets/gear_silhouette_icon.dart';
import 'tuner_metronome_screen.dart';

class GearGarageScreen extends StatelessWidget {
  const GearGarageScreen({
    super.key,
    required this.userGear,
    required this.onAddGear,
    required this.onRemoveGear,
    this.onUpdateGear,
  });

  final List<GearItem> userGear;
  final ValueChanged<GearItem> onAddGear;
  final ValueChanged<String> onRemoveGear;
  final ValueChanged<GearItem>? onUpdateGear;

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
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
          child: Row(
            children: [
              const Icon(
                LucideIcons.slidersHorizontal,
                color: RigColors.amber,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  i18n.myGarageSubtitle,
                  style: const TextStyle(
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
          categoryLabel: i18n.categoryGuitars,
          items: guitars,
          accentColor: RigColors.guitarCyan,
          icon: LucideIcons.guitar,
        ),
        const SizedBox(height: 20),

        _buildCategorySection(
          context: context,
          category: GearCategory.amp,
          categoryLabel: i18n.categoryAmps,
          items: amps,
          accentColor: RigColors.ampGold,
          icon: LucideIcons.speaker,
        ),
        const SizedBox(height: 20),

        _buildCategorySection(
          context: context,
          category: GearCategory.pedal,
          categoryLabel: i18n.categoryPedals,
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
    required String categoryLabel,
    required List<GearItem> items,
    required Color accentColor,
    required IconData icon,
  }) {
    final i18n = I18nService.instance;
    final activeCount = items.where((g) => g.isEnabled).length;
    final countText = activeCount < items.length
        ? '$activeCount/${items.length}'
        : '${items.length}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 18, color: accentColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${categoryLabel.toUpperCase()} ($countText)',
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
                i18n.addBtn,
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
                  i18n.noGearInCategory(categoryLabel),
                  style: const TextStyle(
                    fontSize: 13,
                    color: RigColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _openAddGearSheet(context, category),
                  icon: const Icon(LucideIcons.plus, size: 15),
                  label: Text('${i18n.addBtn} ($categoryLabel)'),
                ),
              ],
            ),
          )
        else
          ...items.map((item) {
            final isEnabled = item.isEnabled;
            final note = item.unavailableNote.trim();
            return Container(
              key: Key('gear_card_${item.id}'),
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isEnabled ? RigColors.bgCard : RigColors.bgSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isEnabled ? RigColors.border : RigColors.borderSubtle,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: onUpdateGear != null
                              ? () => _openEditGearSheet(context, item)
                              : null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.localizedFullName(i18n.language),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: isEnabled
                                      ? RigColors.textPrimary
                                      : RigColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.localizedSubType(i18n.language),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isEnabled
                                      ? accentColor
                                      : accentColor.withValues(alpha: 0.45),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (onUpdateGear != null)
                        IconButton(
                          key: Key('gear_toggle_${item.id}'),
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            if (isEnabled) {
                              _openDisableGearDialog(context, item);
                            } else {
                              onUpdateGear!(
                                item.copyWith(
                                  isEnabled: true,
                                  unavailableNote: '',
                                ),
                              );
                            }
                          },
                          tooltip: isEnabled
                              ? i18n.gearDisableTooltip
                              : i18n.gearEnableBtn,
                          icon: Icon(
                            isEnabled ? LucideIcons.power : LucideIcons.powerOff,
                            size: 16,
                            color: isEnabled
                                ? RigColors.ledGreen
                                : RigColors.textMuted,
                          ),
                        ),
                      if (item.category == GearCategory.guitar)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () => TunerMetronomeScreen.open(
                            context,
                            initialTab: StudioToolTab.tuner,
                            initialGear: item,
                            userGear: userGear,
                          ),
                          tooltip: i18n.tunerTitle,
                          icon: const Icon(
                            LucideIcons.gauge,
                            size: 16,
                            color: RigColors.guitarCyan,
                          ),
                        ),
                      if (onUpdateGear != null)
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(
                            minWidth: 34,
                            minHeight: 34,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () => _openEditGearSheet(context, item),
                          tooltip: i18n.editGearTitle,
                          icon: const Icon(
                            LucideIcons.pencil,
                            size: 16,
                            color: RigColors.amberLight,
                          ),
                        ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        constraints: const BoxConstraints(
                          minWidth: 34,
                          minHeight: 34,
                        ),
                        padding: EdgeInsets.zero,
                        onPressed: () => onRemoveGear(item.id),
                        tooltip: i18n.removeBtnTooltip,
                        icon: const Icon(
                          LucideIcons.trash2,
                          size: 16,
                          color: RigColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                  if (!isEnabled) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: RigColors.amber.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: RigColors.amber.withValues(alpha: 0.28),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            LucideIcons.powerOff,
                            size: 13,
                            color: RigColors.amberLight,
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(6),
                              onTap: onUpdateGear != null
                                  ? () => _openDisableGearDialog(
                                        context,
                                        item,
                                        isEditingNote: true,
                                      )
                                  : null,
                              child: Text(
                                note.isNotEmpty
                                    ? '${i18n.gearDisabledBadge} · $note'
                                    : i18n.gearDisabledBadge,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: RigColors.amberLight,
                                ),
                              ),
                            ),
                          ),
                          if (onUpdateGear != null) ...[
                            const SizedBox(width: 8),
                            InkWell(
                              key: Key('gear_enable_btn_${item.id}'),
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => onUpdateGear!(
                                item.copyWith(
                                  isEnabled: true,
                                  unavailableNote: '',
                                ),
                              ),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: RigColors.amber.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  i18n.gearEnableBtn,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w800,
                                    color: RigColors.amberLight,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Opacity(
                    opacity: isEnabled ? 1.0 : 0.5,
                    child: Wrap(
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
                                border: Border.all(
                                  color: RigColors.borderSubtle,
                                ),
                              ),
                              child: Text(
                                c.localizedLabel(i18n.language),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: RigColors.textSecondary,
                                ),
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  Future<void> _openDisableGearDialog(
    BuildContext context,
    GearItem item, {
    bool isEditingNote = false,
  }) async {
    if (onUpdateGear == null) return;
    final note = await showDialog<String>(
      context: context,
      builder: (_) => _DisableGearNoteDialog(
        item: item,
        isEditingNote: isEditingNote,
      ),
    );
    if (note == null) return;
    onUpdateGear!(
      item.copyWith(
        isEnabled: false,
        unavailableNote: note.trim(),
      ),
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

  void _openEditGearSheet(BuildContext context, GearItem item) {
    if (onUpdateGear == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RigColors.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _EditGearBottomSheet(
        item: item,
        onUpdate: onUpdateGear!,
      ),
    );
  }
}

class _DisableGearNoteDialog extends StatefulWidget {
  const _DisableGearNoteDialog({
    required this.item,
    required this.isEditingNote,
  });

  final GearItem item;
  final bool isEditingNote;

  @override
  State<_DisableGearNoteDialog> createState() => _DisableGearNoteDialogState();
}

class _DisableGearNoteDialogState extends State<_DisableGearNoteDialog> {
  late final TextEditingController _noteCtrl;

  @override
  void initState() {
    super.initState();
    _noteCtrl = TextEditingController(text: widget.item.unavailableNote);
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    return AlertDialog(
      backgroundColor: RigColors.bgCard,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: RigColors.border),
      ),
      title: Text(
        widget.isEditingNote
            ? i18n.editNoteTooltip
            : i18n.disableGearDialogTitle,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w800,
          color: RigColors.textPrimary,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            i18n.disableGearDialogMessage(
              widget.item.localizedFullName(i18n.language),
            ),
            style: const TextStyle(
              fontSize: 13,
              color: RigColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('disable_gear_note_field'),
            controller: _noteCtrl,
            maxLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: i18n.gearUnavailableNoteLabel,
              hintText: i18n.gearUnavailableNoteHint,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(
            i18n.cancelBtn,
            style: const TextStyle(color: RigColors.textSecondary),
          ),
        ),
        FilledButton(
          key: const Key('disable_gear_confirm_btn'),
          style: FilledButton.styleFrom(
            backgroundColor: RigColors.amber,
            foregroundColor: const Color(0xFF111318),
          ),
          onPressed: () => Navigator.of(context).pop(_noteCtrl.text.trim()),
          child: Text(
            widget.isEditingNote
                ? i18n.saveChangesBtn
                : i18n.disableGearConfirmBtn,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }
}

// =============================================================================
// MODAL ZA IZMENU OPREME I SVIH NJENIH ELEMENATA / KONTROLA
// =============================================================================
class _EditGearBottomSheet extends StatefulWidget {
  const _EditGearBottomSheet({
    required this.item,
    required this.onUpdate,
  });

  final GearItem item;
  final ValueChanged<GearItem> onUpdate;

  @override
  State<_EditGearBottomSheet> createState() => _EditGearBottomSheetState();
}

class _EditGearBottomSheetState extends State<_EditGearBottomSheet> {
  late final TextEditingController _brandCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _subTypeCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _unavailableNoteCtrl;
  late bool _isEnabled;
  late List<_EditableControl> _controls;

  @override
  void initState() {
    super.initState();
    _brandCtrl = TextEditingController(text: widget.item.brand);
    _nameCtrl = TextEditingController(text: widget.item.name);
    _subTypeCtrl = TextEditingController(text: widget.item.subType);
    _descriptionCtrl = TextEditingController(text: widget.item.description);
    _unavailableNoteCtrl =
        TextEditingController(text: widget.item.unavailableNote);
    _isEnabled = widget.item.isEnabled;

    _controls = widget.item.controls.map((c) {
      return _EditableControl(
        id: c.id,
        labelCtrl: TextEditingController(text: c.label),
        type: c.type,
        optionsCtrl: TextEditingController(text: c.options.join(', ')),
      );
    }).toList();
  }

  @override
  void dispose() {
    _brandCtrl.dispose();
    _nameCtrl.dispose();
    _subTypeCtrl.dispose();
    _descriptionCtrl.dispose();
    _unavailableNoteCtrl.dispose();
    for (final c in _controls) {
      c.labelCtrl.dispose();
      c.optionsCtrl.dispose();
    }
    super.dispose();
  }

  void _addControl() {
    setState(() {
      _controls.add(
        _EditableControl(
          id: 'ctrl_${DateTime.now().millisecondsSinceEpoch}_${_controls.length}',
          labelCtrl: TextEditingController(text: 'Nova kontrola'),
          type: ControlType.knob,
          optionsCtrl: TextEditingController(),
        ),
      );
    });
  }

  void _removeControl(int index) {
    setState(() {
      final removed = _controls.removeAt(index);
      removed.labelCtrl.dispose();
      removed.optionsCtrl.dispose();
    });
  }

  void _saveChanges() {
    final i18n = I18nService.instance;
    final name = _nameCtrl.text.trim();
    final effectiveName = name.isNotEmpty ? name : widget.item.name;

    final updatedControls = <GearControlSpec>[];
    for (var i = 0; i < _controls.length; i++) {
      final ec = _controls[i];
      final lbl = ec.labelCtrl.text.trim();
      final finalLabel = lbl.isNotEmpty ? lbl : 'Kontrola ${i + 1}';
      final options = ec.optionsCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      updatedControls.add(
        GearControlSpec(
          id: ec.id.isNotEmpty
              ? ec.id
              : 'ctrl_${finalLabel.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}',
          label: finalLabel,
          type: ec.type,
          options: options,
        ),
      );
    }

    final updatedItem = widget.item.copyWith(
      brand: _brandCtrl.text.trim(),
      name: effectiveName,
      subType: _subTypeCtrl.text.trim(),
      description: _descriptionCtrl.text.trim(),
      controls: updatedControls,
      isCustom: true,
      isEnabled: _isEnabled,
      unavailableNote: _isEnabled ? '' : _unavailableNoteCtrl.text.trim(),
    );

    widget.onUpdate(updatedItem);
    Navigator.of(context).pop();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(i18n.gearUpdatedNotification),
        backgroundColor: RigColors.bgCard,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.90,
      minChildSize: 0.55,
      maxChildSize: 0.95,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      i18n.editGearTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 20),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView(
                  controller: scrollController,
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.only(top: 8, bottom: 24),
                  children: [
                    // Marka i Model
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _brandCtrl,
                            decoration: InputDecoration(
                              labelText: i18n.brandFieldLabel,
                              hintText: i18n.brandFieldHint,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: _nameCtrl,
                            decoration: InputDecoration(
                              labelText: i18n.modelFieldLabel,
                              hintText: i18n.modelFieldHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Tip / Magneti
                    TextField(
                      controller: _subTypeCtrl,
                      decoration: InputDecoration(
                        labelText: i18n.subTypeFieldLabel,
                        hintText: i18n.subTypeFieldHint,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Opis
                    TextField(
                      controller: _descriptionCtrl,
                      decoration: InputDecoration(
                        labelText: i18n.gearDescriptionLabel,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Dostupnost za predlog tona + napomena
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: RigColors.bgSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _isEnabled
                              ? RigColors.borderSubtle
                              : RigColors.amber.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Column(
                        children: [
                          SwitchListTile(
                            key: const Key('edit_gear_enabled_switch'),
                            contentPadding: EdgeInsets.zero,
                            dense: true,
                            activeThumbColor: RigColors.amber,
                            title: Text(
                              i18n.gearAvailableForDialerLabel,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: RigColors.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              i18n.gearAvailableForDialerSubtitle,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: RigColors.textSecondary,
                              ),
                            ),
                            value: _isEnabled,
                            onChanged: (val) => setState(() => _isEnabled = val),
                          ),
                          if (!_isEnabled) ...[
                            const SizedBox(height: 6),
                            TextField(
                              key: const Key('edit_gear_unavailable_note'),
                              controller: _unavailableNoteCtrl,
                              maxLines: 2,
                              textCapitalization: TextCapitalization.sentences,
                              decoration: InputDecoration(
                                labelText: i18n.gearUnavailableNoteLabel,
                                hintText: i18n.gearUnavailableNoteHint,
                              ),
                            ),
                            const SizedBox(height: 8),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // KONTROLE
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            i18n.controlsSectionTitle,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: RigColors.amber,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilledButton.tonalIcon(
                          onPressed: _addControl,
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                          ),
                          icon: const Icon(LucideIcons.plus, size: 14),
                          label: Text(
                            i18n.addBtn,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Lista kontrola
                    for (var i = 0; i < _controls.length; i++) ...[
                      _buildControlEditCard(i),
                      const SizedBox(height: 10),
                    ],

                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _addControl,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 11),
                          foregroundColor: RigColors.amberLight,
                          side: const BorderSide(color: RigColors.border),
                        ),
                        icon: const Icon(LucideIcons.plus, size: 16),
                        label: Text(
                          i18n.addControlBtn,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: FilledButton.icon(
                        onPressed: _saveChanges,
                        icon: const Icon(LucideIcons.save, size: 18),
                        label: Text(
                          i18n.saveChangesBtn,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildControlEditCard(int index) {
    final i18n = I18nService.instance;
    final ctrl = _controls[index];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: RigColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RigColors.borderSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: ctrl.labelCtrl,
                  decoration: InputDecoration(
                    labelText: i18n.controlNameLabel,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              IconButton(
                onPressed: () => _removeControl(index),
                tooltip: i18n.deleteControlTooltip,
                icon: const Icon(
                  LucideIcons.trash2,
                  size: 18,
                  color: RigColors.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<ControlType>(
            isExpanded: true,
            initialValue: ctrl.type,
            decoration: InputDecoration(
              labelText: i18n.controlTypeLabel,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
            ),
            items: [
              DropdownMenuItem(
                value: ControlType.knob,
                child: Text(
                  i18n.controlTypeKnob,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              DropdownMenuItem(
                value: ControlType.selector,
                child: Text(
                  i18n.controlTypeSelector,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              DropdownMenuItem(
                value: ControlType.switchToggle,
                child: Text(
                  i18n.controlTypeSwitch,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                ctrl.type = val;
                if (val != ControlType.knob &&
                    ctrl.optionsCtrl.text.trim().isEmpty) {
                  ctrl.optionsCtrl.text = val == ControlType.selector
                      ? 'Clean, Crunch, Lead'
                      : 'Off, On';
                }
              });
            },
          ),
          if (ctrl.type != ControlType.knob) ...[
            const SizedBox(height: 10),
            TextField(
              controller: ctrl.optionsCtrl,
              decoration: InputDecoration(
                labelText: i18n.selectorOptionsLabel,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _EditableControl {
  _EditableControl({
    required this.id,
    required this.labelCtrl,
    required this.type,
    required this.optionsCtrl,
  });

  String id;
  TextEditingController labelCtrl;
  ControlType type;
  TextEditingController optionsCtrl;
}

// =============================================================================
// MODAL ZA DODAVANJE OPREME (KATALOG ILI RUČNO / AI)
// =============================================================================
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

  // Stanje Čarobnjaka (Wizard Korak 1 -> Korak 2 -> Korak 3)
  GearWizardType? _selectedType;
  GearWizardSubtype? _selectedSubtype;

  // Polja za Custom unos
  final _searchCtrl = TextEditingController();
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
    final i18n = I18nService.instance;
    _aiDetectedControls = null;
    _hasCoilSplit = false;
    _customDescription = i18n.customGearDescription;
    switch (cat) {
      case GearCategory.guitar:
        _brandCtrl.text = 'Custom';
        _nameCtrl.text = i18n.language == AppLanguage.sr ? 'Stratocaster Kopija' : 'Stratocaster Copy';
        _subTypeCtrl.text = 'Single-Coil (SSS) / Strat';
        _customKnobsCtrl.text = 'Volume, Tone 1, Tone 2';
      case GearCategory.amp:
        _brandCtrl.text = 'Custom';
        _nameCtrl.text = i18n.language == AppLanguage.sr ? 'Sobno kombo pojačalo' : 'Practice Combo Amp';
        _subTypeCtrl.text = 'Combo / Head';
        _customKnobsCtrl.text = 'Gain, Bass, Middle, Treble, Reverb, Volume';
      case GearCategory.pedal:
        _brandCtrl.text = 'No-Name';
        _nameCtrl.text = 'Overdrive';
        _subTypeCtrl.text = 'Overdrive';
        _customKnobsCtrl.text = 'Drive, Tone, Level';
    }
  }

  void _applySubtypeToCustomForm(GearWizardSubtype subtype) {
    final i18n = I18nService.instance;
    setState(() {
      _aiDetectedControls = null;
      _brandCtrl.text = subtype.defaultBrand;
      _nameCtrl.text = subtype.localizedCustomName(i18n.language);
      _subTypeCtrl.text = i18n.localizeSubType(subtype.defaultSubType);
      _customKnobsCtrl.text = subtype.defaultKnobsCsv;
      _hasCoilSplit = subtype.defaultHasCoilSplit;
      _customDescription = '${i18n.customLabel} (${subtype.localizedTitle(i18n.language)})';
      _customMode = true;
    });
  }

  void _quickAddNoNameFromSubtype(GearWizardSubtype subtype) {
    final i18n = I18nService.instance;
    _brandCtrl.text = subtype.defaultBrand;
    _nameCtrl.text = subtype.localizedCustomName(i18n.language);
    _subTypeCtrl.text = i18n.localizeSubType(subtype.defaultSubType);
    _customKnobsCtrl.text = subtype.defaultKnobsCsv;
    _hasCoilSplit = subtype.defaultHasCoilSplit;
    _customDescription = '${i18n.genericNoNameDevice} (${subtype.localizedTitle(i18n.language)})';
    _aiDetectedControls = null;
    _saveCustomGear(closeSheet: false);
  }

  List<
      ({
        String label,
        String defaultBrand,
        String defaultName,
        String subType,
        String knobs,
        bool coilSplit
      })> _templatesForCategory(GearCategory cat, [AppLanguage? lang]) {
    final language = lang ?? I18nService.instance.language;
    final isSr = language == AppLanguage.sr;
    switch (cat) {
      case GearCategory.guitar:
        return [
          (
            label: isSr ? 'Strat kopija (SSS)' : 'Strat Copy (SSS)',
            defaultBrand: 'No-Name / Custom',
            defaultName: 'Stratocaster Copy',
            subType: 'Single-Coil (SSS)',
            knobs: 'Volume, Tone (Neck), Tone (Middle)',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Les Paul / SG kopija (HH)' : 'Les Paul / SG Copy (HH)',
            defaultBrand: 'No-Name / Custom',
            defaultName: 'Les Paul Copy',
            subType: 'Dual Humbucker (HH)',
            knobs: 'Neck Vol, Neck Tone, Bridge Vol, Bridge Tone',
            coilSplit: false,
          ),
          (
            label: 'HH + Push/Pull Coil-Split',
            defaultBrand: 'Custom',
            defaultName: 'HH Superstrat (Coil-Split)',
            subType: 'HH + Push/Pull Coil-Split',
            knobs: 'Master Volume, Master Tone',
            coilSplit: true,
          ),
          (
            label: isSr ? 'Tele kopija (SS)' : 'Tele Copy (SS)',
            defaultBrand: 'No-Name / Custom',
            defaultName: 'Telecaster Copy',
            subType: 'Single-Coil (SS) Tele',
            knobs: 'Volume, Tone',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Akustična (Obična)' : 'Acoustic (Standard)',
            defaultBrand: 'No-Name / Custom',
            defaultName: isSr ? 'Akustična Dreadnought' : 'Acoustic Dreadnought',
            subType: isSr ? 'Akustična gitara (Dreadnought)' : 'Acoustic Guitar (Dreadnought)',
            knobs: isSr ? 'Dinamika / Attack (0-10)' : 'Dynamics / Attack (0-10)',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Akustična (Ozvučena EQ)' : 'Electro-Acoustic (EQ)',
            defaultBrand: 'No-Name / Custom',
            defaultName: isSr ? 'Ozvučena Akustična' : 'Electro-Acoustic Guitar',
            subType: isSr ? 'Ozvučena akustična (Cutaway EQ)' : 'Electro-Acoustic (Cutaway EQ)',
            knobs: 'Preamp Volume, Bass, Middle, Treble',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Klasična (Najlon)' : 'Classical (Nylon)',
            defaultBrand: 'No-Name / Custom',
            defaultName: isSr ? 'Klasična gitara 4/4' : 'Classical Guitar 4/4',
            subType: isSr ? 'Klasična gitara (Najlonske žice)' : 'Classical Guitar (Nylon Strings)',
            knobs: isSr ? 'Dinamika / Projekcija (0-10)' : 'Dynamics / Projection (0-10)',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Bas gitara (P-Bass / J-Bass)' : 'Bass Guitar (P-Bass / J-Bass)',
            defaultBrand: 'No-Name / Custom',
            defaultName: 'Electric Bass Guitar',
            subType: isSr ? 'Bas gitara (Jazz / Precision)' : 'Bass Guitar (Jazz / Precision)',
            knobs: 'Neck Vol, Bridge Vol, Master Tone',
            coilSplit: false,
          ),
          (
            label: 'Ukulele',
            defaultBrand: 'No-Name / Custom',
            defaultName: 'Ukulele (Soprano / Concert)',
            subType: isSr ? 'Ukulele (Akustični Soprano/Concert)' : 'Ukulele (Acoustic Soprano/Concert)',
            knobs: isSr ? 'Dinamika / Jačina (0-10)' : 'Dynamics / Volume (0-10)',
            coilSplit: false,
          ),
        ];
      case GearCategory.amp:
        return [
          (
            label: isSr ? 'Sobno pojačalo (Clean/Drive)' : 'Practice Amp (Clean/Drive)',
            defaultBrand: 'No-Name',
            defaultName: 'Practice Combo Amp',
            subType: 'Solid-State Practice Combo',
            knobs: 'Gain, Bass, Middle, Treble, Volume',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Lampaško Combo' : 'Tube Combo Amp',
            defaultBrand: 'Custom',
            defaultName: 'Tube Combo Amp',
            subType: 'Tube Combo Amp',
            knobs: 'Gain, Bass, Middle, Treble, Reverb, Master',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Glava + Kabinet (High-Gain)' : 'Head + Cab (High-Gain)',
            defaultBrand: 'Custom',
            defaultName: 'High-Gain Head + Cab',
            subType: 'High-Gain Multi-Channel',
            knobs: 'Gain, Bass, Middle, Treble, Presence, Master',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Akustično pojačalo' : 'Acoustic Amp',
            defaultBrand: 'No-Name',
            defaultName: 'Acoustic Combo Amp',
            subType: isSr ? 'Akustično pojačalo (Acoustic Combo)' : 'Acoustic Amplifier (Combo)',
            knobs: 'Volume, Bass, Middle, Treble, Chorus, Reverb',
            coilSplit: false,
          ),
          (
            label: isSr ? 'Bas pojačalo' : 'Bass Amp',
            defaultBrand: 'No-Name',
            defaultName: 'Bass Combo Amp',
            subType: isSr ? 'Bas pojačalo (Bass Combo)' : 'Bass Amplifier (Bass Combo)',
            knobs: 'Gain, Drive, Bass, Low-Mid, High-Mid, Treble, Master',
            coilSplit: false,
          ),
        ];
      case GearCategory.pedal:
        return [
          (
            label: isSr ? 'No-name Overdrive' : 'No-Name Overdrive',
            defaultBrand: 'No-Name',
            defaultName: 'Overdrive',
            subType: 'Overdrive',
            knobs: 'Drive, Tone, Level',
            coilSplit: false,
          ),
          (
            label: isSr ? 'No-name Distortion' : 'No-Name Distortion',
            defaultBrand: 'No-Name',
            defaultName: 'Distortion',
            subType: 'Hard-Clipping Distortion',
            knobs: 'Distortion, Tone, Level',
            coilSplit: false,
          ),
          (
            label: isSr ? 'No-name Fuzz' : 'No-Name Fuzz',
            defaultBrand: 'No-Name',
            defaultName: 'Fuzz',
            subType: 'Fuzz',
            knobs: 'Sustain, Tone, Volume',
            coilSplit: false,
          ),
          (
            label: isSr ? 'No-name Delay / Echo' : 'No-Name Delay / Echo',
            defaultBrand: 'No-Name',
            defaultName: 'Delay / Echo',
            subType: 'Analog / Digital Delay',
            knobs: 'Mix, Feedback, Time',
            coilSplit: false,
          ),
          (
            label: isSr ? 'No-name Chorus' : 'No-Name Chorus',
            defaultBrand: 'No-Name',
            defaultName: 'Chorus',
            subType: 'Chorus / Modulation',
            knobs: 'Rate, Depth, Level',
            coilSplit: false,
          ),
        ];
    }
  }

  bool get _isUnpluggedInstrumentInForm {
    if (_category != GearCategory.guitar) return false;
    final subId = _selectedSubtype?.id ?? '';
    final typeId = _selectedType?.id ?? '';
    final subText = _subTypeCtrl.text.toLowerCase();
    final hasElectro = subId == 'cls_electro' ||
        subId.startsWith('eaco_') ||
        subId == 'uke_elec' ||
        typeId == 'acoustic_electro' ||
        subText.contains('ozvučen') ||
        subText.contains('electro') ||
        subText.contains('piezo') ||
        subText.contains('preamp') ||
        subText.contains('eq');
    if (hasElectro) return false;
    return typeId == 'acoustic_unplugged' ||
        typeId == 'classical_guitar' ||
        typeId == 'ukulele_inst' ||
        subId.startsWith('aco_') ||
        subId == 'cls_acoustic' ||
        subId == 'uke_aco' ||
        subText.contains('akustičn') ||
        subText.contains('acoustic') ||
        subText.contains('klasičn') ||
        subText.contains('classical') ||
        subText.contains('najlon') ||
        subText.contains('nylon') ||
        subText.contains('ukulele') ||
        subText.contains('uke');
  }

  bool get _isElectricGuitarInForm {
    if (_category != GearCategory.guitar) return false;
    if (_isUnpluggedInstrumentInForm) return false;
    final typeId = _selectedType?.id ?? '';
    final subId = _selectedSubtype?.id ?? '';
    final subText = _subTypeCtrl.text.toLowerCase();
    if (typeId.isNotEmpty && typeId != 'el_guitar') return false;
    if (subId.isNotEmpty &&
        (subId.startsWith('aco_') ||
            subId.startsWith('eaco_') ||
            subId.startsWith('cls_') ||
            subId.startsWith('bass_') ||
            subId.startsWith('uke_'))) {
      return false;
    }
    if (subText.contains('akustičn') ||
        subText.contains('acoustic') ||
        subText.contains('klasičn') ||
        subText.contains('classical') ||
        subText.contains('najlon') ||
        subText.contains('nylon') ||
        subText.contains('ukulele') ||
        subText.contains('uke') ||
        subText.contains('bas') ||
        subText.contains('bass') ||
        subText.contains('precision') ||
        subText.contains('jazz bass')) {
      return false;
    }
    return true;
  }

  Future<void> _identifyWithAi([String? queryOverride]) async {
    if (_identifyingAi) return;
    final q = queryOverride ??
        '${_brandCtrl.text.trim()} ${_nameCtrl.text.trim()}'.trim();
    if (q.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Upiši naziv marke ili modela (npr. Musima Euro Classic ili Kramer Assault) pa klikni na AI Prepoznaj.',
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
        wizardTypeId: _selectedType?.id,
        wizardTypeTitle: _selectedType?.title,
        wizardSubtypeId: _selectedSubtype?.id,
        wizardSubtypeTitle: _selectedSubtype?.title,
        subTypeHint: _subTypeCtrl.text,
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
        _hasCoilSplit = _isElectricGuitarInForm && hasSplit;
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
    _searchCtrl.dispose();
    _brandCtrl.dispose();
    _nameCtrl.dispose();
    _subTypeCtrl.dispose();
    _customKnobsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;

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
      initialChildSize: 0.88,
      minChildSize: 0.55,
      maxChildSize: 0.95,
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      i18n.addEquipmentTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SegmentedButton<bool>(
                    segments: [
                      ButtonSegment(value: false, label: Text(i18n.tabCatalog)),
                      ButtonSegment(value: true, label: Text(i18n.tabManualAi)),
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
                  final label = cat == GearCategory.guitar
                      ? i18n.categoryGuitars
                      : (cat == GearCategory.amp
                          ? i18n.categoryAmps
                          : i18n.categoryPedals);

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
                            _selectedType = null;
                            _selectedSubtype = null;
                            _search = '';
                            _searchCtrl.clear();
                            _updateDefaultCustomControls(cat);
                          });
                        },
                        label: Center(
                          child: Text(
                            label,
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
                  controller: _searchCtrl,
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: i18n.searchPlaceholder,
                    prefixIcon: const Icon(LucideIcons.search, size: 18),
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            icon: const Icon(LucideIcons.x, size: 16),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _search = '');
                            },
                          )
                        : null,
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
                              i18n.notInCatalogAiSearch(_search.trim()),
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
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount: catalogItems.length,
                      itemBuilder: (context, i) =>
                          _buildCatalogItemTile(catalogItems[i], i18n),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  _buildWizardNavigationHeader(),
                  const SizedBox(height: 10),
                  Expanded(
                    child: _buildWizardContent(scrollController, i18n),
                  ),
                ],
              ] else ...[
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    clipBehavior: Clip.none,
                    padding: const EdgeInsets.only(top: 8, bottom: 24),
                    children: [
                      // Ako je korisnik došao iz čarobnjaka (Korak 1 / Korak 2 / Korak 3),
                      // prikaži izabrani kontekst i dugme Nazad umesto svih opštih šablona
                      if (_selectedType != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: RigColors.bgSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: RigColors.border),
                          ),
                          child: Row(
                            children: [
                              InkWell(
                                borderRadius: BorderRadius.circular(8),
                                onTap: () => setState(() => _customMode = false),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: RigColors.bgCard,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: RigColors.amber.withValues(alpha: 0.5)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        LucideIcons.arrowLeft,
                                        size: 14,
                                        color: RigColors.amberLight,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        i18n.backBtn,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: RigColors.amberLight,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              GearSilhouetteIcon(
                                id: _selectedSubtype?.id ?? _selectedType!.id,
                                category: _category,
                                size: 32,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      i18n.selectedCategoryHeader,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800,
                                        color: RigColors.amberLight,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _selectedSubtype == null
                                          ? _selectedType!.localizedTitle(i18n.language)
                                          : '${_selectedType!.localizedTitle(i18n.language)}  ›  ${_selectedSubtype!.localizedTitle(i18n.language)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: RigColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_selectedSubtype == null &&
                            _selectedType!.subtypes.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              children: _selectedType!.subtypes.map((sub) {
                                return Padding(
                                  padding: const EdgeInsets.only(right: 6),
                                  child: ActionChip(
                                    backgroundColor: RigColors.bgSurface,
                                    side: const BorderSide(color: RigColors.border),
                                    label: Text(
                                      sub.localizedTitle(i18n.language),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    onPressed: () {
                                      _selectedSubtype = sub;
                                      _applySubtypeToCustomForm(sub);
                                    },
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ] else ...[
                        // Brzi šabloni samo kada korisnik NIJE izabrao vrstu u Koraku 1/2
                        Text(
                          i18n.quickTemplatesTitle,
                          style: const TextStyle(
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
                                      _brandCtrl.text = tpl.defaultBrand;
                                      _nameCtrl.text = tpl.defaultName;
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
                      ],
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _brandCtrl,
                              decoration: InputDecoration(
                                labelText: i18n.brandFieldLabel,
                                hintText: i18n.brandFieldHint,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _nameCtrl,
                              decoration: InputDecoration(
                                labelText: i18n.modelFieldLabel,
                                hintText: i18n.modelFieldHint,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // AI dugme za automatsko pronalaženje kontrola / karakteristika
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
                                ? i18n.aiIdentifyingProgress
                                : (_isUnpluggedInstrumentInForm
                                    ? i18n.aiIdentifyAcousticBtn
                                    : i18n.aiIdentifyBtn),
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
                        onChanged: (_) => setState(() {}),
                        decoration: InputDecoration(
                          labelText: i18n.subTypeFieldLabel,
                          hintText: i18n.subTypeFieldHint,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (_isUnpluggedInstrumentInForm)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: RigColors.bgSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: RigColors.borderSubtle),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                LucideIcons.music,
                                size: 18,
                                color: RigColors.amberLight,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  i18n.unpluggedInfo,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: RigColors.textSecondary,
                                    height: 1.35,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        TextField(
                          controller: _customKnobsCtrl,
                          onChanged: (_) => _aiDetectedControls = null,
                          decoration: InputDecoration(
                            labelText: i18n.knobsFieldLabel,
                            helperText: i18n.knobsFieldHelper,
                          ),
                        ),
                      if (_isElectricGuitarInForm) ...[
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
                          title: Text(
                            i18n.coilSplitSwitchTitle,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: RigColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            i18n.coilSplitSwitchSubtitle,
                            style: const TextStyle(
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
                          label: Text(
                            i18n.saveGearBtn,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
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

  Widget _buildWizardNavigationHeader() {
    final stepNumber = _selectedType == null
        ? 1
        : (_selectedSubtype == null ? 2 : 3);
    final i18n = I18nService.instance;
    final stepTitle = switch (stepNumber) {
      1 => _category == GearCategory.guitar
          ? i18n.wizardStep1Guitars
          : (_category == GearCategory.amp
              ? i18n.wizardStep1Amps
              : i18n.wizardStep1Pedals),
      2 => _category == GearCategory.guitar
          ? i18n.wizardStep2Guitars
          : (_category == GearCategory.amp
              ? i18n.wizardStep2Amps
              : i18n.wizardStep2Pedals),
      _ => i18n.wizardStep3,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: RigColors.bgSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: RigColors.borderSubtle),
      ),
      child: Row(
        children: [
          if (stepNumber > 1) ...[
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                setState(() {
                  if (_selectedSubtype != null) {
                    _selectedSubtype = null;
                  } else {
                    _selectedType = null;
                  }
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: RigColors.bgCard,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: RigColors.amber.withValues(alpha: 0.5)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      LucideIcons.arrowLeft,
                      size: 14,
                      color: RigColors.amberLight,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      i18n.backBtn,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: RigColors.amberLight,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  stepTitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: RigColors.amberLight,
                    letterSpacing: 0.6,
                  ),
                ),
                if (_selectedType != null) ...[
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      GearSilhouetteIcon(
                        id: _selectedSubtype?.id ?? _selectedType!.id,
                        category: _category,
                        size: 18,
                        showContainer: false,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _selectedSubtype == null
                              ? _selectedType!.localizedTitle(i18n.language)
                              : '${_selectedType!.localizedTitle(i18n.language)}  ›  ${_selectedSubtype!.localizedTitle(i18n.language)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: RigColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
          // Tri tačkice progresa
          Row(
            children: List.generate(3, (idx) {
              final active = (idx + 1) <= stepNumber;
              return Container(
                width: (idx + 1) == stepNumber ? 16 : 6,
                height: 6,
                margin: const EdgeInsets.only(left: 4),
                decoration: BoxDecoration(
                  color: active ? RigColors.amber : RigColors.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildWizardContent(
    ScrollController scrollController,
    I18nService i18n,
  ) {
    final steps = wizardStepsForCategory(_category);

    // KORAK 1: Izbor glavne vrste uređaja (npr. El. gitara, Akustična obična, Ozvučena, Klasična, Bas, Ukulele)
    if (_selectedType == null) {
      return ListView.builder(
        controller: scrollController,
        itemCount: steps.length,
        itemBuilder: (context, index) {
          final type = steps[index];
          final totalModels = type.subtypes.fold<int>(
            0,
            (sum, s) => sum + s.itemIds.length,
          );
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: RigColors.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: RigColors.border),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() {
                  _selectedType = type;
                  _selectedSubtype = null;
                }),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      GearSilhouetteIcon(
                        id: type.id,
                        category: _category,
                        size: 50,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              type.localizedTitle(i18n.language),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: RigColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              type.localizedSubtitle(i18n.language),
                              style: const TextStyle(
                                fontSize: 12,
                                color: RigColors.textSecondary,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              i18n.subtypesAndModelsCount(type.subtypes.length, totalModels),
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: RigColors.amberLight,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: RigColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // KORAK 2: Izbor oblika / podtipa / brenda (npr. Strat, Tele, LP, SG... ili Marshall, Fender, Vox...)
    if (_selectedSubtype == null) {
      final subtypes = _selectedType!.subtypes;
      return ListView.builder(
        controller: scrollController,
        itemCount: subtypes.length,
        itemBuilder: (context, index) {
          final sub = subtypes[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: RigColors.bgCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: RigColors.border),
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => setState(() => _selectedSubtype = sub),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      GearSilhouetteIcon(
                        id: sub.id,
                        category: _category,
                        size: 50,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              sub.localizedTitle(i18n.language),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: RigColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              sub.localizedSubtitle(i18n.language),
                              style: const TextStyle(
                                fontSize: 12,
                                color: RigColors.textSecondary,
                                height: 1.3,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Container(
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
                                i18n.modelsInCatalogCount(sub.itemIds.length),
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: RigColors.amberLight,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        LucideIcons.chevronRight,
                        size: 18,
                        color: RigColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // KORAK 3: Konkretni modeli iz kataloga + No-Name / Custom opcija
    final sub = _selectedSubtype!;
    final models = kBuiltInGearCatalog
        .where((item) => sub.itemIds.contains(item.id))
        .toList();

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        // NO-NAME / KOPIJA / CUSTOM KARTICA NA VRHU KORAKA 3
        Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: RigColors.amberGlow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: RigColors.amber.withValues(alpha: 0.55),
              width: 1.2,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    LucideIcons.wrench,
                    size: 17,
                    color: RigColors.amberLight,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      i18n.noNameCardTitle(sub.localizedCustomName(i18n.language)),
                      style: const TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                i18n.noNameCardSubtitle(
                  sub.localizedCustomName(i18n.language),
                  sub.defaultKnobsCsv,
                ),
                style: const TextStyle(
                  fontSize: 12,
                  color: RigColors.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _quickAddNoNameFromSubtype(sub),
                      icon: const Icon(LucideIcons.plus, size: 15),
                      label: Text(
                        i18n.addNoNameBtn,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _applySubtypeToCustomForm(sub),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: RigColors.amberLight,
                        side: BorderSide(
                          color: RigColors.amber.withValues(alpha: 0.6),
                        ),
                      ),
                      icon: const Icon(LucideIcons.pencil, size: 14),
                      label: Text(
                        i18n.enterNameAiBtn,
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        Padding(
          padding: const EdgeInsets.only(bottom: 8, left: 2),
          child: Text(
            i18n.language == AppLanguage.sr
                ? 'POZNATI MODELI (${models.length})'
                : 'KNOWN MODELS (${models.length})',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: RigColors.textMuted,
              letterSpacing: 0.6,
            ),
          ),
        ),

        ...models.map((item) => _buildCatalogItemTile(item, i18n)),
      ],
    );
  }

  Widget _buildCatalogItemTile(GearItem item, I18nService i18n) {
    final alreadyOwned = _ownedIds.contains(item.id);
    final offer = StorePartnerService.instance.resolveOfferForGear(
      item,
      placement: 'catalog_browse',
    );
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: alreadyOwned
              ? RigColors.ledGreen.withValues(alpha: 0.5)
              : RigColors.border,
        ),
      ),
      child: Material(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 6,
          ),
          title: Text(
            item.localizedFullName(i18n.language),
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
                '${item.localizedSubType(i18n.language)} • ${item.localizedDescription(i18n.language)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: RigColors.textSecondary,
                ),
              ),
              if (offer != null) ...[
                const SizedBox(height: 6),
                InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () {
                    final uri = Uri.tryParse(offer.url);
                    if (uri != null) {
                      launchUrl(uri, mode: LaunchMode.externalApplication);
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        LucideIcons.externalLink,
                        size: 11.5,
                        color: RigColors.amberLight,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          offer.priceText != null && offer.priceText!.isNotEmpty
                              ? '${offer.partner.storeName} • ${offer.priceText}'
                              : '${i18n.checkPriceShortLabel} (${offer.partner.storeName})',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: RigColors.amberLight,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          trailing: FilledButton.tonal(
            onPressed: alreadyOwned
                ? null
                : () {
                    widget.onAdd(item);
                    setState(() => _ownedIds.add(item.id));
                  },
            child: Text(alreadyOwned ? i18n.addedBtn : i18n.addBtn),
          ),
        ),
      ),
    );
  }

  void _saveCustomGear({bool closeSheet = true}) {
    final i18n = I18nService.instance;
    final enteredName = _nameCtrl.text.trim();
    final enteredBrand = _brandCtrl.text.trim();

    // Pametno popunjavanje naziva ako je ostao prazan (npr. nakon izbora šablona)
    final fallbackName = _subTypeCtrl.text.trim().isNotEmpty
        ? _subTypeCtrl.text.trim()
        : '${i18n.customLabel} ${_category.label(i18n.language)}';
    final name = enteredName.isNotEmpty ? enteredName : fallbackName;
    final brand = enteredBrand.isNotEmpty ? enteredBrand : 'Custom';

    final subType = _subTypeCtrl.text.trim().isEmpty
        ? _category.label(i18n.language)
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
      final lowerSub = subType.toLowerCase();
      final isUnpluggedAcousticOrClassicalOrUke =
          (lowerSub.contains('akustičn') ||
              lowerSub.contains('acoustic') ||
              lowerSub.contains('klasičn') ||
              lowerSub.contains('classical') ||
              lowerSub.contains('najlon') ||
              lowerSub.contains('nylon') ||
              lowerSub.contains('ukulele') ||
              lowerSub.contains('uke')) &&
          !lowerSub.contains('ozvučen') &&
          !lowerSub.contains('electro') &&
          !lowerSub.contains('eq') &&
          !lowerSub.contains('piezo');
      final isElectroAcousticOrUke =
          lowerSub.contains('ozvučen') ||
          lowerSub.contains('electro') ||
          lowerSub.contains('piezo') ||
          ((lowerSub.contains('ukulele') || lowerSub.contains('uke')) && lowerSub.contains('eq'));
      final isBassGuitar = lowerSub.contains('bas') || lowerSub.contains('bass');

      final knobLabels = _customKnobsCtrl.text
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

      controls = <GearControlSpec>[];
      if (_category == GearCategory.guitar) {
        if (isUnpluggedAcousticOrClassicalOrUke) {
          controls.addAll(defaultControlsForCustom(_category, subType));
        } else if (isElectroAcousticOrUke || isBassGuitar) {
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
        } else {
          // Električna gitara
          final is3Way = lowerSub.contains('hh') ||
              lowerSub.contains('les paul') ||
              lowerSub.contains('sg') ||
              lowerSub.contains('tele') ||
              lowerSub.contains('hollow') ||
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
                      'Neck',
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
      } else if (_category == GearCategory.amp) {
        final isAcousticOrBassAmp =
            lowerSub.contains('akustičn') ||
            lowerSub.contains('acoustic') ||
            lowerSub.contains('bas');
        if (!isAcousticOrBassAmp) {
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
      } else {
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
    setState(() => _ownedIds.add(customItem.id));
    if (closeSheet) {
      Navigator.of(context).pop();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${customItem.fullName} je uspešno dodat u opremu!'),
        backgroundColor: RigColors.bgCard,
      ),
    );
  }
}
