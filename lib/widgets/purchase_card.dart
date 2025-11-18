import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:io';
import 'package:notebytime_app/models/purchase_item.dart';

class PurchaseCard extends StatelessWidget {
  const PurchaseCard({required this.item, super.key});
  final PurchaseItem item;

  @override
  Widget build(BuildContext context) {
    final df = DateFormat('yyyy-MM-dd');
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: ListTile(
        leading: item.imagePath != null
            ? Image.file(
                File(item.imagePath!),
                width: 56,
                height: 56,
                fit: BoxFit.cover,
              )
            : const Icon(Icons.receipt),
        title: Text(item.name),
        subtitle: Text('${df.format(item.purchaseDate)} • ${item.category}'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '¥${item.price.toStringAsFixed(2)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              '每日 ¥${item.dailyCost.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
