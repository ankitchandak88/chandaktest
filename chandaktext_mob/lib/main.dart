import 'dart:async';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/projects_screen.dart';

class DeepLinkTarget {
  final String projectId;
  final String? cardId;
  const DeepLinkTarget({required this.projectId, this.cardId});
}

void main() {
  runApp(const ChandakTextApp());
}

class ChandakTextApp extends StatefulWidget {
  const ChandakTextApp({super.key});

  @override
  State<ChandakTextApp> createState() => _ChandakTextAppState();
}

class _ChandakTextAppState extends State<ChandakTextApp> {
  late final AuthProvider _authProvider;
  final AppLinks _appLinks = AppLinks();
  final ValueNotifier<DeepLinkTarget?> _deepLinkNotifier = ValueNotifier(null);
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _authProvider.bootstrap();
    _initDeepLinks();
  }

  Future<void> _initDeepLinks() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) _handleUri(initialUri);
    } catch (_) {}
    _linkSub = _appLinks.uriLinkStream.listen(_handleUri, onError: (_) {});
  }

  void _handleUri(Uri uri) {
    // Supports:
    // - chandaktext://projects/{projectId}?card={cardId}
    // - https://chandaktest.chandakinfotech.com/projects/{projectId}?card={cardId}
    String? projectId;
    if (uri.scheme == 'chandaktext' && uri.host == 'projects' && uri.pathSegments.isNotEmpty) {
      projectId = uri.pathSegments.first;
    } else if (uri.pathSegments.length >= 2 && uri.pathSegments[0] == 'projects') {
      projectId = uri.pathSegments[1];
    }
    if (projectId == null || projectId.isEmpty) return;

    final cardId = uri.queryParameters['card'];
    _deepLinkNotifier.value = DeepLinkTarget(projectId: projectId, cardId: cardId);
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    _deepLinkNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _authProvider,
      child: MaterialApp(
        title: 'ChandakText',
        debugShowCheckedModeBanner: false,
        // 2026 Flagship Executive White & Warm Parchment theme
        // matching the desktop advocate brief workspace
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.light,
          scaffoldBackgroundColor: const Color(0xFFF8FAFC),
          colorScheme: const ColorScheme.light(
            primary: Color(0xFF1E3A8A),
            secondary: Color(0xFFD97706),
            surface: Colors.white,
            onSurface: Color(0xFF0F172A),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.white,
            foregroundColor: Color(0xFF0F172A),
            elevation: 0.5,
            centerTitle: false,
            titleTextStyle: TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
            iconTheme: IconThemeData(color: Color(0xFF334155)),
          ),
          cardTheme: CardThemeData(
            color: Colors.white,
            elevation: 0.5,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFF1E3A8A), width: 1.5),
            ),
          ),
          filledButtonTheme: FilledButtonThemeData(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A8A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
          ),
        ),
        home: Consumer<AuthProvider>(
          builder: (context, auth, _) {
            switch (auth.status) {
              case AuthStatus.unknown:
                return const Scaffold(body: Center(child: CircularProgressIndicator()));
              case AuthStatus.unauthenticated:
                return const LoginScreen();
              case AuthStatus.authenticated:
                return ProjectsScreen(deepLinkNotifier: _deepLinkNotifier);
            }
          },
        ),
      ),
    );
  }
}
