import 'package:material_ui/material_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../models/setlist.dart';
import '../services/i18n_service.dart';
import '../services/review_prompt.dart';
import '../services/storage_service.dart';
import '../services/tone_engine_service.dart';
import '../theme.dart';
import '../widgets/about_help_sheet.dart';
import 'gear_garage_screen.dart';
import 'gig_mode_screen.dart';
import 'preset_detail_screen.dart';
import 'tuner_metronome_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _storage = StorageService();
  final _toneEngine = ToneEngineService();
  final _songController = TextEditingController();
  final _savedSearchController = TextEditingController();

  int _tabIndex = 0;
  int _savedSubTab = 0;
  bool _loadingGear = true;
  bool _generating = false;
  String? _errorText;
  String _savedPresetsQuery = '';
  PlayingEnvironment _environment = PlayingEnvironment.bedroom;

  List<GearItem> _userGear = [];
  Set<String> _sessionExcludedGearIds = {};
  List<SongRigPreset> _savedPresets = [];
  List<RigSetlist> _setlists = [];

  List<GearItem> get _enabledGear =>
      _userGear.where((g) => g.isEnabled).toList();

  List<GearItem> get _disabledGear =>
      _userGear.where((g) => !g.isEnabled).toList();

  List<GearItem> get _effectiveQueryGear => _enabledGear
      .where((g) => !_sessionExcludedGearIds.contains(g.id))
      .toList();

  bool get _hasCustomSessionSelection =>
      _enabledGear.any((g) => _sessionExcludedGearIds.contains(g.id));

  Set<String> _prunedSessionExclusions(List<GearItem> gear) {
    final enabledIds =
        gear.where((g) => g.isEnabled).map((g) => g.id).toSet();
    return _sessionExcludedGearIds
        .where((id) => enabledIds.contains(id))
        .toSet();
  }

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
    I18nService.instance.currentLanguage.addListener(_onLanguageChanged);
  }

  void _onLanguageChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    I18nService.instance.currentLanguage.removeListener(_onLanguageChanged);
    _songController.dispose();
    _savedSearchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final gear = await _storage.loadUserGear();
    final presets = await _storage.loadSavedPresets();
    final setlists = await _storage.loadSetlists();
    if (!mounted) return;
    setState(() {
      _userGear = gear;
      _savedPresets = presets;
      _setlists = setlists;
      _loadingGear = false;
    });
  }

  Future<void> _addGear(GearItem item) async {
    if (_userGear.any((g) => g.id == item.id)) return;
    final updated = [..._userGear, item];
    setState(() => _userGear = updated);
    await _storage.saveUserGear(updated);
  }

  Future<void> _updateGear(GearItem item) async {
    final idx = _userGear.indexWhere((g) => g.id == item.id);
    if (idx == -1) return;
    final updated = List<GearItem>.from(_userGear);
    updated[idx] = item;
    setState(() {
      _userGear = updated;
      _sessionExcludedGearIds = _prunedSessionExclusions(updated);
    });
    await _storage.saveUserGear(updated);
  }

  Future<void> _removeGear(String id) async {
    final updated = _userGear.where((g) => g.id != id).toList();
    setState(() {
      _userGear = updated;
      _sessionExcludedGearIds = _prunedSessionExclusions(updated);
    });
    await _storage.saveUserGear(updated);
  }

  bool _isPresetSaved(String id) => _savedPresets.any((p) => p.id == id);

  Future<void> _toggleSavePreset(SongRigPreset preset) async {
    final exists = _isPresetSaved(preset.id);
    final updated = exists
        ? _savedPresets.where((p) => p.id != preset.id).toList()
        : [preset, ..._savedPresets];
    setState(() {
      _savedPresets = updated;
      if (updated.length <= 4 && _savedPresetsQuery.isNotEmpty) {
        _savedSearchController.clear();
        _savedPresetsQuery = '';
      }
    });
    await _storage.savePresets(updated);
  }

  Future<void> _updateSavedPreset(SongRigPreset updatedPreset) async {
    if (!_isPresetSaved(updatedPreset.id)) return;
    final updated = _savedPresets
        .map((p) => p.id == updatedPreset.id ? updatedPreset : p)
        .toList();
    setState(() => _savedPresets = updated);
    await _storage.savePresets(updated);
  }

  Future<void> _saveOrUpdateSetlist(RigSetlist setlist) async {
    final idx = _setlists.indexWhere((s) => s.id == setlist.id);
    final updated = List<RigSetlist>.from(_setlists);
    if (idx == -1) {
      updated.insert(0, setlist);
    } else {
      updated[idx] = setlist;
    }
    setState(() => _setlists = updated);
    await _storage.saveSetlists(updated);
  }

  Future<void> _confirmDeleteSetlist(RigSetlist setlist) async {
    final i18n = I18nService.instance;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RigColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: RigColors.border),
        ),
        title: Text(
          i18n.deleteSetlistTitle,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: RigColors.textPrimary,
          ),
        ),
        content: Text(
          i18n.deleteSetlistMessage(setlist.name),
          style: const TextStyle(
            fontSize: 13.5,
            color: RigColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              i18n.cancelBtn,
              style: const TextStyle(color: RigColors.textSecondary),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: RigColors.ledRed,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(i18n.deleteBtn),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final updated = _setlists.where((s) => s.id != setlist.id).toList();
    setState(() => _setlists = updated);
    await _storage.saveSetlists(updated);
  }

  List<SongRigPreset> _resolveSetlistPresets(RigSetlist setlist) {
    final byId = {for (final p in _savedPresets) p.id: p};
    return [
      for (final id in setlist.presetIds)
        if (byId.containsKey(id)) byId[id]!,
    ];
  }

  Future<void> _openSetlistEditor([RigSetlist? existing]) async {
    final i18n = I18nService.instance;
    if (_savedPresets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(i18n.needSavedPresetsForSetlist),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final result = await showModalBottomSheet<RigSetlist>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RigColors.bgSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (_) => _SetlistEditorSheet(
        existing: existing,
        availablePresets: _savedPresets,
      ),
    );
    if (result != null) {
      await _saveOrUpdateSetlist(result);
    }
  }

  Future<void> _launchGigMode(RigSetlist setlist) async {
    final resolved = _resolveSetlistPresets(setlist);
    if (resolved.isEmpty) {
      await _openSetlistEditor(setlist);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GigModeScreen(
          setlist: setlist,
          presets: resolved,
          userGear: _userGear,
          allSavedPresets: _savedPresets,
          onToggleSavePreset: _toggleSavePreset,
          onUpdatePreset: _updateSavedPreset,
        ),
      ),
    );
  }

  Future<void> _restoreBackup(
    List<GearItem> gear,
    List<SongRigPreset> presets,
  ) async {
    setState(() {
      _userGear = gear;
      _sessionExcludedGearIds = {};
      _savedPresets = presets;
      if (presets.length <= 4 && _savedPresetsQuery.isNotEmpty) {
        _savedSearchController.clear();
        _savedPresetsQuery = '';
      }
    });
    await _storage.saveUserGear(gear);
    await _storage.savePresets(presets);
  }

  Future<void> _confirmDeletePreset(SongRigPreset preset) async {
    final i18n = I18nService.instance;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: RigColors.bgCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: const BorderSide(color: RigColors.border),
        ),
        title: Text(
          i18n.deletePresetTitle,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: RigColors.textPrimary,
          ),
        ),
        content: Text(
          i18n.deletePresetConfirm(preset.songTitle),
          style: const TextStyle(
            fontSize: 13.5,
            color: RigColors.textSecondary,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              i18n.cancelBtn,
              style: const TextStyle(
                color: RigColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: RigColors.ledRed,
              foregroundColor: RigColors.textPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              i18n.deleteBtn,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _toggleSavePreset(preset);
    }
  }

  Future<void> _generateForSong([String? overrideQuery]) async {
    if (_generating) return;
    final i18n = I18nService.instance;
    final query = (overrideQuery ?? _songController.text).trim();
    if (query.isEmpty) {
      setState(() => _errorText = 'Unesi naziv pesme, izvođača ili željeni stil zvuka.');
      return;
    }
    if (overrideQuery != null) {
      _songController.text = overrideQuery;
    }

    if (_userGear.isEmpty) {
      setState(() => _errorText = i18n.addGuitarAndAmpFirst);
      return;
    }

    final enabledGear = _enabledGear;
    if (enabledGear.isEmpty) {
      setState(() => _errorText = i18n.allGearDisabledWarning);
      return;
    }

    final queryGear = _effectiveQueryGear;
    final guitars =
        queryGear.where((g) => g.category == GearCategory.guitar).toList();
    final amps =
        queryGear.where((g) => g.category == GearCategory.amp).toList();
    final hasUnpluggedInst =
        guitars.any(ToneEngineService.isUnpluggedCapableInstrument);
    if (guitars.isEmpty || (amps.isEmpty && !hasUnpluggedInst)) {
      setState(() {
        _errorText = (_disabledGear.isNotEmpty || _hasCustomSessionSelection)
            ? i18n.needSelectedGuitarAndAmpError
            : i18n.addGuitarAndAmpFirst;
      });
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _generating = true;
      _errorText = null;
    });

    try {
      final preset = await _toneEngine.generatePreset(
        songQuery: query,
        availableGear: queryGear,
        environment: _environment,
        language: I18nService.instance.language,
      );
      await recordPresetGenerated();
      if (!mounted) return;
      setState(() => _generating = false);
      await _openPresetDetail(preset);
      if (!mounted) return;
      await maybeAskForReview();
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
          onToggleSave: _toggleSavePreset,
          onUpdatePreset: _updateSavedPreset,
          userGear: _userGear,
          savedPresets: _savedPresets,
        ),
      ),
    );
  }

  void _showLanguagePicker() {
    final i18n = I18nService.instance;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: RigColors.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: RigColors.border,
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                i18n.languageSelectTitle,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              ...AppLanguage.values.map((lang) {
                final isSelected = lang == i18n.language;
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected ? RigColors.amber : RigColors.border,
                    ),
                  ),
                  child: Material(
                    color: isSelected
                        ? RigColors.amber.withValues(alpha: 0.16)
                        : RigColors.bgSurface,
                    borderRadius: BorderRadius.circular(12),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                    leading: Text(lang.flag, style: const TextStyle(fontSize: 22)),
                    title: Text(
                      lang.name,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? RigColors.amberLight : RigColors.textPrimary,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(LucideIcons.check, color: RigColors.amberLight, size: 20)
                        : null,
                    onTap: () async {
                      Navigator.of(ctx).pop();
                      await i18n.setLanguage(lang);
                    },
                  ),
                ),
              );
              }),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 12,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: RigColors.amber.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: RigColors.amber.withValues(alpha: 0.45),
                ),
              ),
              child: const Icon(
                LucideIcons.slidersHorizontal,
                size: 15,
                color: RigColors.amber,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'Rig',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: RigColors.textPrimary,
              ),
            ),
            const Text(
              'Master',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: RigColors.amber,
              ),
            ),
          ],
        ),
        actions: [
          // Birač jezika
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: _showLanguagePicker,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: RigColors.bgSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: RigColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(i18n.language.flag, style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 3),
                    Text(
                      i18n.language.code.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        color: RigColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Tooltip(
              message: ToneEngineService.activeConfiguredProviderLabel,
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => showAboutHelpSheet(
                  context,
                  initialTab: 1,
                  userGear: _userGear,
                  savedPresets: _savedPresets,
                  onRestoreBackup: _restoreBackup,
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
                        size: 11,
                        color: RigColors.amberLight,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        ToneEngineService.compactProviderLabel,
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: RigColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: IconButton(
              icon: const Icon(LucideIcons.circleHelp, size: 20),
              tooltip: i18n.helpGuide,
              color: RigColors.textSecondary,
              onPressed: () => showAboutHelpSheet(
                context,
                initialTab: 0,
                userGear: _userGear,
                savedPresets: _savedPresets,
                onRestoreBackup: _restoreBackup,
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
                  onUpdateGear: _updateGear,
                ),
                _buildSavedPresetsTab(),
                TunerMetronomeScreen(
                  userGear: _userGear,
                  savedPresets: _savedPresets,
                  embeddedInTab: true,
                ),
              ],
            ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        backgroundColor: RigColors.bgSurface,
        indicatorColor: RigColors.amber.withValues(alpha: 0.2),
        destinations: [
          NavigationDestination(
            icon: const Icon(LucideIcons.sparkles),
            label: i18n.tabDialer,
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_userGear.length}'),
              isLabelVisible: _userGear.isNotEmpty,
              backgroundColor: RigColors.amber,
              textColor: const Color(0xFF111318),
              child: const Icon(LucideIcons.guitar),
            ),
            label: i18n.tabGear,
          ),
          NavigationDestination(
            icon: Badge(
              label: Text('${_savedPresets.length}'),
              isLabelVisible: _savedPresets.isNotEmpty,
              backgroundColor: RigColors.guitarCyan,
              textColor: const Color(0xFF111318),
              child: const Icon(LucideIcons.bookmark),
            ),
            label: i18n.tabSaved,
          ),
          NavigationDestination(
            icon: const Icon(LucideIcons.gauge),
            label: i18n.tabTools,
          ),
        ],
      ),
    );
  }

  Future<void> _openQueryGearPicker() async {
    final enabled = _enabledGear;
    if (enabled.isEmpty) {
      setState(() => _tabIndex = 1);
      return;
    }

    final result = await showModalBottomSheet<Set<String>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: RigColors.bgPrimary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) => _QueryGearPickerBottomSheet(
        enabledGear: enabled,
        disabledGear: _disabledGear,
        initialExcludedIds: _sessionExcludedGearIds,
        onOpenMyGear: () {
          Navigator.of(sheetCtx).pop();
          setState(() => _tabIndex = 1);
        },
      ),
    );
    if (result != null && mounted) {
      setState(() {
        _sessionExcludedGearIds = result;
        _errorText = null;
      });
    }
  }

  Widget _buildToneFinderTab() {
    final i18n = I18nService.instance;
    final enabledGear = _enabledGear;
    final disabledGear = _disabledGear;
    final effectiveGear = _effectiveQueryGear;
    final hasCustomSelection = _hasCustomSessionSelection;
    final guitarsCount =
        enabledGear.where((g) => g.category == GearCategory.guitar).length;
    final ampsCount =
        enabledGear.where((g) => g.category == GearCategory.amp).length;
    final pedalsCount =
        enabledGear.where((g) => g.category == GearCategory.pedal).length;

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
                      Text(
                        i18n.activeGearSummary(guitarsCount, ampsCount, pedalsCount).toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: RigColors.amber,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          Text(
                            '$guitarsCount • $ampsCount • $pedalsCount',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: RigColors.textPrimary,
                            ),
                          ),
                          if (disabledGear.isNotEmpty) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: RigColors.amber.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: RigColors.amber.withValues(alpha: 0.35),
                                ),
                              ),
                              child: Text(
                                i18n.gearDisabledCountLabel(disabledGear.length),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: RigColors.amberLight,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _userGear.isEmpty
                            ? i18n.noGearWarning
                            : enabledGear.isEmpty
                                ? i18n.allGearDisabledWarning
                                : enabledGear.map((g) => g.name).take(4).join(', ') +
                                    (enabledGear.length > 4 ? '...' : ''),
                        maxLines: enabledGear.isEmpty ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: enabledGear.isEmpty
                              ? RigColors.amber
                              : RigColors.textMuted,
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
                        'Garage',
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
        if (_userGear.isEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: RigColors.bgCard,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: RigColors.amber.withValues(alpha: 0.35),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: RigColors.amber.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        LucideIcons.guitar,
                        color: RigColors.amber,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        i18n.emptyGarageWelcomeTitle,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: RigColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  i18n.emptyGarageWelcomeSubtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: RigColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: RigColors.amber,
                      foregroundColor: const Color(0xFF111318),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => setState(() => _tabIndex = 1),
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: Text(
                      i18n.openGarageBtn,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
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
              Text(
                i18n.dialToneBtn,
                style: const TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textPrimary,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                i18n.appTagline,
                style: const TextStyle(
                  fontSize: 13,
                  color: RigColors.textSecondary,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _songController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) {
                  if (!_generating) _generateForSong();
                },
                decoration: InputDecoration(
                  hintText: i18n.songInputPlaceholder,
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
              Text(
                i18n.selectEnvironmentLabel,
                style: const TextStyle(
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
                  final label = switch (env) {
                    PlayingEnvironment.bedroom => i18n.envBedroom,
                    PlayingEnvironment.stageBand => i18n.envStage,
                    PlayingEnvironment.studioHeadphones => i18n.envHeadphones,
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
                                label,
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
              if (enabledGear.isNotEmpty) ...[
                const SizedBox(height: 12),
                InkWell(
                  key: const Key('query_gear_selector_bar'),
                  borderRadius: BorderRadius.circular(11),
                  onTap: _generating ? null : _openQueryGearPicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: hasCustomSelection
                          ? RigColors.amber.withValues(alpha: 0.10)
                          : RigColors.bgSurface,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: hasCustomSelection
                            ? RigColors.amber.withValues(alpha: 0.55)
                            : RigColors.borderSubtle,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          LucideIcons.listChecks,
                          size: 14,
                          color: hasCustomSelection
                              ? RigColors.amberLight
                              : RigColors.textMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hasCustomSelection
                                    ? i18n.queryGearCustomLabel(
                                        effectiveGear.length,
                                        enabledGear.length,
                                      )
                                    : i18n.queryGearAllActiveLabel(
                                        enabledGear.length,
                                      ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: hasCustomSelection
                                      ? FontWeight.w700
                                      : FontWeight.w600,
                                  color: hasCustomSelection
                                      ? RigColors.amberLight
                                      : RigColors.textSecondary,
                                ),
                              ),
                              if (hasCustomSelection) ...[
                                const SizedBox(height: 2),
                                Text(
                                  effectiveGear
                                          .map((g) => g.name)
                                          .take(3)
                                          .join(', ') +
                                      (effectiveGear.length > 3 ? '...' : ''),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: RigColors.textMuted,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (hasCustomSelection) ...[
                          const SizedBox(width: 6),
                          InkWell(
                            key: const Key('query_gear_reset_btn'),
                            borderRadius: BorderRadius.circular(6),
                            onTap: _generating
                                ? null
                                : () => setState(() {
                                      _sessionExcludedGearIds = {};
                                      _errorText = null;
                                    }),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              child: Text(
                                i18n.queryGearResetBtn,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: RigColors.amberLight,
                                ),
                              ),
                            ),
                          ),
                        ] else ...[
                          const SizedBox(width: 6),
                          Text(
                            i18n.queryGearChooseBtn,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: RigColors.textMuted,
                            ),
                          ),
                        ],
                        const SizedBox(width: 2),
                        Icon(
                          LucideIcons.chevronRight,
                          size: 14,
                          color: hasCustomSelection
                              ? RigColors.amberLight
                              : RigColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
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
                        ? i18n.generatingBtn
                        : i18n.dialToneBtn,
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
        Text(
          i18n.quickSuggestionsTitle,
          style: const TextStyle(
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

  bool _matchesSavedPresetQuery(SongRigPreset preset, String normalizedQuery) {
    if (preset.songTitle.toLowerCase().contains(normalizedQuery) ||
        preset.artist.toLowerCase().contains(normalizedQuery) ||
        preset.genreOrVibe.toLowerCase().contains(normalizedQuery) ||
        preset.tuning.toLowerCase().contains(normalizedQuery)) {
      return true;
    }
    for (final section in preset.sections) {
      if (section.guitarSetup.gearName.toLowerCase().contains(normalizedQuery) ||
          section.ampSetup.gearName.toLowerCase().contains(normalizedQuery)) {
        return true;
      }
      for (final pedal in section.pedalSetups) {
        if (pedal.gearName.toLowerCase().contains(normalizedQuery)) {
          return true;
        }
      }
    }
    return false;
  }

  Widget _buildSavedPresetsTab() {
    final i18n = I18nService.instance;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: RigColors.bgSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: RigColors.border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _savedSegmentButton(
                    key: const Key('saved_subtab_tones'),
                    selected: _savedSubTab == 0,
                    icon: LucideIcons.bookmark,
                    label: '${i18n.savedTonesSegment} (${_savedPresets.length})',
                    onTap: () => setState(() => _savedSubTab = 0),
                  ),
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: _savedSegmentButton(
                    key: const Key('saved_subtab_setlists'),
                    selected: _savedSubTab == 1,
                    icon: LucideIcons.listMusic,
                    label: '${i18n.setlistsSegment} (${_setlists.length})',
                    onTap: () => setState(() => _savedSubTab = 1),
                  ),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: _savedSubTab == 0
              ? _buildSavedTonesListView()
              : _buildSetlistsView(),
        ),
      ],
    );
  }

  Widget _savedSegmentButton({
    required Key key,
    required bool selected,
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? RigColors.amber.withValues(alpha: 0.2) : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        key: key,
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 14,
                color: selected ? RigColors.amberLight : RigColors.textMuted,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: selected ? RigColors.amberLight : RigColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSetlistsView() {
    final i18n = I18nService.instance;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              key: const Key('new_setlist_btn'),
              onPressed: () => _openSetlistEditor(),
              style: FilledButton.styleFrom(
                backgroundColor: RigColors.amber,
                foregroundColor: RigColors.bgPrimary,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              icon: const Icon(LucideIcons.plus, size: 17),
              label: Text(
                i18n.newSetlistBtn,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ),
        ),
        Expanded(
          child: _setlists.isEmpty
              ? Center(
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
                            LucideIcons.listMusic,
                            size: 28,
                            color: RigColors.amberLight,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          i18n.noSetlistsYet,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: RigColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 36),
                  itemCount: _setlists.length,
                  itemBuilder: (context, index) {
                    final setlist = _setlists[index];
                    final resolved = _resolveSetlistPresets(setlist);
                    final tunings = resolved.map((p) => p.tuning).toSet().take(3).join(' • ');
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: RigColors.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: RigColors.border),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                LucideIcons.listMusic,
                                size: 18,
                                color: RigColors.amberLight,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  setlist.name,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: RigColors.textPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _openSetlistEditor(setlist),
                                icon: const Icon(
                                  LucideIcons.pencil,
                                  size: 16,
                                  color: RigColors.textSecondary,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _confirmDeleteSetlist(setlist),
                                icon: const Icon(
                                  LucideIcons.trash2,
                                  size: 16,
                                  color: RigColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                          if (setlist.notes.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              setlist.notes,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: RigColors.textSecondary,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          Text(
                            tunings.isNotEmpty
                                ? '${i18n.setlistSongCount(resolved.length)} • $tunings'
                                : i18n.setlistSongCount(resolved.length),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: RigColors.guitarCyan,
                            ),
                          ),
                          if (resolved.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              resolved
                                  .asMap()
                                  .entries
                                  .take(4)
                                  .map((e) => '${e.key + 1}. ${e.value.songTitle}')
                                  .join('   '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: RigColors.textMuted,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.tonalIcon(
                              onPressed: () => _launchGigMode(setlist),
                              style: FilledButton.styleFrom(
                                backgroundColor:
                                    RigColors.amber.withValues(alpha: 0.2),
                                foregroundColor: RigColors.amberLight,
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                              icon: const Icon(LucideIcons.play, size: 15),
                              label: Text(
                                i18n.launchGigModeBtn,
                                style: const TextStyle(fontWeight: FontWeight.w800),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildSavedTonesListView() {
    final i18n = I18nService.instance;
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
              Text(
                i18n.noSavedPresets,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: RigColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final showSearch = _savedPresets.length > 4;
    final normalizedQuery = showSearch ? _savedPresetsQuery.trim().toLowerCase() : '';
    final filteredPresets = normalizedQuery.isEmpty
        ? _savedPresets
        : _savedPresets
            .where((preset) => _matchesSavedPresetQuery(preset, normalizedQuery))
            .toList();

    return Column(
      children: [
        if (showSearch)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              key: const Key('saved_presets_search_field'),
              controller: _savedSearchController,
              textInputAction: TextInputAction.search,
              onChanged: (v) => setState(() => _savedPresetsQuery = v),
              decoration: InputDecoration(
                hintText: i18n.searchSavedPresetsPlaceholder,
                prefixIcon: const Icon(
                  LucideIcons.search,
                  size: 18,
                  color: RigColors.amber,
                ),
                suffixIcon: _savedPresetsQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _savedSearchController.clear();
                          setState(() => _savedPresetsQuery = '');
                        },
                        icon: const Icon(LucideIcons.x, size: 16),
                      )
                    : null,
              ),
            ),
          ),
        Expanded(
          child: filteredPresets.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: RigColors.bgSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: RigColors.border),
                          ),
                          child: const Icon(
                            LucideIcons.search,
                            size: 24,
                            color: RigColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          i18n.noMatchingSavedPresets,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: RigColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    showSearch ? 8 : 12,
                    16,
                    36,
                  ),
                  itemCount: filteredPresets.length,
                  itemBuilder: (context, index) {
                    final preset = filteredPresets[index];
                    final firstSection =
                        preset.sections.isNotEmpty ? preset.sections.first : null;
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: RigColors.border),
                      ),
                      child: Material(
                        color: RigColors.bgCard,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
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
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => TunerMetronomeScreen.open(
                                      context,
                                      initialTab: StudioToolTab.tuner,
                                      songPreset: preset,
                                      userGear: _userGear,
                                      savedPresets: _savedPresets,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: RigColors.guitarCyan.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: RigColors.guitarCyan.withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            LucideIcons.gauge,
                                            size: 12,
                                            color: RigColors.guitarCyan,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${i18n.tunerTitle} • ${preset.tuning}',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: RigColors.guitarCyan,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(8),
                                    onTap: () => TunerMetronomeScreen.open(
                                      context,
                                      initialTab: StudioToolTab.metronome,
                                      songPreset: preset,
                                      userGear: _userGear,
                                      savedPresets: _savedPresets,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: RigColors.amber.withValues(alpha: 0.14),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: RigColors.amber.withValues(alpha: 0.45),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            LucideIcons.timer,
                                            size: 12,
                                            color: RigColors.amberLight,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${i18n.metronomeTitle} • ${preset.tempoBpm} BPM (${preset.timeSignature})',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: RigColors.amberLight,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            onPressed: () => _confirmDeletePreset(preset),
                            icon: const Icon(
                              LucideIcons.trash2,
                              size: 18,
                              color: RigColors.textMuted,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _SetlistEditorSheet extends StatefulWidget {
  const _SetlistEditorSheet({
    this.existing,
    required this.availablePresets,
  });

  final RigSetlist? existing;
  final List<SongRigPreset> availablePresets;

  @override
  State<_SetlistEditorSheet> createState() => _SetlistEditorSheetState();
}

class _SetlistEditorSheetState extends State<_SetlistEditorSheet> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _notesCtrl;
  late List<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.existing?.name ?? '');
    _notesCtrl = TextEditingController(text: widget.existing?.notes ?? '');
    final validIds = widget.availablePresets.map((p) => p.id).toSet();
    _selectedIds = [
      for (final id in widget.existing?.presetIds ?? const <String>[])
        if (validIds.contains(id)) id,
    ];
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _moveUp(int index) {
    if (index <= 0) return;
    setState(() {
      final item = _selectedIds.removeAt(index);
      _selectedIds.insert(index - 1, item);
    });
  }

  void _moveDown(int index) {
    if (index >= _selectedIds.length - 1) return;
    setState(() {
      final item = _selectedIds.removeAt(index);
      _selectedIds.insert(index + 1, item);
    });
  }

  void _togglePreset(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _save() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) return;
    final now = DateTime.now();
    final setlist = RigSetlist(
      id: widget.existing?.id ?? 'setlist_${now.millisecondsSinceEpoch}',
      name: name,
      notes: _notesCtrl.text.trim(),
      presetIds: List<String>.from(_selectedIds),
      createdAt: widget.existing?.createdAt ?? now,
      updatedAt: now,
    );
    Navigator.of(context).pop(setlist);
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final byId = {for (final p in widget.availablePresets) p.id: p};
    final unselected = widget.availablePresets
        .where((p) => !_selectedIds.contains(p.id))
        .toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.78,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.existing == null
                          ? i18n.newSetlistBtn
                          : i18n.editSetlistTitle,
                      style: const TextStyle(
                        fontSize: 18,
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
              const SizedBox(height: 10),
              TextField(
                controller: _nameCtrl,
                autofocus: widget.existing == null,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: i18n.setlistNameLabel,
                  prefixIcon: const Icon(
                    LucideIcons.listMusic,
                    size: 18,
                    color: RigColors.amberLight,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _notesCtrl,
                decoration: InputDecoration(
                  labelText: i18n.setlistNotesLabel,
                  prefixIcon: const Icon(
                    LucideIcons.stickyNote,
                    size: 18,
                    color: RigColors.textMuted,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '${i18n.setlistSelectSongsLabel} (${_selectedIds.length})',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: RigColors.amberLight,
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView(
                  children: [
                    for (var i = 0; i < _selectedIds.length; i++)
                      if (byId[_selectedIds[i]] != null) ...[
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: RigColors.amber.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: RigColors.amber.withValues(alpha: 0.4),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 22,
                                child: Text(
                                  '${i + 1}.',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: RigColors.amberLight,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      byId[_selectedIds[i]]!.songTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: RigColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      '${byId[_selectedIds[i]]!.tuning} • ${byId[_selectedIds[i]]!.tempoBpm} BPM',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: RigColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: i > 0 ? () => _moveUp(i) : null,
                                icon: const Icon(LucideIcons.chevronUp, size: 16),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: i < _selectedIds.length - 1
                                    ? () => _moveDown(i)
                                    : null,
                                icon: const Icon(LucideIcons.chevronDown, size: 16),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => _togglePreset(_selectedIds[i]),
                                icon: const Icon(
                                  LucideIcons.x,
                                  size: 16,
                                  color: RigColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    for (final preset in unselected)
                      Container(
                        margin: const EdgeInsets.only(bottom: 6),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: RigColors.border),
                        ),
                        child: Material(
                          color: RigColors.bgCard,
                          borderRadius: BorderRadius.circular(12),
                          clipBehavior: Clip.antiAlias,
                          child: ListTile(
                            dense: true,
                            onTap: () => _togglePreset(preset.id),
                            leading: const Icon(
                              LucideIcons.plusCircle,
                              size: 18,
                              color: RigColors.textSecondary,
                            ),
                            title: Text(
                              preset.songTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: RigColors.textPrimary,
                              ),
                            ),
                            subtitle: Text(
                              '${preset.artist.isNotEmpty ? "${preset.artist} • " : ""}${preset.tuning}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: RigColors.textMuted,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _nameCtrl.text.trim().isNotEmpty ? _save : null,
                  style: FilledButton.styleFrom(
                    backgroundColor: RigColors.amber,
                    foregroundColor: RigColors.bgPrimary,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    i18n.saveBtn,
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
      ),
    );
  }
}

class _QueryGearPickerBottomSheet extends StatefulWidget {
  const _QueryGearPickerBottomSheet({
    required this.enabledGear,
    required this.disabledGear,
    required this.initialExcludedIds,
    required this.onOpenMyGear,
  });

  final List<GearItem> enabledGear;
  final List<GearItem> disabledGear;
  final Set<String> initialExcludedIds;
  final VoidCallback onOpenMyGear;

  @override
  State<_QueryGearPickerBottomSheet> createState() =>
      _QueryGearPickerBottomSheetState();
}

class _QueryGearPickerBottomSheetState
    extends State<_QueryGearPickerBottomSheet> {
  late Set<String> _excludedIds;

  @override
  void initState() {
    super.initState();
    _excludedIds = Set<String>.from(widget.initialExcludedIds);
  }

  List<GearItem> get _selectedGear => widget.enabledGear
      .where((g) => !_excludedIds.contains(g.id))
      .toList();

  bool get _isSelectionValid {
    final selected = _selectedGear;
    final guitars =
        selected.where((g) => g.category == GearCategory.guitar).toList();
    final amps = selected.where((g) => g.category == GearCategory.amp).toList();
    final hasUnplugged =
        guitars.any(ToneEngineService.isUnpluggedCapableInstrument);
    return guitars.isNotEmpty && (amps.isNotEmpty || hasUnplugged);
  }

  void _toggleItem(String id) {
    setState(() {
      if (_excludedIds.contains(id)) {
        _excludedIds.remove(id);
      } else {
        _excludedIds.add(id);
      }
    });
  }

  void _selectAll() {
    setState(() => _excludedIds.clear());
  }

  @override
  Widget build(BuildContext context) {
    final i18n = I18nService.instance;
    final selectedCount = _selectedGear.length;
    final totalEnabled = widget.enabledGear.length;
    final isValid = _isSelectionValid;

    final guitars = widget.enabledGear
        .where((g) => g.category == GearCategory.guitar)
        .toList();
    final amps = widget.enabledGear
        .where((g) => g.category == GearCategory.amp)
        .toList();
    final pedals = widget.enabledGear
        .where((g) => g.category == GearCategory.pedal)
        .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        i18n.queryGearPickerTitle,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: RigColors.textPrimary,
                        ),
                      ),
                    ),
                    if (_excludedIds.isNotEmpty)
                      TextButton(
                        key: const Key('query_gear_select_all_btn'),
                        onPressed: _selectAll,
                        child: Text(
                          i18n.selectAllBtn,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: RigColors.amberLight,
                          ),
                        ),
                      ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(LucideIcons.x, size: 20),
                    ),
                  ],
                ),
                Text(
                  i18n.queryGearPickerSubtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: RigColors.textSecondary,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    children: [
                      if (guitars.isNotEmpty)
                        _buildSelectableSection(
                          label: i18n.categoryGuitars,
                          items: guitars,
                          accentColor: RigColors.guitarCyan,
                          icon: LucideIcons.guitar,
                        ),
                      if (amps.isNotEmpty)
                        _buildSelectableSection(
                          label: i18n.categoryAmps,
                          items: amps,
                          accentColor: RigColors.ampGold,
                          icon: LucideIcons.speaker,
                        ),
                      if (pedals.isNotEmpty)
                        _buildSelectableSection(
                          label: i18n.categoryPedals,
                          items: pedals,
                          accentColor: RigColors.pedalCrimson,
                          icon: LucideIcons.slidersVertical,
                        ),
                      if (widget.disabledGear.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Container(
                          key: const Key('query_gear_disabled_section'),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: RigColors.bgSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: RigColors.borderSubtle),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    LucideIcons.powerOff,
                                    size: 14,
                                    color: RigColors.textMuted,
                                  ),
                                  const SizedBox(width: 7),
                                  Expanded(
                                    child: Text(
                                      i18n.disabledInMyGearTitle(
                                        widget.disabledGear.length,
                                      ),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: RigColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                i18n.disabledInMyGearHint,
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: RigColors.textMuted,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ...widget.disabledGear.map((item) {
                                final note = item.unavailableNote.trim();
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 2),
                                        child: Icon(
                                          LucideIcons.lock,
                                          size: 12,
                                          color: RigColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.localizedFullName(
                                                i18n.language,
                                              ),
                                              style: const TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                color: RigColors.textMuted,
                                              ),
                                            ),
                                            if (note.isNotEmpty)
                                              Text(
                                                note,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: RigColors.amberLight,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  key: const Key('query_gear_open_garage_btn'),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 32),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  onPressed: widget.onOpenMyGear,
                                  icon: const Icon(
                                    LucideIcons.arrowRight,
                                    size: 14,
                                    color: RigColors.amberLight,
                                  ),
                                  label: Text(
                                    i18n.manageInMyGearBtn,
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
                        ),
                      ],
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                if (!isValid) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      i18n.needSelectedGuitarAndAmpError,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: RigColors.ledRed,
                      ),
                    ),
                  ),
                ],
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    key: const Key('query_gear_apply_btn'),
                    onPressed: isValid
                        ? () => Navigator.of(context).pop(_excludedIds)
                        : null,
                    style: FilledButton.styleFrom(
                      backgroundColor: RigColors.amber,
                      foregroundColor: const Color(0xFF111318),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      i18n.applySelectionBtn(selectedCount, totalEnabled),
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
  }

  Widget _buildSelectableSection({
    required String label,
    required List<GearItem> items,
    required Color accentColor,
    required IconData icon,
  }) {
    final i18n = I18nService.instance;
    final selectedInCat =
        items.where((g) => !_excludedIds.contains(g.id)).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 15, color: accentColor),
              const SizedBox(width: 7),
              Text(
                '${label.toUpperCase()} ($selectedInCat/${items.length})',
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w800,
                  color: RigColors.textSecondary,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...items.map((item) {
            final selected = !_excludedIds.contains(item.id);
            return Container(
              margin: const EdgeInsets.only(bottom: 6),
              decoration: BoxDecoration(
                color: selected
                    ? RigColors.bgCard
                    : RigColors.bgSurface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected
                      ? accentColor.withValues(alpha: 0.45)
                      : RigColors.borderSubtle,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                clipBehavior: Clip.antiAlias,
                child: CheckboxListTile(
                  key: Key('query_gear_option_${item.id}'),
                  dense: true,
                  value: selected,
                  activeColor: RigColors.amber,
                  checkColor: const Color(0xFF111318),
                  controlAffinity: ListTileControlAffinity.leading,
                  onChanged: (_) => _toggleItem(item.id),
                  title: Text(
                    item.localizedFullName(i18n.language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: selected
                          ? RigColors.textPrimary
                          : RigColors.textMuted,
                    ),
                  ),
                  subtitle: Text(
                    item.localizedSubType(i18n.language),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      color: selected
                          ? accentColor
                          : RigColors.textMuted,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
