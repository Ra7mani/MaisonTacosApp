import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  late Future<dynamic> _statsFuture;

  @override
  void initState() {
    super.initState();
    // On garde une seule Future stockée dans le State, pas recréée à chaque build
    _statsFuture = context.read<OrderProvider>().getStatistics();
  }

  String _formatPrice(double value) => '${value.toStringAsFixed(3)} DT';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: FutureBuilder(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final stats = snapshot.data!;

          // Panier moyen du jour (protégé contre la division par zéro)
          final double avgBasketToday = stats.commandsToday > 0
              ? stats.revenueToday / stats.commandsToday
              : 0;

          // Tendance vs hier (protégée contre la division par zéro)
          final double trendPercent = stats.revenueYesterday > 0
              ? ((stats.revenueToday - stats.revenueYesterday) /
                      stats.revenueYesterday) *
                  100
              : 0;
          final bool isTrendUp = trendPercent >= 0;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _statsFuture = context.read<OrderProvider>().getStatistics();
              });
              await _statsFuture;
            },
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Résumé du jour',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    _TrendBadge(percent: trendPercent, isUp: isTrendUp),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _StatTile(
                      label: 'Aujourd\'hui',
                      value: stats.commandsToday.toString(),
                      revenue: stats.revenueToday,
                    ),
                    _StatTile(
                      label: 'Cette semaine',
                      value: stats.commandsWeek.toString(),
                      revenue: stats.revenueWeek,
                    ),
                    _StatTile(
                      label: 'Ce mois',
                      value: stats.commandsMonth.toString(),
                      revenue: stats.revenueMonth,
                    ),
                    _StatTile(
                      label: 'Panier moyen',
                      value: _formatPrice(avgBasketToday),
                      revenue: null,
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('Top 3 viandes',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (stats.topMeats.isEmpty)
                  const _EmptyStateCard(text: 'Pas encore de données')
                else
                  ...stats.topMeats.asMap().entries.map(
                        (e) => _RankedTile(
                          rank: e.key + 1,
                          label: e.value.key,
                          count: e.value.value,
                        ),
                      ),
                const SizedBox(height: 24),
                const Text('Top 3 suppléments',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                if (stats.topExtras.isEmpty)
                  const _EmptyStateCard(text: 'Pas encore de données')
                else
                  ...stats.topExtras.asMap().entries.map(
                        (e) => _RankedTile(
                          rank: e.key + 1,
                          label: e.value.key,
                          count: e.value.value,
                        ),
                      ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final double? revenue;

  const _StatTile({required this.label, required this.value, this.revenue});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Card(
        color: Colors.orange.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
              const SizedBox(height: 8),
              Text(value,
                  style:
                      const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              if (revenue != null) ...[
                const SizedBox(height: 4),
                Text(
                  '${revenue!.toStringAsFixed(3)} DT',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.orange.shade800,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TrendBadge extends StatelessWidget {
  final double percent;
  final bool isUp;

  const _TrendBadge({required this.percent, required this.isUp});

  @override
  Widget build(BuildContext context) {
    final color = isUp ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isUp ? Icons.arrow_upward : Icons.arrow_downward,
              size: 14, color: color),
          const SizedBox(width: 4),
          Text('${percent.abs().toStringAsFixed(0)}%',
              style: TextStyle(
                  color: color, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }
}

class _RankedTile extends StatelessWidget {
  final int rank;
  final String label;
  final int count;

  const _RankedTile(
      {required this.rank, required this.label, required this.count});

  static const _medals = ['🥇', '🥈', '🥉'];

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: Colors.orange.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Text(
          rank <= 3 ? _medals[rank - 1] : '$rank',
          style: const TextStyle(fontSize: 20),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        trailing: Text('$count fois',
            style: TextStyle(color: Colors.orange.shade800, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final String text;
  const _EmptyStateCard({required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.orange.shade50,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(text, style: const TextStyle(color: Colors.black54)),
      ),
    );
  }
}