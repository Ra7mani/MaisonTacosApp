import 'package:flutter_test/flutter_test.dart';
import 'package:maisontacos/providers/order_provider.dart';
import 'package:maisontacos/repositories/app_database.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    final dbPath = join(await getDatabasesPath(), 'maison_tacos_gabes.db');
    await deleteDatabase(dbPath);
  });

  test('validated orders move to history when completed or canceled', () async {
    final provider = OrderProvider(AppDatabase.instance);
    await provider.loadData();

    final size = provider.sizes.first;
    final meat = provider.meats.first;
    final sauce = provider.sauces.first;

    provider.setSize(size);
    provider.toggleMeat(meat);
    provider.toggleSauce(sauce);
    provider.addToCart();

    await provider.validateOrder();

    expect(provider.commands, hasLength(1));
    expect(provider.commands.first.statut, 'EN_ATTENTE');

    await provider.updateOrderOutcome(provider.commands.first.id, 'LIVREE');

    final activeCommands = await provider.getActiveCommands();
    expect(activeCommands, isEmpty);

    final history = await provider.getHistory();
    expect(history, hasLength(1));
    expect(history.first.statut, 'LIVREE');
  });
}
