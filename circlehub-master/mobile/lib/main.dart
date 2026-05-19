import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'src/core/router/app_router.dart';
import 'src/core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables from .env asset.
  await dotenv.load(fileName: '.env');

  // Lock to portrait mode (change as needed).
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  runApp(
    // ProviderScope is the root of the Riverpod dependency tree.
    const ProviderScope(child: CircleHubApp()),
  );
}

class CircleHubApp extends ConsumerWidget {
  const CircleHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'CircleHub',
      debugShowCheckedModeBanner: false,

      // ─── Theming ───────────────────────────────────────────────────────
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      // ─── Routing ───────────────────────────────────────────────────────
      routerConfig: router,
    );
  }
}
