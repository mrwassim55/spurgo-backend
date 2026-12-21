import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/config/app_config.dart';
import 'core/bindings/initial_binding.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'core/utils/app_storage.dart';
import 'core/localization/app_translations.dart';
import 'core/services/libya_location_repository.dart';
import 'core/web/web_shell.dart';

/// ── Environment switching ────────────────────────────────────────────────────
/// To change environment, update the --dart-define flag in your run config:
///
///   Dev:     flutter run --dart-define=ENV=dev
///   Staging: flutter run --dart-define=ENV=staging
///   Prod:    flutter run --dart-define=ENV=prod
///
/// Or in VS Code launch.json:
///   "args": ["--dart-define=ENV=staging"]
/// ─────────────────────────────────────────────────────────────────────────────
// ponytail: release builds default to prod — a plain `flutter build apk` shipped .env.dev (127.0.0.1 = the phone itself).
const String _env = String.fromEnvironment('ENV', defaultValue: kReleaseMode ? 'prod' : 'dev');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  debugPrint('STARTUP: Environment flag ENV: $_env');
  // Load the correct .env file based on the compile-time ENV flag
  const envFile = '.env.$_env';
  await AppConfig.load(envFile);
  await AppConfig.loadBaseUrlOverride();
  
  // Load saved language preference, defaulting to Arabic ('ar')
  final savedLang = await AppStorage.getString('language_code') ?? 'ar';
  final locale = Locale(savedLang);
  
  debugPrint('STARTUP: Base URL from Config: ${AppConfig.apiBaseUrl}');
  debugPrint('STARTUP: Loaded Locale: $savedLang');

  // Ready before any page: the pickers look it up as they are built, and a web link can open one first.
  Get.put(await LibyaLocationRepository().init(), permanent: true);

  if (kIsWeb) await preloadFirstPage();
  await WebLink.capture();
  runApp(SpurgoApp(locale: locale));
}

class SpurgoApp extends StatelessWidget {
  final Locale locale;
  const SpurgoApp({super.key, this.locale = const Locale('ar')});

  @override
  Widget build(BuildContext context) {
    // Keep GetX's cached translation table in sync across hot reloads.
    Get.addTranslations(AppTranslations().keys);

    return GetMaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      translations: AppTranslations(),
      locale: locale,
      fallbackLocale: const Locale('ar'),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
      ],
      builder: (context, child) {
        final currentLocale = Get.locale ?? locale;
        final isRtl = currentLocale.languageCode == 'ar';
        return Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: kIsWeb ? WebShell(child: child!) : child!,
        );
      },

      // ── Browser: see core/web/web_shell.dart ─────────────────
      navigatorObservers: [if (kIsWeb) WebShellObserver.instance],
      customTransition: kIsWeb ? WebPageTransition() : null,
      transitionDuration: kIsWeb ? const Duration(milliseconds: 140) : null,
      // Chip rows and pull-to-refresh can be dragged with the mouse.
      scrollBehavior: kIsWeb
          ? const MaterialScrollBehavior().copyWith(dragDevices: PointerDeviceKind.values.toSet())
          : null,

      // ── Routing ──────────────────────────────────────────────
      initialBinding: InitialBinding(),
      initialRoute: AppRoutes.splash,
      getPages: AppPages.pages,
      unknownRoute: GetPage(
        name: '/not-found',
        page: () => const Scaffold(
          body: Center(child: Text('Page not found')),
        ),
      ),

      // ── Theme ─────────────────────────────────────────────────
      // TODO: Replace with full app theme when UI phase begins
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF7A00)),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarBrightness: Brightness.light, // iOS: Black text/numbers/icons
            statusBarIconBrightness: Brightness.dark, // Android: Black icons
            systemNavigationBarColor: Colors.white,
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
        ),
        fontFamily: GoogleFonts.cairo().fontFamily,
        textTheme: GoogleFonts.cairoTextTheme(),
        dialogTheme: const DialogThemeData(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(4)),
          ),
          // Most dialogs ask for the full width, which is only right on a phone.
          constraints: kIsWeb ? BoxConstraints(minWidth: 280, maxWidth: 460) : null,
        ),
      ),
    );
  }
}
