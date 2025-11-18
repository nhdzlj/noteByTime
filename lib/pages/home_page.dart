import 'package:flutter/material.dart';
import 'package:notebytime_app/models/purchase_item.dart';
import 'package:notebytime_app/providers/purchase_provider.dart';
import 'package:notebytime_app/widgets/purchase_card.dart';
import 'package:provider/provider.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  double _todayCost(List<PurchaseItem> items) {
    final now = DateTime.now();
    double sum = 0;
    for (final p in items) {
      final start = DateTime(
        p.purchaseDate.year,
        p.purchaseDate.month,
        p.purchaseDate.day,
      );
      final end = start.add(Duration(days: p.durationDays));
      if (!now.isBefore(start) && now.isBefore(end)) {
        sum += p.dailyCost;
      }
    }
    return sum;
  }

  double _avgDaily(List<PurchaseItem> items) {
    if (items.isEmpty) return 0;
    final sum = items.fold<double>(0, (v, e) => v + e.dailyCost);
    return sum / items.length;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('长期购买记录'),
        actions: [
          IconButton(
            icon: const Icon(Icons.show_chart),
            onPressed: () => Navigator.pushNamed(context, '/stats'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => Provider.of<PurchaseProvider>(
          context,
          listen: false,
        ).refreshRecent(),
        child: Consumer<PurchaseProvider>(
          builder: (context, prov, _) {
            final items = prov.purchases;
            final today = _todayCost(items);
            final avg = _avgDaily(items);
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '今日折算消费',
                          style: TextStyle(fontSize: 14, color: Colors.black54),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '¥${today.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '历史平均每日花费：¥${avg.toStringAsFixed(2)}',
                          style: const TextStyle(color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  '最近录入',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                if (items.isEmpty) ...[
                  const SizedBox(height: 40),
                  const Center(child: Text('暂无记录，点击右下角添加你的第一条购买。')),
                ] else
                  ...items.map((p) => PurchaseCard(item: p)),
                const SizedBox(height: 80),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add_a_photo),
        label: const Text('添加购买'),
        onPressed: () async {
          await Navigator.pushNamed(context, '/entry');
          // refresh after coming back
          Provider.of<PurchaseProvider>(context, listen: false).refreshRecent();
        },
      ),
    );
  }
}
