import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/cases_provider.dart';
import '../../../../core/models/case_model.dart';
import 'report_case_screen.dart';
import 'case_detail_screen.dart';

class CasesScreen extends ConsumerWidget {
  const CasesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final casesState = ref.watch(casesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Case Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(casesProvider.notifier).loadCases(refresh: true);
            },
          ),
        ],
      ),
      body: casesState.isLoading && casesState.cases.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : casesState.error != null && casesState.cases.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${casesState.error}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          ref.read(casesProvider.notifier).loadCases(refresh: true);
                        },
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : casesState.cases.isEmpty
                  ? const Center(
                      child: Text('No cases reported yet.\nTap + to report a case.'),
                    )
                  : RefreshIndicator(
                      onRefresh: () async {
                        await ref.read(casesProvider.notifier).loadCases(refresh: true);
                      },
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16.0),
                        itemCount: casesState.cases.length + (casesState.hasMore ? 1 : 0),
                        itemBuilder: (context, index) {
                          if (index >= casesState.cases.length) {
                            // Load more indicator
                            ref.read(casesProvider.notifier).loadMore();
                            return const Center(
                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final caseReport = casesState.cases[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: _getStatusColor(caseReport.status).withOpacity(0.2),
                                child: Icon(
                                  Icons.report_problem,
                                  color: _getStatusColor(caseReport.status),
                                ),
                              ),
                              title: Text('Case ${caseReport.caseId}'),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    caseReport.livestockName ?? 'Livestock #${caseReport.livestockId}',
                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getStatusColor(caseReport.status),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          caseReport.status.name.toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: _getPriorityColor(caseReport.urgency),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Text(
                                          caseReport.urgency.name.toUpperCase(),
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                context.push('/cases/${caseReport.id}');
                              },
                            ),
                          );
                        },
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/cases/report');
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Color _getStatusColor(CaseStatus status) {
    switch (status) {
      case CaseStatus.pending:
        return Colors.blue;
      case CaseStatus.underReview:
        return Colors.orange;
      case CaseStatus.diagnosed:
        return Colors.purple;
      case CaseStatus.treated:
        return Colors.teal;
      case CaseStatus.resolved:
        return Colors.green;
      case CaseStatus.escalated:
        return Colors.red;
    }
  }

  Color _getPriorityColor(CaseUrgency urgency) {
    switch (urgency) {
      case CaseUrgency.low:
        return Colors.green;
      case CaseUrgency.medium:
        return Colors.orange;
      case CaseUrgency.high:
        return Colors.red;
      case CaseUrgency.urgent:
        return Colors.purple;
    }
  }
}

