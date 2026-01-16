import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uni_links/uni_links.dart';

import 'auth_service.dart';
import 'screens/auth_screen.dart';
import 'screens/home_screen.dart';
import 'widgets/error_bottom_sheet.dart';

void main() {
  runApp(const AppRoot());
}

class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  final AuthService _authService = AuthService();
  final GlobalKey<NavigatorState> _rootNavigatorKey =
      GlobalKey<NavigatorState>();
  late final GoRouter _router;
  StreamSubscription<Uri?>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    _router = GoRouter(
      navigatorKey: _rootNavigatorKey,
      initialLocation: '/auth',
      routes: [
        GoRoute(
          path: '/auth',
          builder: (context, state) => AuthScreen(authService: _authService),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const HomeScreen(),
        ),
      ],
    );

    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    try {
      final initialUri = await getInitialUri();
      if (initialUri != null) {
        await _handleDeepLink(initialUri);
      }
    } on FormatException {
      // Ignore malformed initial URIs.
    }

    _linkSubscription = uriLinkStream.listen(
      (uri) {
        if (uri != null) {
          _handleDeepLink(uri);
        }
      },
      onError: (_) {},
    );
  }

  Future<void> _handleDeepLink(Uri uri) async {
    if (uri.scheme != 'testapp' || uri.host != 'auth') {
      return;
    }

    final jwt = uri.queryParameters['jwt'] ?? '';
    final isValid = await _authService.loginViaDeeplink(jwt: jwt);

    if (isValid) {
      _router.go('/home');
      return;
    }

    _router.go('/auth');
    _showErrorSheetAfterFrame('Credenciais do link inválidas.');
  }

  void _showErrorSheetAfterFrame(String message) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final context = _rootNavigatorKey.currentContext;
      if (context == null) {
        return;
      }
      showErrorBottomSheet(context, message);
    });
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Deeplink Test',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      routerConfig: _router,
    );
  }
}
