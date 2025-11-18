import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:notebytime_app/models/purchase_item.dart';
import 'package:notebytime_app/providers/purchase_provider.dart';
import 'package:provider/provider.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({super.key});

  List<FlSpot> _buildLineData(List<PurchaseItem> items) {
    final now = DateTime.now();
    // last 30 days
    final spots = <FlSpot>[];
    for (var i = 29; i >= 0; i--) {
      final d = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: i));
      double sum = 0;
      for (final p in items) {
        final start = DateTime(
          p.purchaseDate.year,
          p.purchaseDate.month,
          p.purchaseDate.day,
        );
        final end = start.add(Duration(days: p.durationDays));
        if (!d.isBefore(start) && d.isBefore(end)) sum += p.dailyCost;
      }
      spots.add(FlSpot((29 - i).toDouble(), sum));
    }
    return spots;
  }

  Map<String, double> _categoryShare(List<PurchaseItem> items) {
    final m = <String, double>{};
    for (final p in items) {
      m[p.category] = (m[p.category] ?? 0) + p.price;
    }
    return m;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('统计')),
      body: Consumer<PurchaseProvider>(
        builder: (context, prov, _) {
          final items = prov.purchases;
          final spots = _buildLineData(items);
          final shares = _categoryShare(items);
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                '近 30 天折算每日消费趋势',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(show: false),
                    titlesData: FlTitlesData(show: false),
                    borderData: FlBorderData(show: false),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: Colors.blueAccent,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                '各类物品金额占比',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: shares.entries.map((e) {
                      final value = e.value;
                      return PieChartSectionData(
                        value: value,
                        title: e.key,
                        radius: 60,
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
