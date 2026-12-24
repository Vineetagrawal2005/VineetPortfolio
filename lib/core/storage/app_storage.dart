import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

class AppStorage {
  AppStorage._();
  static const _settings = 'settings';
  static const _draft = 'contact_draft';
  static const _themeKey = 'theme_mode';
  static const _lastRoleKey = 'last_role';

  static Box<String>? _settingsBox;
  static Box<String>? _draftBox;
  static final Map<String, String> _memSettings = {};
  static final Map<String, String> _memDraft = {};

  static Future<void> init() async {
    try {
      await Hive.initFlutter();
      _settingsBox = await Hive.openBox<String>(_settings);
      _draftBox = await Hive.openBox<String>(_draft);
    } catch (_) {
      // Fall back gracefully to in-memory storage if Hive is unavailable
      // (e.g. restricted private browsing mode or storage quota errors).
      _settingsBox = null;
      _draftBox = null;
    }
  }

  @visibleForTesting
  static Future<void> initForTest(String path) async {
    try {
      Hive.init(path);
      _settingsBox = await Hive.openBox<String>(_settings);
      _draftBox = await Hive.openBox<String>(_draft);
    } catch (_) {
      _settingsBox = null;
      _draftBox = null;
    }
  }

  static String? _getSetting(String key) {
    final box = _settingsBox;
    if (box != null && box.isOpen) {
      return box.get(key);
    }
    return _memSettings[key];
  }

  static Future<void> _putSetting(String key, String value) async {
    _memSettings[key] = value;
    final box = _settingsBox;
    if (box != null && box.isOpen) {
      try {
        await box.put(key, value);
      } catch (_) {}
    }
  }

  static ThemeMode readThemeMode() => switch (_getSetting(_themeKey)) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  static Future<void> saveThemeMode(ThemeMode mode) => _putSetting(
        _themeKey,
        switch (mode) {
          ThemeMode.light => 'light',
          ThemeMode.dark => 'dark',
          ThemeMode.system => 'system',
        },
      );

  static String? readLastRole() => _getSetting(_lastRoleKey);

  static Future<void> saveLastRole(String slug) => _putSetting(_lastRoleKey, slug);

  static Map<String, String> readDraft() {
    final box = _draftBox;
    if (box != null && box.isOpen) {
      return Map<String, String>.from(box.toMap());
    }
    return Map<String, String>.from(_memDraft);
  }

  static Future<void> saveDraft(Map<String, String> draft) async {
    _memDraft
      ..clear()
      ..addAll(draft);
    final box = _draftBox;
    if (box != null && box.isOpen) {
      try {
        await box.clear();
        await box.putAll(draft);
      } catch (_) {}
    }
  }

  static Future<void> clearDraft() async {
    _memDraft.clear();
    final box = _draftBox;
    if (box != null && box.isOpen) {
      try {
        await box.clear();
      } catch (_) {}
    }
  }
}
