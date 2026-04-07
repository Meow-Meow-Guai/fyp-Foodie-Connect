import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'data/storage/shared_preferences.dart';
import 'data/services/api_service.dart';
import 'l10n/generated/translations.g.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/restaurant_provider.dart';
import 'presentation/providers/menu_provider.dart';
import 'presentation/providers/staff_provider.dart';
import 'presentation/providers/chat_provider.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/auth/register_screen.dart';
import 'presentation/screens/dashboard/dashboard_screen.dart';
import 'presentation/screens/restaurant/restaurant_edit_screen.dart';
import 'presentation/screens/settings/settings_screen.dart';

/// 应用入口点
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化本地存储
  await PrefsStorage.init();

  // 初始化缓存服务
  // await CacheService().init();

  // 初始化API服务
  await ApiService().init();

  // 创建并初始化AuthProvider
  final authProvider = AuthProvider();
  await authProvider.init();

  // 从本地存储读取语言设置
  final savedLanguage = PrefsStorage.getString(AppConstants.languageKey);
  if (savedLanguage != null) {
    // 如果有保存的语言，使用保存的语言
    try {
      final locale = AppLocale.values.firstWhere(
        (element) => element.toString() == savedLanguage,
      );
      LocaleSettings.setLocale(locale);
    } catch (e) {
      // 如果保存的语言无效，使用英语作为默认语言
      LocaleSettings.setLocale(AppLocale.en);
    }
  } else {
    // 如果没有保存的语言，使用英语作为默认语言
    LocaleSettings.setLocale(AppLocale.en);
  }

  runApp(FoodieConnectApp(authProvider: authProvider));
}

/// 主应用组件
class FoodieConnectApp extends StatelessWidget {
  final AuthProvider authProvider;

  const FoodieConnectApp({super.key, required this.authProvider});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authProvider),
        ChangeNotifierProvider(create: (_) => RestaurantProvider()),
        ChangeNotifierProvider(create: (_) => ChatProvider()),
        ChangeNotifierProvider(create: (_) => MenuProvider()),
        ChangeNotifierProvider(create: (_) => StaffProvider())
      ],
      child: TranslationProvider(
        child: Builder(
          builder: (context) {
            final t = Translations.of(context);

            return MaterialApp(
              title: t.common.appName,  // 使用翻译
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: ThemeMode.system,
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: AppLocaleUtils.supportedLocales,
              home: Consumer<AuthProvider>(
                builder: (context, authProvider, child) {
                  return authProvider.isLoggedIn
                      ? const DashboardScreen()
                      : const LoginScreen();
                },
              ),
              onGenerateRoute: (settings) {
                return MaterialPageRoute(
                  builder: (context) {
                    switch (settings.name) {
                      case '/login':
                        return const LoginScreen();
                      case '/register':
                        return const RegisterScreen();
                      case '/dashboard':
                        return const DashboardScreen();
                      case '/restaurant/edit':
                        return const RestaurantEditScreen();
                      case '/settings':
                        return const SettingsScreen();
                      default:
                        return const LoginScreen();
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}
