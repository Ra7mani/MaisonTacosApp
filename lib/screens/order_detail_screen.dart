import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';

class OrderDetailScreen extends StatelessWidget {
  final int commandId;

  const OrderDetailScreen({super.key, required this.commandId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Commande #$commandId')),
      body: FutureBuilder(
        future: context.read<OrderProvider>().getOrderDetail(commandId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final detail = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Commande #${detail.command.id}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Statut : ${detail.command.statut}'),
                      Text('Téléphone : ${detail.command.telephoneClient ?? "Pas de téléphone"}'),
                      Text('Date : ${detail.command.dateHeure.toLocal().toString().split('.')[0]}'),
                      Text('Total : ${detail.command.prixTotal.toStringAsFixed(3)} DT', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Détails des tacos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ...detail.lines.map((line) => Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${line.quantity}x ${line.sizeName}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (line.meats.isNotEmpty) Text('Viandes : ${line.meats.join(', ')}'),
                          if (line.sauces.isNotEmpty) Text('Sauces : ${line.sauces.join(', ')}'),
                          if (line.extras.isNotEmpty) Text('Extras : ${line.extras.join(', ')}'),
                          Text('Prix ligne : ${line.price.toStringAsFixed(3)} DT'),
                        ],
                      ),
                    ),
                  )),
              if (detail.drinks.isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Boissons', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...detail.drinks.map((drink) => Card(child: ListTile(title: Text(drink)))),
              ],
            ],
          );
        },
      ),
    );
  }
}
