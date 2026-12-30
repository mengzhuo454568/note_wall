import 'package:flutter/material.dart';

import '../data/settings_store.dart';
import '../l10n/strings.dart';

/// 跨页面共享的应用状态：语言与主题。用 ChangeNotifier 通知整棵树重建。
class AppState extends ChangeNotifier {
  AppState({
    required this.store,
    required this.themeMode,
    required this.langCode,
    required this.onboardingDone,
  });

  final SettingsStore store;
  ThemeMode themeMode;
  String langCode;
  bool onboardingDone;

  bool get isDark {
    if (themeMode == ThemeMode.system) {
      return WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark;
    }
    return themeMode == ThemeMode.dark;
  }

  S get s => S(langCode);

  Future<void> setTheme(ThemeMode mode) async {
    if (themeMode == mode) return;
    themeMode = mode;
    notifyListeners();
    final v = mode == ThemeMode.light
        ? 'light'
        : mode == ThemeMode.dark
            ? 'dark'
            : 'system';
    await store.saveTheme(v);
  }

  Future<void> setLang(String code) async {
    if (langCode == code) return;
    langCode = code;
    notifyListeners();
    await store.saveLang(code);
  }

  Future<void> completeOnboarding() async {
    onboardingDone = true;
    notifyListeners();
    await store.setOnboardingDone();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree');
    return scope!.notifier!;
  }
}

extension AppContextX on BuildContext {
  AppState get app => AppScope.of(this);
  S get s => AppScope.of(this).s;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}
