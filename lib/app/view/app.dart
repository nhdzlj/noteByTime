import 'package:flutter/material.dart';
import 'package:notebytime_app/l10n/l10n.dart';
import 'package:notebytime_app/pages/entry_page.dart';
import 'package:notebytime_app/pages/home_page.dart';
import 'package:notebytime_app/pages/stats_page.dart';
import 'package:notebytime_app/providers/purchase_provider.dart';
import 'package:provider/provider.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PurchaseProvider()..refreshRecent(),
      child: MaterialApp(
        title: '长期购买记录',
        theme: ThemeData(
          brightness: Brightness.light,
          primarySwatch: Colors.blueGrey,
          scaffoldBackgroundColor: const Color(0xFFF7F7F7),
          visualDensity: VisualDensity.adaptivePlatformDensity,
          useMaterial3: true,
        ),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        initialRoute: '/',
        routes: {
          '/': (_) => const HomePage(),
          '/entry': (_) => const EntryPage(),
          '/stats': (_) => const StatsPage(),
        },
      ),
    );
  }
}
