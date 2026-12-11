import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/gear_item.dart';
import '../models/rig_preset.dart';
import '../models/setlist.dart';

class StorageService {
  static const _gearKey = 'rig_master_user_gear_v2';
  static const _presetsKey = 'rig_master_saved_presets_v1';
  static const _setlistsKey = 'rig_master_setlists_v1';
  static const _clientIdKey = 'rig_master_client_id_v1';

  static String? _cachedClientId;

  @visibleForTesting
  static void clearCachedClientId() {
    _cachedClientId = null;
  }

  /// Vraća stabilan anonimni instalacioni ID sa prefiksom platforme
  /// (npr. `rm_ios_<uuid>`, `rm_android_<uuid>`) za metrike jedinstvenih korisnika.
  Future<String> getOrCreateClientId() async {
    final cached = _cachedClientId;
    if (cached != null && cached.isNotEmpty) {
      return cached;
    }

    final prefs = await SharedPreferences.getInstance();
    final existing = prefs.getString(_clientIdKey)?.trim();
    if (existing != null && existing.isNotEmpty) {
      _cachedClientId = existing;
      return existing;
    }

    final generated = 'rm_${_platformPrefix()}_${_generateUuidV4()}';
    await prefs.setString(_clientIdKey, generated);
    _cachedClientId = generated;
    return generated;
  }

  static String _platformPrefix() {
    if (kIsWeb) return 'web';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'ios',
      TargetPlatform.android => 'android',
      TargetPlatform.macOS => 'macos',
      TargetPlatform.windows => 'windows',
      TargetPlatform.linux => 'linux',
      TargetPlatform.fuchsia => 'fuchsia',
    };
  }

  static String _generateUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;

    final hex = bytes
        .map((b) => b.toRadixString(16).padLeft(2, '0'))
        .join();
    return '${hex.substring(0, 8)}-'
        '${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-'
        '${hex.substring(16, 20)}-'
        '${hex.substring(20, 32)}';
  }

  Future<List<GearItem>> loadUserGear() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_gearKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => GearItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveUserGear(List<GearItem> gear) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(gear.map((g) => g.toJson()).toList());
    await prefs.setString(_gearKey, encoded);
  }

  Future<List<SongRigPreset>> loadSavedPresets() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_presetsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => SongRigPreset.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> savePresets(List<SongRigPreset> presets) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(presets.map((p) => p.toJson()).toList());
    await prefs.setString(_presetsKey, encoded);
  }

  Future<List<RigSetlist>> loadSetlists() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_setlistsKey);
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(RigSetlist.fromJson)
          .where((s) => s.id.isNotEmpty && s.name.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveSetlists(List<RigSetlist> setlists) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(setlists.map((s) => s.toJson()).toList());
    await prefs.setString(_setlistsKey, encoded);
  }

  /// Kreira čitljiv JSON backup cele garaže (opreme), sačuvanih preseta i setlista.
  static String exportBackupJson({
    required List<GearItem> gear,
    required List<SongRigPreset> presets,
    List<RigSetlist> setlists = const [],
  }) {
    final payload = <String, dynamic>{
      'app': 'rig_master',
      'schemaVersion': 2,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'gear': gear.map((g) => g.toJson()).toList(),
      'presets': presets.map((p) => p.toJson()).toList(),
      if (setlists.isNotEmpty)
        'setlists': setlists.map((s) => s.toJson()).toList(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Parsira i validira JSON backup. Baca [FormatException] ako JSON nije validan
  /// RigMaster backup.
  static ({
    List<GearItem> gear,
    List<SongRigPreset> presets,
    List<RigSetlist> setlists,
  }) parseBackupJson(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Empty backup JSON');
    }
    final decoded = jsonDecode(trimmed);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root must be a JSON object');
    }
    if (!decoded.containsKey('gear') && !decoded.containsKey('presets')) {
      throw const FormatException('Missing gear/presets fields');
    }

    final rawGear = decoded['gear'];
    final rawPresets = decoded['presets'];
    final rawSetlists = decoded['setlists'];
    if (rawGear != null && rawGear is! List) {
      throw const FormatException('Invalid gear array');
    }
    if (rawPresets != null && rawPresets is! List) {
      throw const FormatException('Invalid presets array');
    }
    if (rawSetlists != null && rawSetlists is! List) {
      throw const FormatException('Invalid setlists array');
    }

    final gear = (rawGear as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(GearItem.fromJson)
        .where((g) => g.id.isNotEmpty && g.name.isNotEmpty)
        .toList();

    final presets = (rawPresets as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(SongRigPreset.fromJson)
        .where((p) => p.id.isNotEmpty && p.songTitle.isNotEmpty)
        .toList();

    final setlists = (rawSetlists as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(RigSetlist.fromJson)
        .where((s) => s.id.isNotEmpty && s.name.isNotEmpty)
        .toList();

    return (gear: gear, presets: presets, setlists: setlists);
  }

  /// Spaja postojeću opremu i presete sa uvezenim backup-om bez dupliranja po ID-u.
  static ({List<GearItem> gear, List<SongRigPreset> presets}) mergeBackup({
    required List<GearItem> existingGear,
    required List<SongRigPreset> existingPresets,
    required List<GearItem> importedGear,
    required List<SongRigPreset> importedPresets,
  }) {
    final existingGearIds = existingGear.map((g) => g.id).toSet();
    final mergedGear = [
      ...existingGear,
      for (final g in importedGear)
        if (!existingGearIds.contains(g.id)) g,
    ];

    final existingPresetIds = existingPresets.map((p) => p.id).toSet();
    final mergedPresets = [
      ...existingPresets,
      for (final p in importedPresets)
        if (!existingPresetIds.contains(p.id)) p,
    ];

    return (gear: mergedGear, presets: mergedPresets);
  }
}
