import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider.dart';
import 'cart_screen.dart';

class TacoConfigScreen extends StatelessWidget {
  const TacoConfigScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<OrderProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Configuration des tacos')),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _SectionTitle('1. Taille'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.sizes.map((size) {
                    final selected = provider.selectedSize?.id == size.id;
                    return ChoiceChip(
                      label: Text('${size.nom} - ${size.prixBase.toStringAsFixed(3)} DT'),
                      selected: selected,
                      onSelected: (_) => provider.setSize(size),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                _SectionTitle('2. Viande (max ${provider.selectedSize?.nbViandesInclus ?? 0})'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.meats.map((meat) {
                    final selected = provider.selectedMeats.contains(meat);
                    return FilterChip(
                      label: Text('${meat.nom} +${meat.supplement.toStringAsFixed(3)} DT'),
                      selected: selected,
                      onSelected: (_) => provider.toggleMeat(meat),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                _SectionTitle('3. Sauce'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.sauces.map((sauce) {
                    final selected = provider.selectedSauces.contains(sauce);
                    return FilterChip(
                      label: Text(sauce.nom),
                      selected: selected,
                      onSelected: (_) => provider.toggleSauce(sauce),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                _SectionTitle('4. Extras'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.extras.map((extra) {
                    final selected = provider.selectedExtras.contains(extra);
                    return FilterChip(
                      label: Text('${extra.nom} +${extra.prix.toStringAsFixed(3)} DT'),
                      selected: selected,
                      onSelected: (_) => provider.toggleExtra(extra),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                _SectionTitle('5. Boisson'),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: provider.drinks.map((drink) {
                    return ChoiceChip(
                      label: Text('${drink.nom} - ${drink.prix.toStringAsFixed(3)} DT'),
                      selected: provider.selectedDrink?.id == drink.id,
                      onSelected: (_) => provider.setDrink(drink),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, -4),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Prix des tacos : ${provider.currentTacoPrice.toStringAsFixed(3)} DT',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: provider.canAddToCart
                          ? () {
                              provider.addToCart();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(builder: (_) => const CartScreen()),
                              );
                            }
                          : null,
                      child: Text(
                        'Ajouter au panier - ${provider.currentTacoPrice.toStringAsFixed(3)} DT',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
    );
  }
}