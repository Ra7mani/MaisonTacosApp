class SizeOption {
  final int id;
  final String nom;
  final double prixBase;
  final int nbGalettes;
  final int nbViandesInclus;

  const SizeOption({
    required this.id,
    required this.nom,
    required this.prixBase,
    required this.nbGalettes,
    required this.nbViandesInclus,
  });

  factory SizeOption.fromMap(Map<String, dynamic> map) {
    return SizeOption(
      id: map['id'] as int,
      nom: map['nom'] as String,
      prixBase: (map['prix_base'] as num).toDouble(),
      nbGalettes: map['nb_galettes'] as int,
      nbViandesInclus: map['nb_viandes_inclus'] as int,
    );
  }
}

class MeatOption {
  final int id;
  final String nom;
  final double supplement;

  const MeatOption({
    required this.id,
    required this.nom,
    required this.supplement,
  });

  factory MeatOption.fromMap(Map<String, dynamic> map) {
    return MeatOption(
      id: map['id'] as int,
      nom: map['nom'] as String,
      supplement: (map['supplement'] as num).toDouble(),
    );
  }
}

class SauceOption {
  final int id;
  final String nom;
  final double supplement;

  const SauceOption({
    required this.id,
    required this.nom,
    required this.supplement,
  });

  factory SauceOption.fromMap(Map<String, dynamic> map) {
    return SauceOption(
      id: map['id'] as int,
      nom: map['nom'] as String,
      supplement: (map['supplement'] as num).toDouble(),
    );
  }
}

class ExtraOption {
  final int id;
  final String nom;
  final double prix;

  const ExtraOption({
    required this.id,
    required this.nom,
    required this.prix,
  });

  factory ExtraOption.fromMap(Map<String, dynamic> map) {
    return ExtraOption(
      id: map['id'] as int,
      nom: map['nom'] as String,
      prix: (map['prix'] as num).toDouble(),
    );
  }
}

class DrinkOption {
  final int id;
  final String nom;
  final double prix;

  const DrinkOption({
    required this.id,
    required this.nom,
    required this.prix,
  });

  factory DrinkOption.fromMap(Map<String, dynamic> map) {
    return DrinkOption(
      id: map['id'] as int,
      nom: map['nom'] as String,
      prix: (map['prix'] as num).toDouble(),
    );
  }
}

class TacoDraft {
  final int? id;
  final int sizeId;
  final List<int> meatIds;
  final List<int> sauceIds;
  final List<int> extraIds;
  final int? drinkId;
  final int quantity;

  const TacoDraft({
    this.id,
    required this.sizeId,
    required this.meatIds,
    required this.sauceIds,
    required this.extraIds,
    this.drinkId,
    this.quantity = 1,
  });

  static double calculatePrice({
    required SizeOption size,
    required List<MeatOption> meats,
    required List<ExtraOption> extras,
  }) {
    final meatSupplement = meats.fold<double>(0.0, (sum, meat) => sum + meat.supplement);
    final extraPrice = extras.fold<double>(0.0, (sum, extra) => sum + extra.prix);
    return size.prixBase + meatSupplement + extraPrice;
  }
}

class OrderDetailLine {
  final int tacoId;
  final String sizeName;
  final int quantity;
  final double price;
  final List<String> meats;
  final List<String> sauces;
  final List<String> extras;

  const OrderDetailLine({
    required this.tacoId,
    required this.sizeName,
    required this.quantity,
    required this.price,
    required this.meats,
    required this.sauces,
    required this.extras,
  });
}

class OrderDetail {
  final CommandRecord command;
  final List<OrderDetailLine> lines;
  final List<String> drinks;

  const OrderDetail({
    required this.command,
    required this.lines,
    required this.drinks,
  });
}

class CommandRecord {
  final int id;
  final DateTime dateHeure;
  final String statut;
  final String? telephoneClient;
  final double prixTotal;

  const CommandRecord({
    required this.id,
    required this.dateHeure,
    required this.statut,
    this.telephoneClient,
    required this.prixTotal,
  });

  factory CommandRecord.fromMap(Map<String, dynamic> map) {
    return CommandRecord(
      id: map['id'] as int,
      dateHeure: DateTime.parse(map['date_heure'] as String),
      statut: map['statut'] as String,
      telephoneClient: map['telephone_client'] as String?,
      prixTotal: (map['prix_total'] as num).toDouble(),
    );
  }
}

class OrderSummary {
  final int id;
  final DateTime dateHeure;
  final String statut;
  final String? telephoneClient;
  final double prixTotal;
  final int tacoCount;

  const OrderSummary({
    required this.id,
    required this.dateHeure,
    required this.statut,
    required this.telephoneClient,
    required this.prixTotal,
    required this.tacoCount,
  });
}

class StatisticsSummary {
  final int commandsToday;
  final int commandsWeek;
  final int commandsMonth;
  final double revenueToday;
  final double revenueWeek;
  final double revenueMonth;
  final double revenueYesterday;
  final List<MapEntry<String, int>> topMeats;
  final List<MapEntry<String, int>> topExtras;

  StatisticsSummary({
    required this.commandsToday,
    required this.commandsWeek,
    required this.commandsMonth,
    required this.revenueToday,
    required this.revenueWeek,
    required this.revenueMonth,
    required this.revenueYesterday,
    required this.topMeats,
    required this.topExtras,
  });
}