import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../services/i18n_service.dart';
import '../theme.dart';
import 'rotary_knob.dart';

class RigCardShareSheet extends StatefulWidget {
  const RigCardShareSheet({
    super.key,
    required this.preset,
    required this.sectionIndex,
  });

  final SongRigPreset preset;
  final int sectionIndex;

  static Future<void> show(
    BuildContext context, {
    required SongRigPreset preset,
    required int sectionIndex,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RigColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => RigCardShareSheet(
        preset: preset,
        sectionIndex: sectionIndex,
      ),
    );
  }

  @override
  State<RigCardShareSheet> createState() => _RigCardShareSheetState();
}

class _RigCardShareSheetState extends State<RigCardShareSheet> {
  final GlobalKey _cardKey = GlobalKey();
  late int _sectionIndex;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _sectionIndex = widget.preset.sections.isEmpty
        ? 0
        : widget.sectionIndex.clamp(0, widget.preset.sections.length - 1);
  }

  Future<void> _captureAndShare(BuildContext btnCtx) async {
    if (_exporting) return;
    final box = btnCtx.findRenderObject() as RenderBox?;
    final origin = box == null
        ? null
        : box.localToGlobal(Offset.zero) & box.size;
    setState(() => _exporting = true);
    try {
      final boundary =
          _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) return;

      final image = await boundary.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;

      final bytes = byteData.buffer.asUint8List();
      final tempDir = await getTemporaryDirectory();
      final safeName = widget.preset.songTitle
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
          .replaceAll(RegExp(r'^_+|_+$'), '');
      final fileName =
          'rigmaster_${safeName.isEmpty ? "preset" : safeName}.png';
      final file = File('${tempDir.path}/$fileName');
      await file.writeAsBytes(bytes, flush: true);

      final subject = widget.preset.artist.trim().isNotEmpty
          ? '${widget.preset.artist} — ${widget.preset.songTitle} (RigMaster)'
          : '${widget.preset.songTitle} (RigMaster)';

      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path, mimeType: 'image/png')],
          subject: subject,
          sharePositionOrigin: origin,
        ),
      );
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final sections = widget.preset.sections;
    final section = sections.isNotEmpty
        ? sections[_sectionIndex.clamp(0, sections.length - 1)]
        : null;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.84,
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(
                    LucideIcons.image,
                    size: 18,
                    color: RigColors.amberLight,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      i18n.rigCardPreviewTitle,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(LucideIcons.x, size: 18),
                  ),
                ],
              ),
              if (sections.length > 1) ...[
                const SizedBox(height: 6),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < sections.length; i++) ...[
                        ChoiceChip(
                          selected: i == _sectionIndex,
                          onSelected: (_) => setState(() => _sectionIndex = i),
                          selectedColor: RigColors.amber.withValues(alpha: 0.25),
                          backgroundColor: RigColors.bgCard,
                          side: BorderSide(
                            color: i == _sectionIndex
                                ? RigColors.amber
                                : RigColors.border,
                          ),
                          label: Text(
                            sections[i].sectionName,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: i == _sectionIndex
                                  ? RigColors.amberLight
                                  : RigColors.textSecondary,
                            ),
                          ),
                        ),
                        if (i < sections.length - 1) const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: RepaintBoundary(
                    key: _cardKey,
                    child: _RigCardVisual(
                      preset: widget.preset,
                      section: section,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Builder(
                builder: (btnCtx) => SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _exporting ? null : () => _captureAndShare(btnCtx),
                    style: FilledButton.styleFrom(
                      backgroundColor: RigColors.amber,
                      foregroundColor: RigColors.bgPrimary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: _exporting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: RigColors.bgPrimary,
                            ),
                          )
                        : const Icon(LucideIcons.share2, size: 17),
                    label: Text(
                      i18n.shareImageNowBtn,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RigCardVisual extends StatelessWidget {
  const _RigCardVisual({
    required this.preset,
    required this.section,
  });

  final SongRigPreset preset;
  final SongSectionPreset? section;

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final lang = i18n.language;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF171A21),
            Color(0xFF0E1015),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: RigColors.amber.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Condensed Header
          Text(
            preset.songTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 17.5,
              fontWeight: FontWeight.w900,
              color: RigColors.textPrimary,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 5),
          // Artist + Section + Meta badges on one compact Wrap
          Wrap(
            spacing: 5,
            runSpacing: 5,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (preset.artist.trim().isNotEmpty)
                Text(
                  '${preset.artist} •',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: RigColors.amberLight,
                  ),
                ),
              if (section != null)
                _metaPill(section!.sectionName, RigColors.amberLight),
              _metaPill(preset.tuning, RigColors.guitarCyan),
              _metaPill(
                '${preset.tempoBpm} BPM (${preset.timeSignature})',
                RigColors.amber,
              ),
              _metaPill(
                preset.playingEnvironment.shortLabel(lang),
                RigColors.textSecondary,
              ),
            ],
          ),
          if (preset.signalChain.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: RigColors.bgCard,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: RigColors.border),
              ),
              child: Text(
                preset.signalChain.join(' → '),
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w700,
                  color: RigColors.textSecondary,
                ),
              ),
            ),
          ],
          if (section != null) ...[
            const SizedBox(height: 8),
            _gearBlock(
              setup: section!.guitarSetup,
              accent: RigColors.guitarCyan,
              lang: lang,
            ),
            const SizedBox(height: 7),
            _gearBlock(
              setup: section!.ampSetup,
              accent: RigColors.amber,
              lang: lang,
            ),
            for (final pedal
                in section!.pedalSetups.where((p) => p.isActive)) ...[
              const SizedBox(height: 7),
              _gearBlock(
                setup: pedal,
                accent: RigColors.pedalCrimson,
                lang: lang,
                tag: pedal.placement.label(lang),
              ),
            ],
          ],
          const SizedBox(height: 10),
          // Branded footer
          Container(
            padding: const EdgeInsets.only(top: 8),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: RigColors.border)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: RigColors.amber,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'RIGMASTER',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: RigColors.bgPrimary,
                      letterSpacing: 0.9,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    i18n.rigCardFooterCaption,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: RigColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w800,
          color: color,
        ),
      ),
    );
  }

  Widget _gearBlock({
    required GearSetup setup,
    required Color accent,
    required AppLanguage lang,
    String? tag,
  }) {
    final selectors = setup.settings
        .where((s) => s.type != ControlType.knob)
        .toList();
    final knobs = setup.settings
        .where((s) => s.type == ControlType.knob)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: accent.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: accent,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  setup.gearName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: RigColors.textPrimary,
                  ),
                ),
              ),
              if (tag != null && tag.isNotEmpty)
                Text(
                  tag,
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
            ],
          ),
          if (selectors.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 5,
              runSpacing: 5,
              children: selectors
                  .map(
                    (s) => ControlSelectorBadge(
                      label: s.localizedLabel(lang),
                      selectedValue: s.selectedOption,
                      accentColor: accent,
                      compact: true,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (knobs.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 5,
              runSpacing: 8,
              children: knobs
                  .map(
                    (k) => RotaryKnob(
                      label: k.localizedLabel(lang),
                      value: k.numericValue,
                      accentColor: accent,
                      size: 46,
                    ),
                  )
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
