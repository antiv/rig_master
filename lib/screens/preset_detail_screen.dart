import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/rig_preset.dart';
import '../theme.dart';
import '../widgets/gear_setup_card.dart';

class PresetDetailScreen extends StatefulWidget {
  const PresetDetailScreen({
    super.key,
    required this.preset,
    required this.isSaved,
    required this.onToggleSave,
  });

  final SongRigPreset preset;
  final bool isSaved;
  final VoidCallback onToggleSave;

  @override
  State<PresetDetailScreen> createState() => _PresetDetailScreenState();
}

class _PresetDetailScreenState extends State<PresetDetailScreen> {
  int _selectedSectionIndex = 0;
  late bool _saved;

  @override
  void initState() {
    super.initState();
    _saved = widget.isSaved;
    // Ako postoji "Ritam" (druga sekcija), prikaži prvo prvu sekciju ali omogući lak prelaz.
  }

  @override
  Widget build(BuildContext context) {
    final preset = widget.preset;
    final sections = preset.sections;
    final currentSection = sections.isNotEmpty
        ? sections[_selectedSectionIndex.clamp(0, sections.length - 1)]
        : null;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Podešavanje opreme',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.tonalIcon(
              onPressed: () {
                widget.onToggleSave();
                setState(() => _saved = !_saved);
              },
              style: FilledButton.styleFrom(
                backgroundColor: _saved
                    ? RigColors.amber.withValues(alpha: 0.2)
                    : RigColors.bgElevated,
                foregroundColor:
                    _saved ? RigColors.amberLight : RigColors.textPrimary,
              ),
              icon: Icon(
                _saved ? LucideIcons.bookmarkCheck : LucideIcons.bookmarkPlus,
                size: 17,
              ),
              label: Text(
                _saved ? 'Sačuvano' : 'Sačuvaj',
                style: const TextStyle(
                  fontSize: 13,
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
          _buildSongOverviewCard(preset),
          const SizedBox(height: 14),

          // 2. Redosled povezivanja (Signal Chain)
          SignalChainBanner(chain: preset.signalChain),
          const SizedBox(height: 18),

          // 3. Tabovi za delove pesme (Clean/Uvod, Ritam, Solo...)
          if (sections.isNotEmpty) ...[
            const Text(
              'DELOVI PESME (IZABERI SEKCIJU)',
              style: TextStyle(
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

            // Gitara
            GearSetupCard(setup: currentSection.guitarSetup),

            // Pojačalo
            GearSetupCard(setup: currentSection.ampSetup),

            // Pedale
            if (currentSection.pedalSetups.isNotEmpty) ...[
              const Padding(
                padding: EdgeInsets.only(top: 6, bottom: 10),
                child: Text(
                  'PEDALE I EFEKTI U OVOJ SEKCIJI',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    color: RigColors.textMuted,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              ...currentSection.pedalSetups.map(
                (p) => GearSetupCard(setup: p),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildSongOverviewCard(SongRigPreset preset) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: RigColors.bgSurface,
        borderRadius: BorderRadius.circular(18),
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
                          : 'Lokalni Algoritam'),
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
              _buildMetaPill(LucideIcons.music, preset.genreOrVibe),
              _buildMetaPill(LucideIcons.slidersVertical, 'Štim: ${preset.tuning}'),
              _buildMetaPill(
                LucideIcons.volume2,
                'Režim: ${preset.playingEnvironment.shortLabelSr}',
              ),
            ],
          ),
          if (preset.whyThisGear.trim().isNotEmpty) ...[
            const SizedBox(height: 14),
            const Divider(color: RigColors.borderSubtle, height: 1),
            const SizedBox(height: 12),
            const Text(
              'ZAŠTO OVA KOMBINACIJA OPREME',
              style: TextStyle(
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
            const Text(
              'GAIN-STAGING I AKUSTIKA PROSTORA',
              style: TextStyle(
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
            const Text(
              'TEHNIKA I SAVETI ZA SVIRANJE',
              style: TextStyle(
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

  Widget _buildMetaPill(IconData icon, String text) {
    return Container(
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
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: RigColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
