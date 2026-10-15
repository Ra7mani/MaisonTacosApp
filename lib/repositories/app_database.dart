import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/menu_models.dart';

class AppDatabase {
  static final AppDatabase instance = AppDatabase._internal();
  static Database? _database;

  AppDatabase._internal();

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (kIsWeb) {
      throw UnsupportedError('SQLite n\'est pas supporté sur le web');
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'maison_tacos_gabes.db');

    return openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
     

      await db.execute('''
        CREATE TABLE Commande_Boisson (
          commande_id INTEGER NOT NULL,
          boisson_id INTEGER NOT NULL,
          quantite INTEGER NOT NULL,
          PRIMARY KEY (commande_id, boisson_id)
        )
      ''');

      await db.insert('Boisson', {'nom': 'Eau 0.5L', 'prix': 1.0});
      await db.insert('Boisson', {'nom': 'Eau 1L', 'prix': 1.5});
      await db.insert('Boisson', {'nom': 'Boisson gazeuse', 'prix': 2.0});
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE Taille (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prix_base REAL NOT NULL,
        nb_galettes INTEGER NOT NULL,
        nb_viandes_inclus INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Viande (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        supplement REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Sauce (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        supplement REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Extra (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prix REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Boisson (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nom TEXT NOT NULL,
        prix REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Commande (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_heure TEXT NOT NULL,
        statut TEXT NOT NULL,
        telephone_client TEXT,
        prix_total REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE Taco (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        commande_id INTEGER NOT NULL,
        taille_id INTEGER NOT NULL,
        quantite INTEGER NOT NULL,
        prix_ligne REAL NOT NULL,
        FOREIGN KEY (commande_id) REFERENCES Commande (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Taco_Viande (
        taco_id INTEGER NOT NULL,
        viande_id INTEGER NOT NULL,
        PRIMARY KEY (taco_id, viande_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Taco_Sauce (
        taco_id INTEGER NOT NULL,
        sauce_id INTEGER NOT NULL,
        PRIMARY KEY (taco_id, sauce_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Taco_Extra (
        taco_id INTEGER NOT NULL,
        extra_id INTEGER NOT NULL,
        PRIMARY KEY (taco_id, extra_id)
      )
    ''');

    await db.execute('''
      CREATE TABLE Commande_Boisson (
        commande_id INTEGER NOT NULL,
        boisson_id INTEGER NOT NULL,
        quantite INTEGER NOT NULL,
        PRIMARY KEY (commande_id, boisson_id)
      )
    ''');

    await seedReferenceData(db);
  }

  Future<void> seedReferenceData(Database db) async {
    await db.insert('Taille', {
      'nom': 'M',
      'prix_base': 9.0,
      'nb_galettes': 1,
      'nb_viandes_inclus': 1,
    });
    await db.insert('Taille', {
      'nom': 'L',
      'prix_base': 11.0,
      'nb_galettes': 2,
      'nb_viandes_inclus': 2,
    });
    await db.insert('Taille', {
      'nom': 'XL',
      'prix_base': 14.0,
      'nb_galettes': 2,
      'nb_viandes_inclus': 3,
    });
    await db.insert('Taille', {
      'nom': 'XXL',
      'prix_base': 17.5,
      'nb_galettes': 3,
      'nb_viandes_inclus': 3,
    });

    await db.insert('Viande', {'nom': 'Escalope grillée', 'supplement': 0.0});
    await db.insert('Viande', {'nom': 'Escalope panée', 'supplement': 0.0});
    await db.insert('Viande', {'nom': 'Viande panée', 'supplement': 0.5});
    await db.insert('Viande', {'nom': 'Cordon bleu', 'supplement': 0.5});
    await db.insert('Viande', {'nom': 'Viande hachée', 'supplement': 1.0});

    await db.insert('Sauce', {'nom': 'Mayonnaise', 'supplement': 0.0});
    await db.insert('Sauce', {'nom': 'Sauce algérienne', 'supplement': 0.0});
    await db.insert('Sauce', {'nom': 'Sauce à l\'ail', 'supplement': 0.0});
    await db.insert('Sauce', {'nom': 'Harissa', 'supplement': 0.0});
    await db.insert('Sauce', {'nom': 'Sauce barbecue', 'supplement': 0.0});
    await db.insert('Sauce', {'nom': 'Ketchup', 'supplement': 0.0});

    await db.insert('Extra', {'nom': 'Mozzarella arbi', 'prix': 2.5});
    await db.insert('Extra', {'nom': 'Raclette', 'prix': 3.0});
    await db.insert('Extra', {'nom': 'Œuf', 'prix': 0.5});
    await db.insert('Extra', {'nom': 'Jambon', 'prix': 2.0});
    await db.insert('Extra', {'nom': 'Slices', 'prix': 0.7});
    await db.insert('Extra', {'nom': 'Slices', 'prix': 0.7});
    await db.insert('Extra', {'nom': 'Frites', 'prix': 2.0});

    await db.insert('Boisson', {'nom': 'Eau 0.5L', 'prix': 1.0});
    await db.insert('Boisson', {'nom': 'Eau 1L', 'prix': 1.5});
    await db.insert('Boisson', {'nom': 'Boisson gazeuse', 'prix': 2.0});

  }

  Future<List<SizeOption>> getSizes() async {
    final db = await database;
    final rows = await db.query('Taille', orderBy: 'id');
    return rows.map((row) => SizeOption.fromMap(row)).toList();
  }

  Future<List<MeatOption>> getMeats() async {
    final db = await database;
    final rows = await db.query('Viande', orderBy: 'id');
    return rows.map((row) => MeatOption.fromMap(row)).toList();
  }

  Future<List<SauceOption>> getSauces() async {
    final db = await database;
    final rows = await db.query('Sauce', orderBy: 'id');
    return rows.map((row) => SauceOption.fromMap(row)).toList();
  }

  Future<List<ExtraOption>> getExtras() async {
    final db = await database;
    final rows = await db.query('Extra', orderBy: 'id');
    return rows.map((row) => ExtraOption.fromMap(row)).toList();
  }

  Future<List<DrinkOption>> getDrinks() async {
    final db = await database;
    final rows = await db.query('Boisson', orderBy: 'id');
    return rows.map((row) => DrinkOption.fromMap(row)).toList();
  }

  Future<int> insertCommand({required String statut, String? telephoneClient, required double prixTotal}) async {
    final db = await database;
    return db.insert('Commande', {
      'date_heure': DateTime.now().toIso8601String(),
      'statut': statut,
      'telephone_client': telephoneClient,
      'prix_total': prixTotal,
    });
  }

  Future<int> insertTaco({required int commandId, required int sizeId, required int quantity, required double price}) async {
    final db = await database;
    return db.insert('Taco', {
      'commande_id': commandId,
      'taille_id': sizeId,
      'quantite': quantity,
      'prix_ligne': price,
    });
  }

  Future<void> insertTacoRelation({required int tacoId, required String table, required int itemId}) async {
    final db = await database;
    await db.insert(table, {'taco_id': tacoId, table == 'Taco_Viande' ? 'viande_id' : table == 'Taco_Sauce' ? 'sauce_id' : 'extra_id': itemId});
  }

  Future<void> insertDrinkRelation({required int commandId, required int drinkId, required int quantity}) async {
    final db = await database;
    await db.insert('Commande_Boisson', {
      'commande_id': commandId,
      'boisson_id': drinkId,
      'quantite': quantity,
    });
  }

  Future<void> updateCommandStatus({required int commandId, required String status}) async {
    final db = await database;
    await db.update('Commande', {'statut': status}, where: 'id = ?', whereArgs: [commandId]);
  }

  Future<List<CommandRecord>> getCommands({String? status}) async {
    final db = await database;
    final rows = await db.query(
      'Commande',
      where: status != null ? 'statut = ?' : null,
      whereArgs: status != null ? [status] : null,
      orderBy: 'date_heure DESC',
    );
    return rows.map((row) => CommandRecord.fromMap(row)).toList();
  }

  Future<List<CommandRecord>> getCommandsByStatuses(List<String> statuses) async {
    if (statuses.isEmpty) return [];
    final db = await database;
    final placeholders = List.filled(statuses.length, '?').join(', ');
    final rows = await db.query(
      'Commande',
      where: 'statut IN ($placeholders)',
      whereArgs: statuses,
      orderBy: 'date_heure DESC',
    );
    return rows.map((row) => CommandRecord.fromMap(row)).toList();
  }

  Future<List<CommandRecord>> getCommandsByDate(DateTime from, DateTime to) async {
    final db = await database;
    final rows = await db.query(
      'Commande',
      where: 'date_heure BETWEEN ? AND ?',
      whereArgs: [from.toIso8601String(), to.toIso8601String()],
      orderBy: 'date_heure DESC',
    );
    return rows.map((row) => CommandRecord.fromMap(row)).toList();
  }

  Future<OrderDetail> getOrderDetail(int commandId) async {
    final db = await database;
    final commandRows = await db.query(
      'Commande',
      where: 'id = ?',
      whereArgs: [commandId],
      limit: 1,
    );

    if (commandRows.isEmpty) {
      throw StateError('Commande introuvable');
    }

    final command = CommandRecord.fromMap(commandRows.first);
    final tacoRows = await db.query(
      'Taco',
      where: 'commande_id = ?',
      whereArgs: [commandId],
      orderBy: 'id',
    );

    final lines = <OrderDetailLine>[];
    for (final tacoRow in tacoRows) {
      final tacoId = tacoRow['id'] as int;
      final sizeRow = await db.query(
        'Taille',
        where: 'id = ?',
        whereArgs: [tacoRow['taille_id']],
        limit: 1,
      );
      final sizeName = sizeRow.isNotEmpty ? sizeRow.first['nom'] as String : 'Inconnu';
      final meatRows = await db.rawQuery(
        'SELECT v.nom FROM Taco_Viande tv JOIN Viande v ON v.id = tv.viande_id WHERE tv.taco_id = ?',
        [tacoId],
      );
      final sauceRows = await db.rawQuery(
        'SELECT s.nom FROM Taco_Sauce ts JOIN Sauce s ON s.id = ts.sauce_id WHERE ts.taco_id = ?',
        [tacoId],
      );
      final extraRows = await db.rawQuery(
        'SELECT e.nom FROM Taco_Extra te JOIN Extra e ON e.id = te.extra_id WHERE te.taco_id = ?',
        [tacoId],
      );

      lines.add(OrderDetailLine(
        tacoId: tacoId,
        sizeName: sizeName,
        quantity: (tacoRow['quantite'] as int),
        price: (tacoRow['prix_ligne'] as num).toDouble(),
        meats: meatRows.map((row) => row['nom'] as String).toList(),
        sauces: sauceRows.map((row) => row['nom'] as String).toList(),
        extras: extraRows.map((row) => row['nom'] as String).toList(),
      ));
    }

    final drinkRows = await db.rawQuery(
      'SELECT b.nom, cb.quantite FROM Commande_Boisson cb JOIN Boisson b ON b.id = cb.boisson_id WHERE cb.commande_id = ?',
      [commandId],
    );
    final drinks = drinkRows.map((row) => '${row['quantite']}x ${row['nom']}').toList();

    return OrderDetail(command: command, lines: lines, drinks: drinks);
  }

  Future<StatisticsSummary> getStatistics() async {
  final db = await database;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final weekStart = today.subtract(Duration(days: today.weekday - 1));
  final monthStart = DateTime(now.year, now.month, 1);

  // On exclut les commandes annulées de tous les comptes et revenus
  const excludeAnnulee = "statut != 'ANNULEE'";

  final commandsToday = Sqflite.firstIntValue(await db.rawQuery(
    'SELECT COUNT(*) FROM Commande WHERE $excludeAnnulee AND date_heure >= ? AND date_heure <= ?',
    [today.toIso8601String(), now.toIso8601String()],
  ));
  final commandsWeek = Sqflite.firstIntValue(await db.rawQuery(
    'SELECT COUNT(*) FROM Commande WHERE $excludeAnnulee AND date_heure >= ? AND date_heure <= ?',
    [weekStart.toIso8601String(), now.toIso8601String()],
  ));
  final commandsMonth = Sqflite.firstIntValue(await db.rawQuery(
    'SELECT COUNT(*) FROM Commande WHERE $excludeAnnulee AND date_heure >= ? AND date_heure <= ?',
    [monthStart.toIso8601String(), now.toIso8601String()],
  ));

  // Revenus (SUM prix_total) sur les mêmes périodes
  final revenueTodayRow = await db.rawQuery(
    'SELECT COALESCE(SUM(prix_total), 0) as revenue FROM Commande WHERE $excludeAnnulee AND date_heure >= ? AND date_heure <= ?',
    [today.toIso8601String(), now.toIso8601String()],
  );
  final revenueWeekRow = await db.rawQuery(
    'SELECT COALESCE(SUM(prix_total), 0) as revenue FROM Commande WHERE $excludeAnnulee AND date_heure >= ? AND date_heure <= ?',
    [weekStart.toIso8601String(), now.toIso8601String()],
  );
  final revenueMonthRow = await db.rawQuery(
    'SELECT COALESCE(SUM(prix_total), 0) as revenue FROM Commande WHERE $excludeAnnulee AND date_heure >= ? AND date_heure <= ?',
    [monthStart.toIso8601String(), now.toIso8601String()],
  );
  // Revenu d'hier (journée complète), pour calculer la tendance dans l'écran
  final revenueYesterdayRow = await db.rawQuery(
    'SELECT COALESCE(SUM(prix_total), 0) as revenue FROM Commande WHERE $excludeAnnulee AND date_heure >= ? AND date_heure < ?',
    [yesterday.toIso8601String(), today.toIso8601String()],
  );

  double revenueOf(List<Map<String, Object?>> rows) =>
      (rows.first['revenue'] as num?)?.toDouble() ?? 0.0;

  // Top 3 viandes — uniquement sur les commandes non annulées
  final meatRows = await db.rawQuery('''
    SELECT v.nom, COUNT(*) as count
    FROM Taco_Viande tv
    JOIN Viande v ON v.id = tv.viande_id
    JOIN Taco t ON t.id = tv.taco_id
    JOIN Commande c ON c.id = t.commande_id
    WHERE c.$excludeAnnulee
    GROUP BY tv.viande_id
    ORDER BY count DESC
    LIMIT 3
  ''');
  final topMeats = meatRows
      .map((row) => MapEntry(row['nom'] as String, row['count'] as int))
      .toList();

  // Top 3 extras — même logique
  final extraRows = await db.rawQuery('''
    SELECT e.nom, COUNT(*) as count
    FROM Taco_Extra te
    JOIN Extra e ON e.id = te.extra_id
    JOIN Taco t ON t.id = te.taco_id
    JOIN Commande c ON c.id = t.commande_id
    WHERE c.$excludeAnnulee
    GROUP BY te.extra_id
    ORDER BY count DESC
    LIMIT 3
  ''');
  final topExtras = extraRows
      .map((row) => MapEntry(row['nom'] as String, row['count'] as int))
      .toList();

  return StatisticsSummary(
    commandsToday: commandsToday ?? 0,
    commandsWeek: commandsWeek ?? 0,
    commandsMonth: commandsMonth ?? 0,
    revenueToday: revenueOf(revenueTodayRow),
    revenueWeek: revenueOf(revenueWeekRow),
    revenueMonth: revenueOf(revenueMonthRow),
    revenueYesterday: revenueOf(revenueYesterdayRow),
    topMeats: topMeats,
    topExtras: topExtras,
  );
}
}