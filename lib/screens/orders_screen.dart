import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import 'order_detail_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (mounted) {
        context.read<OrderProvider>().refreshCommands();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Commandes en cours')),
      body: provider.commands.isEmpty
          ? const Center(
              child: Text(
                'Aucune commande en cours pour le moment.',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: provider.commands.length,
              itemBuilder: (context, index) {
                final command = provider.commands[index];
                final statusColor = switch (command.statut) {
                  'EN_ATTENTE' => Colors.amber,
                  'EN_PREPARATION' => Colors.orange,
                  'LIVREE' => Colors.green,
                  'ANNULEE' => Colors.red,
                  _ => Colors.deepOrange,
                };
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: InkWell(
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OrderDetailScreen(commandId: command.id))),
                    borderRadius: BorderRadius.circular(16),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(child: Text('Commande #${command.id}', style: const TextStyle(fontWeight: FontWeight.bold))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: statusColor.withOpacity(0.15), borderRadius: BorderRadius.circular(999)),
                                child: Text(_statusLabel(command.statut), style: TextStyle(color: statusColor, fontWeight: FontWeight.w600)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('${command.prixTotal.toStringAsFixed(3)} DT', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 4),
                          Text(command.dateHeure.toLocal().toString().split('.')[0]),
                          const SizedBox(height: 4),
                          Text(command.telephoneClient ?? 'Pas de téléphone'),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              SizedBox(
                                width: 140,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    await provider.updateOrderOutcome(command.id, 'ANNULEE');
                                  },
                                  child: const Text('Annuler'),
                                ),
                              ),
                              SizedBox(
                                width: 140,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    await provider.updateOrderOutcome(command.id, 'LIVREE');
                                  },
                                  child: const Text('Livrer'),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'LIVREE':
        return 'Livrée';
      case 'EN_PREPARATION':
        return 'En préparation';
      case 'ANNULEE':
        return 'Annulée';
      default:
        return 'En attente';
    }
  }
}
