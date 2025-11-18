import 'dart:io';
import 'package:notebytime_app/models/purchase_item.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DbService {
  factory DbService() => _instance;
  DbService._internal() {
    // 初始化 FFI 用于桌面平台
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }
  static final DbService _instance = DbService._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await init();
    return _db!;
  }

  Future<Database> init() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'longterm_purchases.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE purchases (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            price REAL,
            purchase_date INTEGER,
            duration_days INTEGER,
            category TEXT,
            image_path TEXT,
            daily_cost REAL,
            created_at INTEGER
          )
        ''');
      },
    );
  }

  Future<int> insertPurchase(PurchaseItem p) async {
    final database = await db;
    return database.insert('purchases', p.toMap());
  }

  Future<List<PurchaseItem>> fetchAll() async {
    final database = await db;
    final res = await database.query(
      'purchases',
      orderBy: 'purchase_date DESC',
    );
    return res.map(PurchaseItem.fromMap).toList();
  }

  Future<List<PurchaseItem>> fetchRecent(int limit) async {
    final database = await db;
    final res = await database.query(
      'purchases',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return res.map(PurchaseItem.fromMap).toList();
  }

  Future<List<PurchaseItem>> fetchByRange(DateTime from, DateTime to) async {
    final database = await db;
    final res = await database.query(
      'purchases',
      where: 'purchase_date BETWEEN ? AND ?',
      whereArgs: [from.millisecondsSinceEpoch, to.millisecondsSinceEpoch],
      orderBy: 'purchase_date DESC',
    );
    return res.map(PurchaseItem.fromMap).toList();
  }

  Future<String> exportCsv() async {
    final items = await fetchAll();
    final buffer = StringBuffer();
    buffer.writeln(
      'id,name,price,purchase_date,duration_days,category,daily_cost',
    );
    for (final p in items) {
      buffer.writeln(
        '${p.id},"${p.name}",${p.price},${p.purchaseDate.toIso8601String()},${p.durationDays},${p.category},${p.dailyCost}',
      );
    }
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/purchases_export_${DateTime.now().millisecondsSinceEpoch}.csv',
    );
    await file.writeAsString(buffer.toString());
    return file.path;
  }
}
