import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../services/storage_service.dart';
import '../services/tone_engine_service.dart';
import '../theme.dart';
import 'gear_garage_screen.dart';
import 'preset_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  final _toneEngine = ToneEngineService();
  final _songController = TextEditingController();

  int _tabIndex = 0;
  bool _loadingGear = true;
  bool _generating = false;
  String? _errorText;
  PlayingEnvironment _environment = PlayingEnvironment.bedroom;

  List<GearItem> _userGear = [];
  List<SongRigPreset> _savedPresets = [];

  static const List<String> _quickSongs = [
    'Pink Floyd - Comfortably Numb',
    'Metallica - Enter Sandman',
    'Dire Straits - Sultans of Swing',
    'Nirvana - Smells Like Teen Spirit',
    'AC/DC - Back in Black',
    'Jimi Hendrix - Little Wing',
    'John Mayer - Slow Dancing in a Burning Room',
    "Guns N' Roses - Sweet Child O' Mine",
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _songController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final gear = await _storage.loadUserGear();
    final presets = await _storage.loadSavedPresets();
    if (!mounted) return;
    setState(() {
      _userGear = gear;
      _savedPresets = presets;
      _loadingGear = false;
    });
  }

  Future<void> _addGear(GearItem item) async {
    if (_userGear.any((g) => g.id == item.id)) return;
    final updated = [..._userGear, item];
    setState(() => _userGear = updated);
    await _storage.saveUserGear(updated);
  }

  Future<void> _removeGear(String id) async {
    final updated = _userGear.where((g) => g.id != id).toList();
    setState(() => _userGear = updated);
    await _storage.saveUserGear(updated);
  }

  bool _isPresetSaved(String id) => _savedPresets.any((p) => p.id == id);

  Future<void> _toggleSavePreset(SongRigPreset preset) async {
    final exists = _isPresetSaved(preset.id);
    final updated = exists
        ? _savedPresets.where((p) => p.id != preset.id).toList()
        : [preset, ..._savedPresets];
    setState(() => _savedPresets = updated);
    await _storage.savePresets(updated);
  }

  Future<void> _generateForSong([String? overrideQuery]) async {
    final query = (overrideQuery ?? _songController.text).trim();
    if (query.isEmpty) {
      setState(() => _errorText = 'Unesi naziv pesme, izvođača ili željeni stil zvuka.');
      return;
    }
    if (overrideQuery != null) {
      _songController.text = overrideQuery;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _generating = true;
      _errorText = null;
    });

    try {
      final preset = await _toneEngine.generatePreset(
        songQuery: query,
        availableGear: _userGear,
        environment: _environment,
      );
      if (!mounted) return;
      setState(() => _generating = false);
      await _openPresetDetail(preset);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _generating = false;
        _errorText = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  Future<void> _openPresetDetail(SongRigPreset preset) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PresetDetailScreen(
          preset: preset,
          isSaved: _isPresetSaved(preset.id),
          onToggleSave: () => _toggleSavePreset(preset),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: RigColors.amber.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: RigColors.amber.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                LucideIcons.slidersHorizontal,
                size: 18,
                color: RigColors.amber,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Rig',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: RigColors.textPrimary,
              ),
            ),
            const Text(
              'Master',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: RigColors.amber,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: RigColors.bgSurface,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: RigColors.border),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    LucideIcons.cpu,
                    size: 12,
                    color: RigColors.amberLight,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    ToneEngineService.activeConfiguredProviderLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: RigColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: _loadingGear
          ? const Center(child: CircularProgressIndicator())
          : IndexedStack(
              index: _tabIndex,
              children: [
                _buildToneFinderTab(),
                GearGarageScreen(
                  userGear: _userGear,
                  onAddGear: _addGear,
                  onRemoveGear: _removeGear,
                ),
                _buildSavedPresetsTab(),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        backgroundColor: RigColors.bgSurface,
        indicatorColor: RigColors.amber.withValues(alpha: 0.2),
        destinations: [
          const NavigationDestination(
            icon: Icon(LucideIcons.sparkles),
            label: 'Pronađi zvuk',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_userGear.length}'),
              isLabelVisible: _userGear.isNotEmpty,
              backgroundColor: RigColors.amber,
              textColor: const Color(0xFF111318),
              child: const Icon(LucideIcons.guitar),
            ),
            label: 'Moja oprema',
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_savedPresets.length}'),
              isLabelVisible: _savedPresets.isNotEmpty,
              backgroundColor: RigColors.guitarCyan,
              textColor: const Color(0xFF111318),
              child: const Icon(LucideIcons.bookmark),
            ),
            label: 'Sačuvano',
          ),
        ],
      ),
    );
  }

  Widget _buildToneFinderTab() {
    final guitarsCount =
        _userGear.where((g) => g.category == GearCategory.guitar).length;
    final ampsCount =
        _userGear.where((g) => g.category == GearCategory.amp).length;
    final pedalsCount =
        _userGear.where((g) => g.category == GearCategory.pedal).length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 36),
      children: [
        // 1. Pregled aktivne opreme korisnika
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => setState(() => _tabIndex = 1),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: RigColors.bgSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: RigColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'TVOJA RASPOLOŽIVA OPREMA',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: RigColors.amber,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '$guitarsCount gitara • $ampsCount pojačala • $pedalsCount pedala',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: RigColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _userGear.map((g) => g.name).take(4).join(', ') +
                            (_userGear.length > 4 ? '...' : ''),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: RigColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: RigColors.bgCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: RigColors.border),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Izmeni',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: RigColors.textPrimary,
                        ),
                      ),
                      SizedBox(width: 4),
                      Icon(LucideIcons.chevronRight, size: 15),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // 2. Glavna kartica za pretragu pesme / tona
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: RigColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Koju pesmu želiš da sviraš?',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Unesi naziv pesme, gitaristu ili stil (npr. "Comfortably Numb", "Master of Puppets", "Blues Solo") i dobićeš tačna podešavanja za svoju opremu.',
                style: TextStyle(
                  fontSize: 13,
                  color: RigColors.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _songController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _generateForSong(),
                decoration: InputDecoration(
                  hintText: 'Npr. Pink Floyd - Comfortably Numb...',
                  prefixIcon: const Icon(
                    LucideIcons.music,
                    size: 19,
                    color: RigColors.amber,
                  ),
                  suffixIcon: _songController.text.isNotEmpty
                      ? IconButton(
                          onPressed: () =>
                              setState(() => _songController.clear()),
                          icon: const Icon(LucideIcons.x, size: 16),
                        )
                      : null,
                ),
                onChanged: (_) => setState(() {}),
              ),
              if (_errorText != null) ...[
                const SizedBox(height: 10),
                Text(
                  _errorText!,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: RigColors.ledRed,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              const Text(
                'GDE SVIRAŠ (REŽIM GLASNOĆE)',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textMuted,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: PlayingEnvironment.values.map((env) {
                  final selected = _environment == env;
                  final icon = switch (env) {
                    PlayingEnvironment.bedroom => LucideIcons.house,
                    PlayingEnvironment.stageBand => LucideIcons.volume2,
                    PlayingEnvironment.studioHeadphones =>
                      LucideIcons.headphones,
                  };
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: env == PlayingEnvironment.values.last ? 0 : 6,
                      ),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(11),
                        onTap: () => setState(() => _environment = env),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? RigColors.amber.withValues(alpha: 0.16)
                                : RigColors.bgSurface,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: selected
                                  ? RigColors.amber
                                  : RigColors.border,
                            ),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                icon,
                                size: 15,
                                color: selected
                                    ? RigColors.amberLight
                                    : RigColors.textSecondary,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                env.shortLabelSr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: selected
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                  color: selected
                                      ? RigColors.amberLight
                                      : RigColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton.icon(
                  onPressed: _generating ? null : () => _generateForSong(),
                  style: FilledButton.styleFrom(
                    backgroundColor: RigColors.amber,
                    foregroundColor: const Color(0xFF111318),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _generating
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Color(0xFF111318),
                          ),
                        )
                      : const Icon(LucideIcons.slidersHorizontal, size: 18),
                  label: Text(
                    _generating
                        ? 'Analiziram opremu i potenciometre...'
                        : 'Podesi moju opremu',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // 3. Brzi predlozi poznatih pesama
        const Text(
          'BRZI PREDLOZI PESAMA',
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w800,
            color: RigColors.textMuted,
            letterSpacing: 0.7,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quickSongs.map((song) {
            return ActionChip(
              onPressed: _generating ? null : () => _generateForSong(song),
              backgroundColor: RigColors.bgSurface,
              side: const BorderSide(color: RigColors.border),
              avatar: const Icon(
                LucideIcons.play,
                size: 13,
                color: RigColors.amber,
              ),
              label: Text(
                song,
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: RigColors.textPrimary,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSavedPresetsTab() {
    if (_savedPresets.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: RigColors.bgSurface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: RigColors.border),
                ),
                child: const Icon(
                  LucideIcons.bookmark,
                  size: 28,
                  color: RigColors.textMuted,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Nema sačuvanih preseta',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: RigColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kada generišeš podešavanja za neku pesmu, klikni na "Sačuvaj" u gornjem desnom uglu da ti uvek budu dostupna offline.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: RigColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 36),
      itemCount: _savedPresets.length,
      itemBuilder: (context, index) {
        final preset = _savedPresets[index];
        final firstSection =
            preset.sections.isNotEmpty ? preset.sections.first : null;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: RigColors.bgCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: RigColors.border),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            onTap: () => _openPresetDetail(preset),
            title: Text(
              preset.songTitle,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: RigColors.textPrimary,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (preset.artist.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    '${preset.artist} • ${preset.genreOrVibe}',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: RigColors.amberLight,
                    ),
                  ),
                ],
                if (firstSection != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    '${firstSection.guitarSetup.gearName} → ${firstSection.ampSetup.gearName}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: RigColors.textSecondary,
                    ),
                  ),
                ],
              ],
            ),
            trailing: IconButton(
              onPressed: () => _toggleSavePreset(preset),
              icon: const Icon(
                LucideIcons.trash2,
                size: 18,
                color: RigColors.textMuted,
              ),
            ),
          ),
        );
      },
    );
  }
}
