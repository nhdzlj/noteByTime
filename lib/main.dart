import 'package:flutter/material.dart';
import 'package:notebytime_app/pages/entry_page.dart';
import 'package:notebytime_app/pages/home_page.dart';
import 'package:notebytime_app/pages/stats_page.dart';
import 'package:notebytime_app/providers/purchase_provider.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const LongTermApp());
}

class LongTermApp extends StatelessWidget {
  const LongTermApp({super.key});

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
        ),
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
