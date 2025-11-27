import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Market'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              // TODO: Implement search
            },
          ),
        ],
      ),
      body: DefaultTabController(
        length: 3,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Vegetables'),
                Tab(text: 'Fruits'),
                Tab(text: 'Grains'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  // Vegetables Tab
                  GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      final vegetables = [
                        {'name': 'Tomatoes', 'price': '\$1.99/kg', 'image': '🍅'},
                        {'name': 'Potatoes', 'price': '\$0.79/kg', 'image': '🥔'},
                        {'name': 'Lettuce', 'price': '\$2.49/head', 'image': '🥬'},
                        {'name': 'Carrots', 'price': '\$1.59/kg', 'image': '🥕'},
                        {'name': 'Onions', 'price': '\$1.29/kg', 'image': '🧅'},
                        {'name': 'Bell Peppers', 'price': '\$3.99/kg', 'image': '🫑'},
                      ];
                      
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                ),
                                child: Center(
                                  child: Text(
                                    vegetables[index]['image']!,
                                    style: const TextStyle(fontSize: 48),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      vegetables[index]['name']!,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      vegetables[index]['price']!,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Fruits Tab
                  GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      final fruits = [
                        {'name': 'Bananas', 'price': '\$2.49/kg', 'image': '🍌'},
                        {'name': 'Apples', 'price': '\$3.99/kg', 'image': '🍎'},
                        {'name': 'Oranges', 'price': '\$2.79/kg', 'image': '🍊'},
                        {'name': 'Mangoes', 'price': '\$4.99/kg', 'image': '🥭'},
                        {'name': 'Avocados', 'price': '\$6.99/kg', 'image': '🥑'},
                        {'name': 'Pineapples', 'price': '\$3.49/each', 'image': '🍍'},
                      ];
                      
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                ),
                                child: Center(
                                  child: Text(
                                    fruits[index]['image']!,
                                    style: const TextStyle(fontSize: 48),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      fruits[index]['name']!,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      fruits[index]['price']!,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  // Grains Tab
                  GridView.builder(
                    padding: const EdgeInsets.all(16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.85,
                    ),
                    itemCount: 6,
                    itemBuilder: (context, index) {
                      final grains = [
                        {'name': 'Rice', 'price': '\$1.99/kg', 'image': '🍚'},
                        {'name': 'Wheat', 'price': '\$1.49/kg', 'image': '🌾'},
                        {'name': 'Corn', 'price': '\$1.79/kg', 'image': '🌽'},
                        {'name': 'Beans', 'price': '\$2.99/kg', 'image': '🫘'},
                        {'name': 'Sorghum', 'price': '\$1.69/kg', 'image': '🌾'},
                        {'name': 'Millet', 'price': '\$2.49/kg', 'image': '🌾'},
                      ];
                      
                      return Card(
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Container(
                                width: double.infinity,
                                decoration: BoxDecoration(
                                  color: Colors.grey[100],
                                ),
                                child: Center(
                                  child: Text(
                                    grains[index]['image']!,
                                    style: const TextStyle(fontSize: 48),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      grains[index]['name']!,
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      grains[index]['price']!,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: Theme.of(context).colorScheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Create market listing
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData _getItemIcon(String item) {
    if (item.toLowerCase().contains('cattle')) return Icons.pets;
    if (item.toLowerCase().contains('goat') || item.toLowerCase().contains('sheep')) return Icons.pets;
    if (item.toLowerCase().contains('chicken')) return Icons.egg_alt;
    if (item.toLowerCase().contains('feed')) return Icons.grass;
    if (item.toLowerCase().contains('milk')) return Icons.local_drink;
    if (item.toLowerCase().contains('egg')) return Icons.egg;
    return Icons.store;
  }
}
