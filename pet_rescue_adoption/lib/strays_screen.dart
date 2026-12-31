import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'app_utils.dart';
import 'report_stray_screen.dart';
import 'stray_detail_screen.dart';
import 'stray_status_chip.dart';

class StraysScreen extends StatefulWidget {
  const StraysScreen({super.key});

  @override
  State<StraysScreen> createState() => _StraysScreenState();
}

class _StraysScreenState extends State<StraysScreen> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream;

  @override
  void initState() {
    super.initState();
    _stream = FirebaseFirestore.instance.collection('stray_reports').snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stray Animals')),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.red.shade600,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => const ReportStrayScreen())),
        icon: const Icon(Icons.add_alert),
        label: const Text('Report a stray'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load reports. Check your connection.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          // Active cases first, rescued ones last; newest first within each group.
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) {
              final ra = a.data()['status'] == 'rescued' ? 1 : 0;
              final rb = b.data()['status'] == 'rescued' ? 1 : 0;
              if (ra != rb) return ra.compareTo(rb);
              return createdMillis(b.data()).compareTo(createdMillis(a.data()));
            });
          if (docs.isEmpty) {
            return const Center(child: Text('No stray reports yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 88),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final doc = docs[i];
              final r = doc.data();
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(10),
                  leading: thumbnail(context, photosOf(r), size: 64),
                  title: Text('${r['type'] ?? 'Animal'} • ${r['condition'] ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${r['landmark'] ?? ''}', maxLines: 1, overflow: TextOverflow.ellipsis),
                        const SizedBox(height: 4),
                        StrayStatusChip(status: (r['status'] ?? 'reported') as String),
                      ],
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => StrayDetailScreen(reportId: doc.id, report: r)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
