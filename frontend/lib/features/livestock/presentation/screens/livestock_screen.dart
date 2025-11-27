import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/livestock_provider.dart';
import '../../../../core/models/livestock_model.dart';
import 'add_livestock_screen.dart';
import 'livestock_detail_screen.dart';

class LivestockScreen extends ConsumerWidget {
  const LivestockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final livestockState = ref.watch(livestockProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Livestock'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(livestockProvider.notifier).loadLivestock(refresh: true);
            },
          ),
        ],
      ),
      body: livestockState.isLoading && livestockState.livestock.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : livestockState.error != null && livestockState.livestock.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${livestockState.error}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(livestockProvider.notifier).loadLivestock(refresh: true);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : livestockState.livestock.isEmpty
                  ? const Center(
                      child: Text('No livestock registered yet.\nTap + to add livestock.'),
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(livestockProvider.notifier).loadLivestock(refresh: true);
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: livestockState.livestock.length + (livestockState.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= livestockState.livestock.length) {
                            // Load more indicator
                            ref.read(livestockProvider.notifier).loadMore();
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final livestock = livestockState.livestock[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _getStatusColor(livestock.status).withOpacity(0.2),
                                child: Icon(
                                  Icons.pets,
                                  color: _getStatusColor(livestock.status),
                                ),
                              ),
                              title: Text(livestock.displayName),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${livestock.livestockType?.name ?? "Unknown"}${livestock.breed != null ? " • ${livestock.breed!.name}" : ""}',
                                  ),
                                  if (livestock.ageMonths != null)
                                    Text(
                                      'Age: ${livestock.ageMonths! ~/ 12} years ${livestock.ageMonths! % 12} months',
                                    ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getStatusColor(livestock.status),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      livestock.status.name.toUpperCase(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                context.push('/livestock/${livestock.id}');
                              },
                            ),
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/livestock/add');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _getStatusColor(LivestockStatus status) {
    switch (status) {
      case LivestockStatus.healthy:
        return Colors.green;
      case LivestockStatus.sick:
        return Colors.red;
      case LivestockStatus.pregnant:
        return Colors.purple;
      case LivestockStatus.inHeat:
        return Colors.orange;
      case LivestockStatus.deceased:
        return Colors.grey;
      case LivestockStatus.sold:
        return Colors.blue;
    }
  }
}

