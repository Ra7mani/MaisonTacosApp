import 'package:flutter/foundation.dart';
import '../models/menu_models.dart';
import '../repositories/app_database.dart';

class OrderProvider extends ChangeNotifier {
  final AppDatabase _database;
  static const List<String> _activeStatuses = ['EN_ATTENTE', 'EN_PREPARATION'];
  OrderProvider(this._database);

  List<SizeOption> _sizes = [];
  List<MeatOption> _meats = [];
  List<SauceOption> _sauces = [];
  List<ExtraOption> _extras = [];
  List<DrinkOption> _drinks = [];
  List<CommandRecord> _commands = [];
  final List<TacoDraft> _cart = [];

  List<SizeOption> get sizes => _sizes;
  List<MeatOption> get meats => _meats;
  List<SauceOption> get sauces => _sauces;
  List<ExtraOption> get extras => _extras;
  List<DrinkOption> get drinks => _drinks;
  List<CommandRecord> get commands => _commands;
  List<TacoDraft> get cart => _cart;

  SizeOption? _selectedSize;
  List<MeatOption> _selectedMeats = [];
  List<SauceOption> _selectedSauces = [];
  List<ExtraOption> _selectedExtras = [];
  DrinkOption? _selectedDrink;
  int _quantity = 1;

  SizeOption? get selectedSize => _selectedSize;
  List<MeatOption> get selectedMeats => _selectedMeats;
  List<SauceOption> get selectedSauces => _selectedSauces;
  List<ExtraOption> get selectedExtras => _selectedExtras;
  DrinkOption? get selectedDrink => _selectedDrink;
  int get quantity => _quantity;

  Future<void> loadData() async {
    _sizes = await _database.getSizes();
    _meats = await _database.getMeats();
    _sauces = await _database.getSauces();
    _extras = await _database.getExtras();
    _drinks = await _database.getDrinks();
    _commands = await _database.getCommandsByStatuses(_activeStatuses);
    notifyListeners();
  }

  void resetDraft() {
    _selectedSize = null;
    _selectedMeats = [];
    _selectedSauces = [];
    _selectedExtras = [];
    _selectedDrink = null;
    _quantity = 1;
    notifyListeners();
  }

  void setSize(SizeOption size) {
    _selectedSize = size;
    if (_selectedMeats.length > size.nbViandesInclus) {
      _selectedMeats = _selectedMeats.take(size.nbViandesInclus).toList();
    }
    notifyListeners();
  }

  void toggleMeat(MeatOption meat) {
    if (_selectedSize == null) return;
    if (_selectedMeats.contains(meat)) {
      _selectedMeats.remove(meat);
    } else if (_selectedMeats.length < _selectedSize!.nbViandesInclus) {
      _selectedMeats.add(meat);
    }
    notifyListeners();
  }

  void toggleSauce(SauceOption sauce) {
    if (_selectedSauces.contains(sauce)) {
      _selectedSauces.remove(sauce);
    } else {
      _selectedSauces.add(sauce);
    }
    notifyListeners();
  }

  void toggleExtra(ExtraOption extra) {
    if (_selectedExtras.contains(extra)) {
      _selectedExtras.remove(extra);
    } else {
      _selectedExtras.add(extra);
    }
    notifyListeners();
  }

  void setDrink(DrinkOption? drink) {
    _selectedDrink = drink;
    notifyListeners();
  }

  void setQuantity(int value) {
    _quantity = value;
    notifyListeners();
  }

  double get currentTacoPrice {
    if (_selectedSize == null) return 0;
    return TacoDraft.calculatePrice(
      size: _selectedSize!,
      meats: _selectedMeats,
      extras: _selectedExtras,
    );
  }

  bool get canAddToCart {
    return _selectedSize != null && _selectedMeats.isNotEmpty && _selectedSauces.isNotEmpty;
  }

  void addToCart() {
    if (!canAddToCart) return;
    _cart.add(TacoDraft(
      sizeId: _selectedSize!.id,
      meatIds: _selectedMeats.map((m) => m.id).toList(),
      sauceIds: _selectedSauces.map((s) => s.id).toList(),
      extraIds: _selectedExtras.map((e) => e.id).toList(),
      drinkId: _selectedDrink?.id,
      quantity: _quantity,
    ));
    resetDraft();
    notifyListeners();
  }

  double get cartTotal {
    return _cart.fold<double>(0.0, (sum, taco) {
      final size = _sizes.firstWhere((s) => s.id == taco.sizeId, orElse: () => _sizes.first);
      final meats = _meats.where((m) => taco.meatIds.contains(m.id)).toList();
      final extras = _extras.where((e) => taco.extraIds.contains(e.id)).toList();
      return sum + TacoDraft.calculatePrice(size: size, meats: meats, extras: extras) * taco.quantity;
    });
  }

  Future<void> validateOrder({String? telephone}) async {
    if (_cart.isEmpty) return;
    final commandId = await _database.insertCommand(
      statut: 'EN_ATTENTE',
      telephoneClient: telephone,
      prixTotal: cartTotal,
    );
    for (final taco in _cart) {
      final size = _sizes.firstWhere((s) => s.id == taco.sizeId, orElse: () => _sizes.first);
      final meats = _meats.where((m) => taco.meatIds.contains(m.id)).toList();
      final extras = _extras.where((e) => taco.extraIds.contains(e.id)).toList();
      final linePrice = TacoDraft.calculatePrice(size: size, meats: meats, extras: extras) * taco.quantity;
      final tacoId = await _database.insertTaco(
        commandId: commandId,
        sizeId: taco.sizeId,
        quantity: taco.quantity,
        price: linePrice,
      );
      for (final meatId in taco.meatIds) {
        await _database.insertTacoRelation(tacoId: tacoId, table: 'Taco_Viande', itemId: meatId);
      }
      for (final sauceId in taco.sauceIds) {
        await _database.insertTacoRelation(tacoId: tacoId, table: 'Taco_Sauce', itemId: sauceId);
      }
      for (final extraId in taco.extraIds) {
        await _database.insertTacoRelation(tacoId: tacoId, table: 'Taco_Extra', itemId: extraId);
      }
      if (taco.drinkId != null) {
        await _database.insertDrinkRelation(commandId: commandId, drinkId: taco.drinkId!, quantity: 1);
      }
    }
    _cart.clear();
    _commands = await _database.getCommandsByStatuses(_activeStatuses);
    notifyListeners();
  }

  Future<List<CommandRecord>> getActiveCommands() async {
    _commands = await _database.getCommandsByStatuses(_activeStatuses);
    notifyListeners();
    return _commands;
  }

  Future<void> refreshCommands() async {
    _commands = await _database.getCommandsByStatuses(_activeStatuses);
    notifyListeners();
  }

  Future<void> updateStatus(int commandId, String status) async {
    await _database.updateCommandStatus(commandId: commandId, status: status);
    await refreshCommands();
  }

  Future<void> updateOrderOutcome(int commandId, String status) async {
    await _database.updateCommandStatus(commandId: commandId, status: status);
    await refreshCommands();
  }

  Future<List<CommandRecord>> getHistory({DateTime? from, DateTime? to}) async {
    final allCommands = await _database.getCommands();
    final historicalStatuses = {'LIVREE', 'ANNULEE'};
    final filteredByStatus = allCommands.where((command) => historicalStatuses.contains(command.statut)).toList();

    if (from != null && to != null) {
      final start = DateTime(from.year, from.month, from.day);
      final end = DateTime(to.year, to.month, to.day, 23, 59, 59, 999);
      return filteredByStatus.where((command) => !command.dateHeure.isBefore(start) && !command.dateHeure.isAfter(end)).toList();
    }
    return filteredByStatus;
  }

  Future<OrderDetail> getOrderDetail(int commandId) async {
    return _database.getOrderDetail(commandId);
  }

  Future<StatisticsSummary> getStatistics() async {
    return _database.getStatistics();
  }
}
