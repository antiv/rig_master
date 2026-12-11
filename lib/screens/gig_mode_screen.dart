import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../models/setlist.dart';
import '../services/i18n_service.dart';
import '../theme.dart';
import '../widgets/rotary_knob.dart';
import 'preset_detail_screen.dart';
import 'tuner_metronome_screen.dart';

class GigModeScreen extends StatefulWidget {
  const GigModeScreen({
    super.key,
    required this.setlist,
    required this.presets,
    required this.userGear,
    required this.allSavedPresets,
    required this.onToggleSavePreset,
    required this.onUpdatePreset,
    this.initialIndex = 0,
  });

  final RigSetlist setlist;
  final List<SongRigPreset> presets;
  final List<GearItem> userGear;
  final List<SongRigPreset> allSavedPresets;
  final ValueChanged<SongRigPreset> onToggleSavePreset;
  final ValueChanged<SongRigPreset> onUpdatePreset;
  final int initialIndex;

  @override
  State<GigModeScreen> createState() => _GigModeScreenState();
}

class _GigModeScreenState extends State<GigModeScreen> {
  late PageController _pageController;
  late int _currentIndex;
  late List<SongRigPreset> _presets;
  final Map<int, int> _sectionByPage = {};

  @override
  void initState() {
    super.initState();
    _presets = List<SongRigPreset>.from(widget.presets);
    _currentIndex = _presets.isEmpty
        ? 0
        : widget.initialIndex.clamp(0, _presets.length - 1);
    _pageController = PageController(initialPage: _currentIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goToPage(int index) {
    if (index < 0 || index >= _presets.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _openFullPreset(int pageIdx) async {
    final preset = _presets[pageIdx];
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PresetDetailScreen(
          preset: preset,
          isSaved: true,
          onToggleSave: widget.onToggleSavePreset,
          onUpdatePreset: (updated) {
            widget.onUpdatePreset(updated);
            if (mounted) {
              setState(() {
                _presets[pageIdx] = updated;
              });
            }
          },
          userGear: widget.userGear,
          savedPresets: widget.allSavedPresets,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    if (_presets.isEmpty) {
      return Scaffold(
        backgroundColor: RigColors.bgPrimary,
        appBar: AppBar(title: Text(widget.setlist.name)),
        body: Center(
          child: Text(
            i18n.noSavedPresets,
            style: const TextStyle(color: RigColors.textSecondary),
          ),
        ),
      );
    }

    final currentPreset = _presets[_currentIndex];
    final nextPreset =
        _currentIndex + 1 < _presets.length ? _presets[_currentIndex + 1] : null;

    return Scaffold(
      backgroundColor: RigColors.bgPrimary,
      appBar: AppBar(
        backgroundColor: RigColors.bgPrimary,
        titleSpacing: 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.setlist.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: RigColors.textPrimary,
              ),
            ),
            Text(
              '${i18n.gigModeTitle} • ${_currentIndex + 1} / ${_presets.length}',
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: RigColors.amberLight,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: () => _openFullPreset(_currentIndex),
              icon: const Icon(
                LucideIcons.slidersHorizontal,
                size: 15,
                color: RigColors.amberLight,
              ),
              label: Text(
                i18n.gigModeOpenFullRig,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: RigColors.amberLight,
                ),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar across setlist
          LinearProgressIndicator(
            value: (_currentIndex + 1) / _presets.length,
            minHeight: 3,
            backgroundColor: RigColors.bgSurface,
            valueColor: const AlwaysStoppedAnimation<Color>(RigColors.amber),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _presets.length,
              onPageChanged: (idx) => setState(() => _currentIndex = idx),
              itemBuilder: (context, index) => _buildSongStagePage(index),
            ),
          ),
          _buildBottomStageBar(
            currentPreset: currentPreset,
            nextPreset: nextPreset,
          ),
        ],
      ),
    );
  }

  Widget _buildSongStagePage(int pageIdx) {
    final i18n = I18nService.instance;
    final preset = _presets[pageIdx];
    final sections = preset.sections;
    final selectedSectionIdx =
        (_sectionByPage[pageIdx] ?? 0).clamp(0, sections.isEmpty ? 0 : sections.length - 1);
    final section = sections.isNotEmpty ? sections[selectedSectionIdx] : null;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
      children: [
        // Condensed Song Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: RigColors.amber.withValues(alpha: 0.35)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      preset.songTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: RigColors.textPrimary,
                        height: 1.15,
                      ),
                    ),
                  ),
                  if (preset.artist.trim().isNotEmpty) ...[
                    const SizedBox(width: 8),
                    Flexible(
                      flex: 0,
                      child: Text(
                        preset.artist,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: RigColors.amberLight,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _stageActionPill(
                    icon: LucideIcons.gauge,
                    label: preset.tuning,
                    color: RigColors.guitarCyan,
                    onTap: () => TunerMetronomeScreen.open(
                      context,
                      initialTab: StudioToolTab.tuner,
                      songPreset: preset,
                      userGear: widget.userGear,
                      savedPresets: widget.allSavedPresets,
                    ),
                  ),
                  _stageActionPill(
                    icon: LucideIcons.timer,
                    label: '${preset.tempoBpm} BPM (${preset.timeSignature})',
                    color: RigColors.amberLight,
                    onTap: () => TunerMetronomeScreen.open(
                      context,
                      initialTab: StudioToolTab.metronome,
                      songPreset: preset,
                      userGear: widget.userGear,
                      savedPresets: widget.allSavedPresets,
                    ),
                  ),
                  _stageStaticPill(
                    icon: LucideIcons.volume2,
                    label: preset.playingEnvironment.shortLabel(i18n.language),
                  ),
                ],
              ),
              if (preset.userNotes.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: RigColors.amber.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: RigColors.amber.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.stickyNote,
                        size: 13,
                        color: RigColors.amberLight,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          preset.userNotes.trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: RigColors.textPrimary,
                            height: 1.25,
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
        const SizedBox(height: 10),

        // Section selector
        if (sections.length > 1) ...[
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (var i = 0; i < sections.length; i++) ...[
                  ChoiceChip(
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    selected: i == selectedSectionIdx,
                    onSelected: (_) => setState(() => _sectionByPage[pageIdx] = i),
                    selectedColor: RigColors.amber.withValues(alpha: 0.25),
                    backgroundColor: RigColors.bgSurface,
                    side: BorderSide(
                      color: i == selectedSectionIdx
                          ? RigColors.amber
                          : RigColors.border,
                    ),
                    label: Text(
                      sections[i].sectionName,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: i == selectedSectionIdx
                            ? RigColors.amberLight
                            : RigColors.textSecondary,
                      ),
                    ),
                  ),
                  if (i < sections.length - 1) const SizedBox(width: 6),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],

        if (section != null) ...[
          _buildCompactGearCard(
            setup: section.guitarSetup,
            accentColor: RigColors.guitarCyan,
            icon: LucideIcons.music2,
          ),
          const SizedBox(height: 8),
          _buildCompactGearCard(
            setup: section.ampSetup,
            accentColor: RigColors.amber,
            icon: LucideIcons.speaker,
          ),
          for (final pedal in section.pedalSetups.where((p) => p.isActive)) ...[
            const SizedBox(height: 8),
            _buildCompactGearCard(
              setup: pedal,
              accentColor: RigColors.pedalCrimson,
              icon: LucideIcons.slidersVertical,
              badge: pedal.placement.label(i18n.language),
            ),
          ],
        ],
      ],
    );
  }

  Widget _buildCompactGearCard({
    required GearSetup setup,
    required Color accentColor,
    required IconData icon,
    String? badge,
  }) {
    final lang = I18nService.instance.language;
    final selectors = setup.settings
        .where((s) => s.type != ControlType.knob)
        .toList();
    final knobs = setup.settings
        .where((s) => s.type == ControlType.knob)
        .toList();

    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: accentColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accentColor),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  setup.gearName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: RigColors.textPrimary,
                  ),
                ),
              ),
              if (badge != null && badge.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    badge,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: accentColor,
                    ),
                  ),
                ),
            ],
          ),
          if (selectors.isNotEmpty) ...[
            const SizedBox(height: 7),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: selectors
                  .map(
                    (s) => ControlSelectorBadge(
                      label: s.localizedLabel(lang),
                      selectedValue: s.selectedOption,
                      accentColor: accentColor,
                      compact: true,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (knobs.isNotEmpty) ...[
            const SizedBox(height: 9),
            Wrap(
              spacing: 6,
              runSpacing: 8,
              children: knobs
                  .map(
                    (k) => RotaryKnob(
                      label: k.localizedLabel(lang),
                      value: k.numericValue,
                      accentColor: accentColor,
                      size: 50,
                    ),
                  )
                  .toList(),
            ),
          ],
          if (setup.tip.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              setup.tip.trim(),
              style: const TextStyle(
                fontSize: 11.5,
                color: RigColors.textSecondary,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _stageActionPill({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stageStaticPill({
    required IconData icon,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: RigColors.bgSurface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RigColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11.5, color: RigColors.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: RigColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomStageBar({
    required SongRigPreset currentPreset,
    required SongRigPreset? nextPreset,
  }) {
    final i18n = I18nService.instance;
    final hasPrev = _currentIndex > 0;
    final hasNext = nextPreset != null;

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
        decoration: const BoxDecoration(
          color: RigColors.bgSurface,
          border: Border(top: BorderSide(color: RigColors.border)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Next Up preview bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: RigColors.bgCard,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: RigColors.border),
              ),
              child: Row(
                children: [
                  Text(
                    i18n.gigModeNextUpLabel,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w900,
                      color: RigColors.amberLight,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      nextPreset != null
                          ? '${nextPreset.songTitle} • ${nextPreset.tuning}'
                          : i18n.gigModeEndOfSet,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: nextPreset != null
                            ? RigColors.textPrimary
                            : RigColors.textMuted,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: hasPrev ? () => _goToPage(_currentIndex - 1) : null,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                        color: hasPrev ? RigColors.border : RigColors.bgElevated,
                      ),
                    ),
                    icon: const Icon(LucideIcons.chevronLeft, size: 18),
                    label: Text(
                      i18n.gigModePrevSong,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: hasNext ? () => _goToPage(_currentIndex + 1) : null,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: RigColors.amber,
                      foregroundColor: RigColors.bgPrimary,
                    ),
                    icon: const Icon(LucideIcons.chevronRight, size: 18),
                    label: Text(
                      i18n.gigModeNextSong,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
