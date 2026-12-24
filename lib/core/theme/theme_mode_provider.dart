import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../storage/app_storage.dart';

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => AppStorage.readThemeMode();

  Future<void> toggle() async {
    final next = switch (state) {
      ThemeMode.dark => ThemeMode.light,
      ThemeMode.light => ThemeMode.dark,
      ThemeMode.system => WidgetsBinding.instance.platformDispatcher.platformBrightness == Brightness.dark ? ThemeMode.light : ThemeMode.dark,
    };
    state = next;
    await AppStorage.saveThemeMode(next);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(ThemeModeController.new);
