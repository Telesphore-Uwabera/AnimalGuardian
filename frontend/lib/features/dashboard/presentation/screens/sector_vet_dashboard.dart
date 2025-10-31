import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/user_model.dart';
import '../../../core/providers/auth_provider.dart';

class SectorVetDashboard extends ConsumerWidget {
  const SectorVetDashboard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;

    return Scaffold(
      appBar: AppBar(
        title: Text('Sector Vet Dashboard'),
        subtitle: Text('${user?.district ?? 'Nyagatare'} District'),
        actions: [
          IconButton(
            icon: const Icon(Icons.analytics),
            onPressed: () {
              // TODO: Navigate to analytics
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () {
              // TODO: Navigate to notifications
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Statistics Overview
            Text(
              'District Overview',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _StatCard(
                  title: 'Total Cases',
                  value: '47',
                  icon: Icons.assessment,
                  color: Colors.blue,
                  subtitle: '+12 this week',
                ),
                _StatCard(
                  title: 'Pending Assignment',
                  value: '8',
                  icon: Icons.pending_actions,
                  color: Colors.orange,
                  subtitle: 'Need attention',
                ),
                _StatCard(
                  title: 'Active Local Vets',
                  value: '15',
                  icon: Icons.local_hospital,
                  color: Colors.green,
                  subtitle: 'Available',
                ),
                _StatCard(
                  title: 'Resolved Cases',
                  value: '32',
                  icon: Icons.check_circle,
                  color: Colors.purple,
                  subtitle: 'This month',
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Pending Cases for Assignment
            Text(
              'Cases Needing Assignment',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 4,
                itemBuilder: (context, index) {
                  final priorities = ['High', 'Medium', 'High', 'Low'];
                  final locations = ['Karangazi', 'Nyagatare Center', 'Rukomo', 'Matimba'];
                  
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getPriorityColor(priorities[index]),
                      child: Text(
                        '${1001 + index}',
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    title: Text('Case #${1001 + index} - Cattle Disease'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Location: ${locations[index]}'),
                        Text('Reported: ${['2h ago', '4h ago', '1d ago', '2d ago'][index]}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getPriorityColor(priorities[index]),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            priorities[index],
                            style: const TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          icon: const Icon(Icons.assignment_ind),
                          onPressed: () => _showAssignmentDialog(context, index + 1001),
                        ),
                      ],
                    ),
                    onTap: () {
                      // TODO: Navigate to case detail
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            
            // Quick Actions
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1.0,
              children: [
                _ActionButton(
                  icon: Icons.assignment,
                  label: 'View All Cases',
                  onPressed: () => context.push('/cases'),
                ),
                _ActionButton(
                  icon: Icons.people,
                  label: 'Manage Vets',
                  onPressed: () {
                    // TODO: Navigate to vet management
                  },
                ),
                _ActionButton(
                  icon: Icons.analytics,
                  label: 'Reports',
                  onPressed: () {
                    // TODO: Navigate to reports
                  },
                ),
                _ActionButton(
                  icon: Icons.notifications_active,
                  label: 'Send Alert',
                  onPressed: () => _showAlertDialog(context),
                ),
                _ActionButton(
                  icon: Icons.map,
                  label: 'Disease Map',
                  onPressed: () {
                    // TODO: Navigate to disease mapping
                  },
                ),
                _ActionButton(
                  icon: Icons.school,
                  label: 'Training',
                  onPressed: () => context.push('/community'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Medium':
        return Colors.orange;
      case 'Low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void _showAssignmentDialog(BuildContext context, int caseId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Assign Case #$caseId'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Select a local veterinarian to assign this case:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(
                labelText: 'Local Veterinarian',
                border: OutlineInputBorder(),
              ),
              items: [
                'Dr. Jean Baptiste (Karangazi)',
                'Dr. Marie Claire (Nyagatare)',
                'Dr. Paul Uwimana (Rukomo)',
              ].map((vet) => DropdownMenuItem(value: vet, child: Text(vet))).toList(),
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Case #$caseId assigned successfully')),
              );
            },
            child: const Text('Assign'),
          ),
        ],
      ),
    );
  }

  void _showAlertDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Send District Alert'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Alert Message',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Send to all farmers'),
              value: true,
              onChanged: (value) {},
            ),
            CheckboxListTile(
              title: const Text('Send to local vets'),
              value: true,
              onChanged: (value) {},
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Alert sent successfully')),
              );
            },
            child: const Text('Send Alert'),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.subtitle,
  });

  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
