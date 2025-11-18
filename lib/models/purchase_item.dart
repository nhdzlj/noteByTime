import 'package:flutter/foundation.dart';

class PurchaseItem {
  PurchaseItem({
    required this.name,
    required this.price,
    required this.purchaseDate,
    required this.durationDays,
    required this.category,
    this.id,
    this.imagePath,
    double? dailyCost,
    DateTime? createdAt,
  }) : dailyCost = dailyCost ?? (price / (durationDays > 0 ? durationDays : 1)),
       createdAt = createdAt ?? DateTime.now();

  factory PurchaseItem.fromMap(Map<String, dynamic> m) => PurchaseItem(
    id: m['id'] as int?,
    name: m['name'] as String? ?? '',
    price: (m['price'] as num).toDouble(),
    purchaseDate: DateTime.fromMillisecondsSinceEpoch(
      m['purchase_date'] as int,
    ),
    durationDays: m['duration_days'] as int,
    category: m['category'] as String? ?? 'Other',
    imagePath: m['image_path'] as String?,
    dailyCost: (m['daily_cost'] as num?)?.toDouble(),
    createdAt: DateTime.fromMillisecondsSinceEpoch(m['created_at'] as int),
  );
  final int? id;
  final String name;
  final double price;
  final DateTime purchaseDate;
  final int durationDays; // 使用周期（天）
  final String category;
  final String? imagePath;
  final double dailyCost;
  final DateTime createdAt;

  PurchaseItem copyWith({
    int? id,
    String? name,
    double? price,
    DateTime? purchaseDate,
    int? durationDays,
    String? category,
    String? imagePath,
  }) {
    return PurchaseItem(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      durationDays: durationDays ?? this.durationDays,
      category: category ?? this.category,
      imagePath: imagePath ?? this.imagePath,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'price': price,
    'purchase_date': purchaseDate.millisecondsSinceEpoch,
    'duration_days': durationDays,
    'category': category,
    'image_path': imagePath,
    'daily_cost': dailyCost,
    'created_at': createdAt.millisecondsSinceEpoch,
  };
}
