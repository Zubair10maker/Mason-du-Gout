import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/settings_provider.dart';
import 'core/theme/app_theme.dart';
import 'data/database.dart';
import 'features/account/account_screen.dart';
import 'features/admin/admin_screen.dart';
import 'features/auth/auth_screens.dart';
import 'features/cart/cart_screens.dart';
import 'features/home/home_screen.dart';
import 'features/menu/menu_screen.dart';
import 'features/pages/pages.dart';
import 'features/reservations/reservations_screen.dart';
import 'features/shell/app_shell.dart';
import 'state/auth_provider.dart';
import 'state/cart_provider.dart';
import 'state/store_providers.dart';

/// Root widget: wires providers, localization, themes and routing.
class MaisonDuGoutApp extends StatelessWidget {
  final LocalDatabase db;
  final SettingsProvider settings;

  const MaisonDuGoutApp({super.key, required this.db, required this.settings});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<SettingsProvider>.value(value: settings),
        ChangeNotifierProvider<AuthProvider>(create: (_) => AuthProvider(db)),
        ChangeNotifierProxyProvider<AuthProvider, FavoritesProvider>(
          create: (_) => FavoritesProvider(db),
          update: (_, auth, favorites) => (favorites ?? FavoritesProvider(db))..sync(),
        ),
        ChangeNotifierProvider<MenuProvider>(create: (_) => MenuProvider(db)),
        ChangeNotifierProvider<CartProvider>(create: (_) => CartProvider(db)),
        ChangeNotifierProvider<OrderProvider>(create: (_) => OrderProvider(db)),
        ChangeNotifierProvider<ReservationProvider>(create: (_) => ReservationProvider(db)),
        ChangeNotifierProvider<AdminProvider>(create: (_) => AdminProvider(db)),
      ],
      child: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return MaterialApp.router(
            title: 'Maison du Goût · Fine Dining Paris',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            locale: settings.locale,
            routerConfig: appRouter,
            scrollBehavior: const _AppScrollBehavior(),
          );
        },
      ),
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) => const BouncingScrollPhysics();
}

CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 320),
    reverseTransitionDuration: const Duration(milliseconds: 220),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.015), end: Offset.zero).animate(curved),
          child: child,
        ),
      );
    },
  );
}

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => const NotFoundScreen(),
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(path: '/', pageBuilder: (c, s) => _fadePage(s, const HomeScreen())),
        GoRoute(path: '/story', pageBuilder: (c, s) => _fadePage(s, const StoryScreen())),
        GoRoute(path: '/menu', pageBuilder: (c, s) => _fadePage(s, const MenuScreen())),
        GoRoute(path: '/order', pageBuilder: (c, s) => _fadePage(s, const MenuScreen(orderMode: true))),
        GoRoute(path: '/reservations', pageBuilder: (c, s) => _fadePage(s, const ReservationsScreen())),
        GoRoute(path: '/gallery', pageBuilder: (c, s) => _fadePage(s, const GalleryScreen())),
        GoRoute(path: '/chefs', pageBuilder: (c, s) => _fadePage(s, const ChefsScreen())),
        GoRoute(path: '/contact', pageBuilder: (c, s) => _fadePage(s, const ContactScreen())),
        GoRoute(path: '/faq', pageBuilder: (c, s) => _fadePage(s, const FaqScreen())),
        GoRoute(path: '/cart', pageBuilder: (c, s) => _fadePage(s, const CartScreen())),
        GoRoute(path: '/checkout', pageBuilder: (c, s) => _fadePage(s, const CheckoutScreen())),
        GoRoute(
          path: '/order-confirmation/:id',
          pageBuilder: (c, s) => _fadePage(s, OrderConfirmationScreen(orderId: s.pathParameters['id'] ?? '')),
        ),
        GoRoute(
          path: '/track/:id',
          pageBuilder: (c, s) => _fadePage(s, OrderTrackingScreen(orderId: s.pathParameters['id'] ?? '')),
        ),
        GoRoute(path: '/account', pageBuilder: (c, s) => _fadePage(s, const AccountScreen())),
        GoRoute(path: '/login', pageBuilder: (c, s) => _fadePage(s, const LoginScreen())),
        GoRoute(path: '/register', pageBuilder: (c, s) => _fadePage(s, const RegisterScreen())),
        GoRoute(path: '/forgot-password', pageBuilder: (c, s) => _fadePage(s, const ForgotPasswordScreen())),
      ],
    ),
    GoRoute(
      path: '/admin',
      pageBuilder: (c, s) => _fadePage(s, const AdminShellScreen()),
      routes: [
        GoRoute(
          path: ':section',
          pageBuilder: (c, s) {
            final key = s.pathParameters['section'] ?? '';
            final section = AdminSection.values.firstWhere(
              (e) => e.name == key,
              orElse: () => AdminSection.overview,
            );
            return _fadePage(s, AdminShellScreen(initialSection: section));
          },
        ),
      ],
    ),
  ],
);
