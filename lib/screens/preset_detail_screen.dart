import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../services/i18n_service.dart';
import '../services/store_partner_service.dart';
import '../theme.dart';
import '../widgets/gear_setup_card.dart';
import '../widgets/rig_card_share_sheet.dart';
import 'tuner_metronome_screen.dart';

class PresetDetailScreen extends StatefulWidget {
  const PresetDetailScreen({
    super.key,
    required this.preset,
    required this.isSaved,
    required this.onToggleSave,
    this.onUpdatePreset,
    this.userGear = const [],
    this.savedPresets = const [],
  });

  final SongRigPreset preset;
  final bool isSaved;
  final ValueChanged<SongRigPreset> onToggleSave;
  final ValueChanged<SongRigPreset>? onUpdatePreset;
  final List<GearItem> userGear;
  final List<SongRigPreset> savedPresets;

  @override
  State<PresetDetailScreen> createState() => _PresetDetailScreenState();
}

class _PresetDetailScreenState extends State<PresetDetailScreen> {
  int _selectedSectionIndex = 0;
  late bool _saved;
  late SongRigPreset _preset;

  @override
  void initState() {
    super.initState();
    _saved = widget.isSaved;
    _preset = widget.preset;
  }

  void _applyPresetUpdate(SongRigPreset updated, {bool showSavedToast = false}) {
    setState(() => _preset = updated);
    if (_saved) {
      widget.onUpdatePreset?.call(updated);
      if (showSavedToast && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(I18nService.instance.presetChangesSavedFeedback),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  void _updateCurrentSection(
    SongSectionPreset Function(SongSectionPreset section) transform,
  ) {
    final sections = List<SongSectionPreset>.from(_preset.sections);
    if (sections.isEmpty) return;
    final idx = _selectedSectionIndex.clamp(0, sections.length - 1);
    sections[idx] = transform(sections[idx]);
    _applyPresetUpdate(_preset.copyWith(sections: sections), showSavedToast: true);
  }

  Future<void> _showEditNoteSheet() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RigColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _EditPersonalNoteSheet(initialText: _preset.userNotes),
    );

    if (result == null) return;
    _applyPresetUpdate(_preset.copyWith(userNotes: result), showSavedToast: true);
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final preset = _preset;
    final sections = preset.sections;
    final currentSection = sections.isNotEmpty
        ? sections[_selectedSectionIndex.clamp(0, sections.length - 1)]
        : null;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 4,
        title: Text(
          i18n.gearSetupTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        actions: [
          Builder(
            builder: (btnCtx) => PopupMenuButton<String>(
              tooltip: i18n.sharePresetTooltip,
              color: RigColors.bgCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: RigColors.border),
              ),
              onSelected: (choice) async {
                if (choice == 'card') {
                  await RigCardShareSheet.show(
                    context,
                    preset: preset,
                    sectionIndex: _selectedSectionIndex,
                  );
                  return;
                }
                final box = btnCtx.findRenderObject() as RenderBox?;
                final origin = box == null
                    ? null
                    : box.localToGlobal(Offset.zero) & box.size;
                final text = preset.formatShareableText(i18n.language);
                final subject = preset.artist.trim().isNotEmpty
                    ? '${preset.artist} — ${preset.songTitle} (RigMaster)'
                    : '${preset.songTitle} (RigMaster)';
                await SharePlus.instance.share(
                  ShareParams(
                    text: text,
                    subject: subject,
                    sharePositionOrigin: origin,
                  ),
                );
              },
              itemBuilder: (_) => [
                PopupMenuItem<String>(
                  value: 'card',
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.image,
                        size: 16,
                        color: RigColors.amberLight,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        i18n.shareAsRigCardOption,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: RigColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'text',
                  child: Row(
                    children: [
                      const Icon(
                        LucideIcons.fileText,
                        size: 16,
                        color: RigColors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        i18n.shareAsTextOption,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: RigColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              icon: const Icon(
                LucideIcons.share2,
                size: 18,
                color: RigColors.textPrimary,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () {
                widget.onToggleSave(_preset);
                setState(() => _saved = !_saved);
              },
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 11),
                backgroundColor: _saved
                    ? RigColors.amber.withValues(alpha: 0.2)
                    : RigColors.bgElevated,
                foregroundColor:
                    _saved ? RigColors.amberLight : RigColors.textPrimary,
              ),
              icon: Icon(
                _saved ? LucideIcons.bookmarkCheck : LucideIcons.bookmarkPlus,
                size: 16,
              ),
              label: Text(
                _saved ? i18n.savedBadge : i18n.saveBtn,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        children: [
          // 1. Kartica pesme i obrazloženje izbora opreme
          _buildSongOverviewCard(context, preset),
          const SizedBox(height: 12),

          // 1b. Lična beleška korisnika
          _buildPersonalNoteCard(context, preset),
          const SizedBox(height: 14),

          // 2. Redosled povezivanja (Signal Chain)
          SignalChainBanner(chain: preset.signalChain),
          const SizedBox(height: 18),

          // 3. Tabovi za delove pesme (Clean/Uvod, Ritam, Solo...)
          if (sections.isNotEmpty) ...[
            Text(
              I18nService.instance.songSectionsTitle,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: RigColors.textMuted,
                letterSpacing: 0.7,
              ),
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(sections.length, (i) {
                  final isSelected = i == _selectedSectionIndex;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      selected: isSelected,
                      onSelected: (_) =>
                          setState(() => _selectedSectionIndex = i),
                      label: Text(sections[i].sectionName),
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? const Color(0xFF111318)
                            : RigColors.textPrimary,
                      ),
                      selectedColor: RigColors.amber,
                      backgroundColor: RigColors.bgSurface,
                      side: BorderSide(
                        color:
                            isSelected ? RigColors.amber : RigColors.border,
                      ),
                      showCheckmark: false,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 4. Opis aktivne sekcije i vizuelni prikaz opreme
          if (currentSection != null) ...[
            if (currentSection.description.trim().isNotEmpty)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: RigColors.amberGlow,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: RigColors.amber.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      LucideIcons.sparkles,
                      size: 17,
                      color: RigColors.amberLight,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        currentSection.description,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: RigColors.textPrimary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // Kratki hint za fino podešavanje
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  const Icon(
                    LucideIcons.slidersHorizontal,
                    size: 13,
                    color: RigColors.textMuted,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      i18n.tweakHint,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: RigColors.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Gitara
            GearSetupCard(
              setup: currentSection.guitarSetup,
              onChanged: (updated) => _updateCurrentSection(
                (s) => s.copyWith(guitarSetup: updated),
              ),
            ),
            const SizedBox(height: 14),

            // Pojačalo
            GearSetupCard(
              setup: currentSection.ampSetup,
              onChanged: (updated) => _updateCurrentSection(
                (s) => s.copyWith(ampSetup: updated),
              ),
            ),
            const SizedBox(height: 14),

            // Pedale
            for (var pIdx = 0; pIdx < currentSection.pedalSetups.length; pIdx++) ...[
              GearSetupCard(
                setup: currentSection.pedalSetups[pIdx],
                onChanged: (updated) => _updateCurrentSection((s) {
                  final list = List<GearSetup>.from(s.pedalSetups);
                  list[pIdx] = updated;
                  return s.copyWith(pedalSetups: list);
                }),
              ),
              const SizedBox(height: 14),
            ],
          ],

          // 5. Preporučena oprema / Partner prodavnica (samo ako korisniku nedostaje ključna pedala)
          _buildRecommendedGearCard(context, preset),
        ],
      ),
    );
  }

  Widget _buildRecommendedGearCard(BuildContext context, SongRigPreset preset) {
    final partnerService = StorePartnerService.instance;
    final partner = partnerService.activePartner();
    if (partner == null) return const SizedBox.shrink();

    final recommended = partnerService.recommendMissingPedals(
      preset: preset,
      userGear: widget.userGear,
    );
    if (recommended.isEmpty) return const SizedBox.shrink();

    final i18n = I18nService.instance;
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RigColors.amber.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                LucideIcons.shoppingBag,
                size: 16,
                color: RigColors.amberLight,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  i18n.upgradeToneCardTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: RigColors.textPrimary,
                  ),
                ),
              ),
              if (partner.hasCoupon)
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: partner.couponCode));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          i18n.couponCopiedFeedback(partner.couponCode),
                        ),
                        behavior: SnackBarBehavior.floating,
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: RigColors.ledGreen.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: RigColors.ledGreen.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Text(
                      partner.couponLabel.isNotEmpty
                          ? '${partner.couponLabel}: ${partner.couponCode}'
                          : partner.couponCode,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: RigColors.ledGreen,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            i18n.upgradeToneCardSubtitle(partner.storeName),
            style: const TextStyle(
              fontSize: 12,
              color: RigColors.textSecondary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 10),
          for (final item in recommended) ...[
            Builder(
              builder: (ctx) {
                final offer = partnerService.resolveOfferForGear(
                  item,
                  placement: 'preset_upgrade',
                );
                if (offer == null) return const SizedBox.shrink();
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: RigColors.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: RigColors.border),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.localizedFullName(i18n.language),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: RigColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              offer.priceText != null &&
                                      offer.priceText!.isNotEmpty
                                  ? '${item.localizedSubType(i18n.language)} • ${offer.priceText}'
                                  : item.localizedSubType(i18n.language),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: RigColors.amberLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          final uri = Uri.tryParse(offer.url);
                          if (uri != null) {
                            launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            );
                          }
                        },
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          backgroundColor:
                              RigColors.amber.withValues(alpha: 0.18),
                          foregroundColor: RigColors.amberLight,
                        ),
                        icon: const Icon(LucideIcons.externalLink, size: 13),
                        label: Text(
                          offer.priceText != null && offer.priceText!.isNotEmpty
                              ? offer.priceText!
                              : i18n.checkPriceShortLabel,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPersonalNoteCard(BuildContext context, SongRigPreset preset) {
    final i18n = I18nService.instance;
    final hasNote = preset.userNotes.trim().isNotEmpty;

    return Material(
      color: RigColors.bgCard,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _showEditNoteSheet,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasNote
                  ? RigColors.amber.withValues(alpha: 0.45)
                  : RigColors.borderSubtle,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                LucideIcons.stickyNote,
                size: 17,
                color: hasNote ? RigColors.amberLight : RigColors.textMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      i18n.personalNoteTitle,
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                        color: hasNote ? RigColors.amberLight : RigColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hasNote
                          ? preset.userNotes.trim()
                          : i18n.addPersonalNotePlaceholder,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.35,
                        color: hasNote
                            ? RigColors.textPrimary
                            : RigColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                LucideIcons.pencil,
                size: 15,
                color: hasNote ? RigColors.amberLight : RigColors.textMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSongOverviewCard(BuildContext context, SongRigPreset preset) {
    final i18n = I18nService.instance;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: RigColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      preset.songTitle,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                    if (preset.artist.trim().isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        preset.artist,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: RigColors.amberLight,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: RigColors.bgElevated,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: RigColors.border),
                ),
                child: Text(
                  preset.aiProvider.isNotEmpty
                      ? preset.aiProvider
                      : (preset.isAiGenerated
                          ? 'AI + Rig Match'
                          : (i18n.language == AppLanguage.sr ? 'Lokalni Algoritam' : 'Tone Engine')),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: RigColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMetaPill(context, LucideIcons.music, preset.genreOrVibe),
              _buildMetaPill(
                context,
                LucideIcons.slidersVertical,
                '${i18n.tuningLabel}: ${preset.tuning}',
              ),
              _buildMetaPill(
                context,
                LucideIcons.timer,
                'Tempo: ${preset.tempoBpm} BPM (${preset.timeSignature})',
              ),
              _buildMetaPill(
                context,
                LucideIcons.volume2,
                '${i18n.modeLabel}: ${preset.playingEnvironment.shortLabel(i18n.language)}',
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Brzi pristup Štimeru za izabrani instrument i Metronomu podešenom za numeru
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => TunerMetronomeScreen.open(
                    context,
                    initialTab: StudioToolTab.tuner,
                    songPreset: preset,
                    userGear: widget.userGear,
                    savedPresets: widget.savedPresets,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: RigColors.guitarCyan,
                    backgroundColor: RigColors.guitarCyan.withValues(alpha: 0.1),
                    side: BorderSide(
                      color: RigColors.guitarCyan.withValues(alpha: 0.55),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(LucideIcons.gauge, size: 16),
                  label: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        i18n.tuneForSongBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        preset.tuning,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: RigColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => TunerMetronomeScreen.open(
                    context,
                    initialTab: StudioToolTab.metronome,
                    songPreset: preset,
                    userGear: widget.userGear,
                    savedPresets: widget.savedPresets,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: RigColors.amberLight,
                    backgroundColor: RigColors.amber.withValues(alpha: 0.1),
                    side: BorderSide(
                      color: RigColors.amber.withValues(alpha: 0.55),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(LucideIcons.timer, size: 16),
                  label: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        i18n.metronomeForSongBtn,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${preset.tempoBpm} BPM • ${preset.timeSignature}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: RigColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (preset.whyThisGear.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: RigColors.borderSubtle, height: 1),
            const SizedBox(height: 12),
            Text(
              i18n.whyThisGearTitle,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: RigColors.amber,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              preset.whyThisGear,
              style: const TextStyle(
                fontSize: 13,
                color: RigColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          if (preset.gainStagingStrategy.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              i18n.gainStagingTitle,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: RigColors.pedalCrimson,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              preset.gainStagingStrategy,
              style: const TextStyle(
                fontSize: 13,
                color: RigColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
          if (preset.playingTips.trim().isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              i18n.playingTipsTitle,
              style: const TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
                color: RigColors.guitarCyan,
                letterSpacing: 0.6,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              preset.playingTips,
              style: const TextStyle(
                fontSize: 13,
                color: RigColors.textSecondary,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetaPill(BuildContext context, IconData icon, String text) {
    final maxPillWidth = MediaQuery.sizeOf(context).width - 64;
    return Container(
      constraints: BoxConstraints(maxWidth: maxPillWidth > 120 ? maxPillWidth : 120),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: RigColors.bgCard,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RigColors.borderSubtle),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: RigColors.textSecondary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              softWrap: true,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: RigColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditPersonalNoteSheet extends StatefulWidget {
  const _EditPersonalNoteSheet({required this.initialText});

  final String initialText;

  @override
  State<_EditPersonalNoteSheet> createState() => _EditPersonalNoteSheetState();
}

class _EditPersonalNoteSheetState extends State<_EditPersonalNoteSheet> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialText);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 14, 20, bottomInset + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 38,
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
              const Icon(
                LucideIcons.stickyNote,
                size: 18,
                color: RigColors.amberLight,
              ),
              const SizedBox(width: 8),
              Text(
                i18n.editPersonalNoteTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _ctrl,
            autofocus: true,
            maxLines: 4,
            minLines: 2,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: i18n.addPersonalNotePlaceholder,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(i18n.cancelBtn),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: RigColors.amber,
                    foregroundColor: const Color(0xFF111318),
                  ),
                  onPressed: () => Navigator.of(context).pop(_ctrl.text.trim()),
                  child: Text(
                    i18n.saveBtn,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
