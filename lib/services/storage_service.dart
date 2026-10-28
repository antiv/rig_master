import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/gear_catalog.dart';
import '../models/gear_item.dart';
import '../models/rig_preset.dart';

class StorageService {
  static const _gearKey = 'rig_master_user_gear_v1';
  static const _presetsKey = 'rig_master_saved_presets_v1';

  Future<List<GearItem>> loadUserGear() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_gearKey);
    if (raw == null || raw.isEmpty) {
      final starter = defaultStarterGear();
      await saveUserGear(starter);
      return starter;
    }
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => GearItem.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return defaultStarterGear();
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
}
