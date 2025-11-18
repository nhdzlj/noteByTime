import 'package:flutter/foundation.dart';
import 'package:notebytime_app/models/purchase_item.dart';
import 'package:notebytime_app/services/db_service.dart';

class PurchaseProvider extends ChangeNotifier {
  final DbService _db = DbService();
  List<PurchaseItem> purchases = [];

  Future<void> loadAll() async {
    purchases = await _db.fetchAll();
    notifyListeners();
  }

  Future<void> refreshRecent() async {
    purchases = await _db.fetchRecent(20);
    notifyListeners();
  }

  Future<void> addPurchase(PurchaseItem p) async {
    await _db.insertPurchase(p);
    await refreshRecent();
  }

  Future<String> exportCsv() async {
    return _db.exportCsv();
  }
}
