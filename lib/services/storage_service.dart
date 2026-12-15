import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/capsule_item.dart';

class StorageService {
  static const String _themeKey = 'aura_is_dark_mode';
  static const String _capsuleKey = 'aura_saved_capsule_items';
  static const String _vipCodeSecureKey = 'aura_vip_stylist_passcode';

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  StorageService({
    required SharedPreferences prefs,
    FlutterSecureStorage? secureStorage,
  }) : _prefs = prefs,
       _secureStorage =
           secureStorage ??
           const FlutterSecureStorage(
             aOptions: AndroidOptions(encryptedSharedPreferences: true),
           );

  bool loadDarkMode() {
    return _prefs.getBool(_themeKey) ?? false;
  }

  Future<void> saveDarkMode(bool isDark) async {
    await _prefs.setBool(_themeKey, isDark);
  }

  List<CapsuleItem> loadCapsuleItems() {
    final rawJson = _prefs.getString(_capsuleKey);
    if (rawJson == null || rawJson.isEmpty) {
      return [];
    }
    try {
      final decodedList = jsonDecode(rawJson) as List<dynamic>;
      return decodedList
          .map((item) => CapsuleItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveCapsuleItems(List<CapsuleItem> items) async {
    final encodedList = items.map((item) => item.toJson()).toList();
    await _prefs.setString(_capsuleKey, jsonEncode(encodedList));
  }

  Future<String?> loadVipStylistCode() async {
    return _secureStorage.read(key: _vipCodeSecureKey);
  }

  Future<void> saveVipStylistCode(String code) async {
    await _secureStorage.write(key: _vipCodeSecureKey, value: code);
  }

  Future<void> clearVipStylistCode() async {
    await _secureStorage.delete(key: _vipCodeSecureKey);
  }
}
