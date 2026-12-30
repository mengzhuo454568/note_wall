import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 设置项（设计文档 6.3）。API Key 只存本机。
class AppSettings {
  final String baseUrl;
  final String apiKey;
  final String model;
  final ThemeMode themeMode;
  final String lang;
  final bool onboardingDone;

  const AppSettings({
    required this.baseUrl,
    required this.apiKey,
    required this.model,
    required this.themeMode,
    required this.lang,
    required this.onboardingDone,
  });
}

class SettingsStore {
  static const _kBase = 'api_base';
  static const _kKey = 'api_key';
  static const _kModel = 'model_id';
  static const _kTheme = 'theme_mode';
  static const _kLang = 'app_lang';
  static const _kOnboard = 'onboarding_done';

  static const defaultBase = 'https://api.openai.com/v1';
  static const defaultModel = 'gpt-4o-mini';

  Future<AppSettings> load() async {
    final p = await SharedPreferences.getInstance();
    return AppSettings(
      baseUrl: p.getString(_kBase) ?? defaultBase,
      apiKey: p.getString(_kKey) ?? '',
      model: p.getString(_kModel) ?? defaultModel,
      themeMode: _parseTheme(p.getString(_kTheme)),
      lang: p.getString(_kLang) ?? _systemLang(),
      onboardingDone: p.getBool(_kOnboard) ?? false,
    );
  }

  Future<void> saveModelConfig({
    required String baseUrl,
    required String apiKey,
    required String model,
  }) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kBase, baseUrl.trim());
    await p.setString(_kKey, apiKey.trim());
    await p.setString(_kModel, model.trim());
  }

  Future<void> saveTheme(String mode) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kTheme, mode);
  }

  Future<void> saveLang(String lang) async {
    final p = await SharedPreferences.getInstance();
    await p.setString(_kLang, lang);
  }

  Future<void> setOnboardingDone() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(_kOnboard, true);
  }

  static ThemeMode _parseTheme(String? v) {
    switch (v) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _systemLang() {
    final code = ui.PlatformDispatcher.instance.locale.languageCode;
    if (code == 'en' || code == 'vi') return code;
    return 'zh';
  }
}
