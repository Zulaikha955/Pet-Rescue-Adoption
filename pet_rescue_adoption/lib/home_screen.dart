import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_utils.dart';
import 'list_pet_screen.dart';
import 'report_stray_screen.dart';

class HomeScreen extends StatefulWidget {
  /// Switches the bottom navigation tab (1 = Adopt, 2 = Strays).
  final void Function(int) onGoTo;
  const HomeScreen({super.key, required this.onGoTo});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<int>> _counts;

  @override
  void initState() {
    super.initState();
    _counts = _load();
  }

  Future<int> _count(Query<Map<String, dynamic>> query) async {
    final snap = await query.count().get();
    return snap.count ?? 0;
  }

  Future<List<int>> _load() {
    final db = FirebaseFirestore.instance;
    return Future.wait([
      _count(db.collection('pets').where('status', isEqualTo: 'available')),
      _count(db.collection('pets').where('status', isEqualTo: 'adopted')),
      _count(db.collection('stray_reports').where('status', isEqualTo: 'rescued')),
    ]);
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _counts = f);
    try {
      await f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final name = (user?.email ?? 'friend').split('@').first;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pet Rescue & Adoption')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          children: [
            Text('Hello, $name 👋',
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Help an animal find a home today.'),
            const SizedBox(height: 16),
            // Emergency banner
            Material(
              color: Colors.red.shade600,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ReportStrayScreen())),
                child: const Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.emergency, color: Colors.white, size: 36),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Emergency: injured or stray animal?',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16)),
                            SizedBox(height: 2),
                            Text('Report it now with an exact map pin.',
                                style: TextStyle(color: Colors.white70)),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right, color: Colors.white),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<int>>(
              future: _counts,
              builder: (context, snap) {
                String v(int i) => snap.hasData
                    ? '${snap.data![i]}'
                    : (snap.hasError ? '–' : '…');
                return Row(
                  children: [
                    _StatBox(value: v(0), label: 'Pets available'),
                    const SizedBox(width: 8),
                    _StatBox(value: v(1), label: 'Pets adopted'),
                    const SizedBox(width: 8),
                    _StatBox(value: v(2), label: 'Strays rescued'),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.15,
              children: [
                _MenuCard(
                  icon: Icons.pets,
                  label: 'Adopt',
                  color: scheme.primary,
                  onTap: () => widget.onGoTo(1),
                ),
                _MenuCard(
                  icon: Icons.warning_amber_rounded,
                  label: 'Stray Animals',
                  color: Colors.red,
                  onTap: () => widget.onGoTo(2),
                ),
                _MenuCard(
                  icon: Icons.add_circle_outline,
                  label: 'List a Pet',
                  color: Colors.orange,
                  onTap: () => Navigator.push(context,
                      MaterialPageRoute(builder: (_) => const ListPetScreen())),
                ),
                _MenuCard(
                  icon: Icons.volunteer_activism,
                  label: 'Rescue Organizations',
                  color: Colors.indigo,
                  onTap: () => showSnack(context, 'Rescue organizations: coming soon.'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('About',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold)),
                    const SizedBox(height: 6),
                    const Text(
                        'Pet Rescue & Adoption connects people who find or own animals '
                        'with people who can help. List a pet for adoption, send an '
                        'adoption inquiry, or report a stray with its exact location '
                        'so rescuers can reach it quickly.'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String value;
  final String label;
  const _StatBox({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 2),
            Text(label, style: const TextStyle(fontSize: 12), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _MenuCard({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: color.withValues(alpha: 0.15),
              child: Icon(icon, color: color, size: 30),
            ),
            const SizedBox(height: 10),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
