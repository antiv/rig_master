import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../services/i18n_service.dart';
import '../theme.dart';
import 'rotary_knob.dart';

/// Vizuelni panel jednog uređaja (Gitara, Pojačalo ili Pedala) sa svim njegovim
/// potenciometrima, prekidačima i LED statusom za aktivnu sekciju pesme.
class GearSetupCard extends StatelessWidget {
  const GearSetupCard({
    super.key,
    required this.setup,
    this.onChanged,
  });

  final GearSetup setup;
  final ValueChanged<GearSetup>? onChanged;

  Color get _accentColor {
    switch (setup.category) {
      case GearCategory.guitar:
        return RigColors.guitarCyan;
      case GearCategory.amp:
        return RigColors.ampGold;
      case GearCategory.pedal:
        return setup.placement == SignalPlacement.fxLoop
            ? RigColors.fxBlue
            : RigColors.pedalCrimson;
    }
  }

  IconData get _icon {
    switch (setup.category) {
      case GearCategory.guitar:
        return LucideIcons.guitar;
      case GearCategory.amp:
        return LucideIcons.speaker;
      case GearCategory.pedal:
        return LucideIcons.slidersHorizontal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPedal = setup.category == GearCategory.pedal;
    final isBypassed = isPedal && !setup.isActive;
    final selectors =
        setup.settings.where((s) => s.type != ControlType.knob).toList();
    final knobs =
        setup.settings.where((s) => s.type == ControlType.knob).toList();

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isBypassed
              ? RigColors.borderSubtle
              : _accentColor.withValues(alpha: 0.4),
          width: isBypassed ? 1.0 : 1.3,
        ),
        boxShadow: isBypassed
            ? null
            : [
                BoxShadow(
                  color: _accentColor.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Zaglavlje uređaja (Faceplate Header)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: RigColors.bgSurface,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(17)),
              border: const Border(
                bottom: BorderSide(color: RigColors.borderSubtle),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(_icon, size: 19, color: _accentColor),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        setup.localizedGearName(I18nService.instance.language),
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: isBypassed
                              ? RigColors.textSecondary
                              : RigColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isPedal
                            ? '${setup.localizedSubType(I18nService.instance.language)} • ${setup.placement.label(I18nService.instance.language)}'
                            : '${setup.category.label(I18nService.instance.language)} • ${setup.localizedSubType(I18nService.instance.language)}',
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: RigColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isPedal)
                  GestureDetector(
                    onTap: onChanged == null
                        ? null
                        : () => onChanged!(
                              setup.copyWith(isActive: !setup.isActive),
                            ),
                    child: _buildStompLed(setup.isActive),
                  ),
              ],
            ),
          ),

          // Prekidači i potenciometri
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (selectors.isNotEmpty) ...[
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: selectors
                        .map(
                          (s) => ControlSelectorBadge(
                            label: s.localizedLabel(I18nService.instance.language),
                            selectedValue: s.selectedOption.isNotEmpty
                                ? s.localizedSelectedOption(I18nService.instance.language)
                                : s.numericValue.toStringAsFixed(0),
                            accentColor: _accentColor,
                          ),
                        )
                        .toList(),
                  ),
                  if (knobs.isNotEmpty) const SizedBox(height: 18),
                ],
                if (knobs.isNotEmpty)
                  Center(
                    child: Wrap(
                      spacing: 12,
                      runSpacing: 16,
                      alignment: WrapAlignment.center,
                      children: knobs.map((k) {
                        final knobWidget = RotaryKnob(
                          label: k.localizedLabel(I18nService.instance.language),
                          value: k.numericValue,
                          accentColor: _accentColor,
                          dimmed: isBypassed,
                        );
                        if (onChanged == null) return knobWidget;
                        return InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => _showKnobTweakSheet(context, k),
                          child: Padding(
                            padding: const EdgeInsets.all(2),
                            child: knobWidget,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                if (setup.tip.trim().isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: RigColors.bgPrimary.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: RigColors.borderSubtle),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          LucideIcons.info,
                          size: 14,
                          color: _accentColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            setup.tip,
                            style: const TextStyle(
                              fontSize: 12,
                              color: RigColors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showKnobTweakSheet(
    BuildContext context,
    ControlSetting control,
  ) async {
    final i18n = I18nService.instance;
    double value = control.numericValue;

    final result = await showModalBottomSheet<double>(
      context: context,
      backgroundColor: RigColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            void step(double delta) {
              setSheetState(() {
                value = ((value + delta) * 2).round() / 2.0;
                value = value.clamp(0.0, 10.0);
              });
            }

            final formatted = value == value.roundToDouble()
                ? value.toStringAsFixed(0)
                : value.toStringAsFixed(1);

            return SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: RigColors.border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      setup.localizedGearName(i18n.language),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: RigColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${control.localizedLabel(i18n.language)}: $formatted',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: _accentColor,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: value > 0 ? () => step(-0.5) : null,
                          icon: const Icon(LucideIcons.minus, size: 18),
                        ),
                        Expanded(
                          child: Slider(
                            value: value,
                            min: 0.0,
                            max: 10.0,
                            divisions: 20,
                            activeColor: _accentColor,
                            onChanged: (v) => setSheetState(() => value = v),
                          ),
                        ),
                        IconButton.filledTonal(
                          onPressed: value < 10 ? () => step(0.5) : null,
                          icon: const Icon(LucideIcons.plus, size: 18),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 46,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _accentColor,
                          foregroundColor: const Color(0xFF111318),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: () => Navigator.of(ctx).pop(value),
                        child: Text(
                          i18n.applyBtn,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result == null || onChanged == null) return;
    final updatedSettings = setup.settings
        .map((s) => s.controlId == control.controlId
            ? s.copyWith(numericValue: result)
            : s)
        .toList();
    onChanged!(setup.copyWith(settings: updatedSettings));
  }

  Widget _buildStompLed(bool isActive) {
    final color = isActive ? RigColors.ledGreen : RigColors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: color.withValues(alpha: 0.8),
                        blurRadius: 6,
                        spreadRadius: 1,
                      ),
                    ]
                  : null,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            isActive ? 'ON' : 'BYPASS',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: color,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

/// Vizuelni prikaz lanca povezivanja (Signal Chain) od gitare do pojačala i FX Loop-a.
class SignalChainBanner extends StatelessWidget {
  const SignalChainBanner({
    super.key,
    required this.chain,
  });

  final List<String> chain;

  @override
  Widget build(BuildContext context) {
    if (chain.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RigColors.bgSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: RigColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(LucideIcons.cable, size: 15, color: RigColors.amber),
              const SizedBox(width: 7),
              Text(
                I18nService.instance.signalChainTitle,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: RigColors.amber,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < chain.length; i++) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: RigColors.bgCard,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: RigColors.border),
                  ),
                  child: Text(
                    chain[i],
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: RigColors.textPrimary,
                    ),
                  ),
                ),
                if (i < chain.length - 1)
                  const Icon(
                    LucideIcons.arrowRight,
                    size: 14,
                    color: RigColors.textMuted,
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
