import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_state.dart';
import 'data/settings_store.dart';
import 'pages/detail_page.dart';
import 'pages/editor_page.dart';
import 'pages/home_page.dart';
import 'pages/onboarding_page.dart';
import 'pages/search_page.dart';
import 'pages/settings_page.dart';
import 'routes.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final store = SettingsStore();
  final cfg = await store.load();
  final state = AppState(
    store: store,
    themeMode: cfg.themeMode,
    langCode: cfg.lang,
    onboardingDone: cfg.onboardingDone,
  );
  runApp(NoteWallApp(state: state));
}

class NoteWallApp extends StatelessWidget {
  final AppState state;

  const NoteWallApp({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: state,
      child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          return MaterialApp(
            title: 'NoteWall',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: state.themeMode,
            locale: Locale(state.langCode),
            supportedLocales: const [
              Locale('zh'),
              Locale('en'),
              Locale('vi'),
            ],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            initialRoute:
                state.onboardingDone ? AppRoutes.home : AppRoutes.onboarding,
            onGenerateRoute: (settings) {
              Widget page;
              switch (settings.name) {
                case AppRoutes.onboarding:
                  page = const OnboardingPage();
                  break;
                case AppRoutes.editor:
                  page = EditorPage(noteId: settings.arguments as int?);
                  break;
                case AppRoutes.detail:
                  page = DetailPage(noteId: settings.arguments! as int);
                  break;
                case AppRoutes.search:
                  page = const SearchPage();
                  break;
                case AppRoutes.settings:
                  page = const SettingsPage();
                  break;
                default:
                  page = const HomePage();
              }
              return MaterialPageRoute(
                settings: settings,
                builder: (_) => page,
              );
            },
          );
        },
      ),
    );
  }
}
