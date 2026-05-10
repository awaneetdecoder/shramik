import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'utils/app_constants.dart';
import 'utils/app_router.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock app to portrait mode — makes sense for a mobile marketplace app
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Status bar: transparent (app draws behind it)
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  // ProviderScope: wraps the whole app so Riverpod state is accessible everywhere
  runApp(const ProviderScope(child: ShramikLinkApp()));
}

class ShramikLinkApp extends ConsumerWidget {
  const ShramikLinkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the router — it handles auth-based redirects automatically
    final router = ref.watch(appRouter);

    return MaterialApp.router(
      title: AppConstants.appName,
      theme: buildAppTheme(), // Our custom dark teal theme
      routerConfig: router,
      debugShowCheckedModeBanner: false, // Hide 'debug' banner
    );
  }
}
