import 'package:material_ui/material_ui.dart';

import 'router.dart';

class LotterySellerApp extends StatelessWidget {
  const LotterySellerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seedColor = Color(0xFF17324D);

    return MaterialApp.router(
      title: 'Seller Manager',
      debugShowCheckedModeBanner: false,
      locale: const Locale('en', 'GB'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en', 'GB')],
      theme: ThemeData(
        useMaterial3: true,
        colorScheme:
            ColorScheme.fromSeed(
              seedColor: seedColor,
              brightness: Brightness.light,
            ).copyWith(
              primary: seedColor,
              secondary: const Color(0xFF159A8A),
              surface: Colors.white,
            ),
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      routerConfig: appRouter,
    );
  }
}
