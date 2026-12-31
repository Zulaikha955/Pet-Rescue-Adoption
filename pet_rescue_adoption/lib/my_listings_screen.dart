import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_utils.dart';
import 'pet_detail_screen.dart';
import 'pet_inquiries_screen.dart';
import 'status_chip.dart';

class MyListingsScreen extends StatelessWidget {
  const MyListingsScreen({super.key});

  Future<void> _setStatus(BuildContext context, String id, String status) async {
    try {
      await FirebaseFirestore.instance.collection('pets').doc(id).update({'status': status});
    } catch (_) {
      if (context.mounted) showSnack(context, 'Could not update the status.');
    }
  }

  Future<void> _delete(BuildContext context, String id, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete listing?'),
        content: Text('"$name" will be removed permanently.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await FirebaseFirestore.instance.collection('pets').doc(id).delete();
    } catch (_) {
      if (context.mounted) showSnack(context, 'Could not delete the listing.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final stream = FirebaseFirestore.instance
        .collection('pets')
        .where('ownerId', isEqualTo: uid)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: const Text('My Listings')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load your listings.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) => createdMillis(b.data()).compareTo(createdMillis(a.data())));
          if (docs.isEmpty) {
            return const Center(child: Text('You have not listed any pets yet.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: docs.length,
            itemBuilder: (context, i) {
              final doc = docs[i];
              final p = doc.data();
              final name = '${p['name'] ?? ''}';
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                  leading: thumbnail(context, photosOf(p), size: 56),
                  title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PetStatusChip(status: (p['status'] ?? 'available') as String),
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => PetDetailScreen(petId: doc.id, pet: p)),
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (value) {
                      switch (value) {
                        case 'inquiries':
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => PetInquiriesScreen(petId: doc.id, petName: name)),
                          );
                          break;
                        case 'delete':
                          _delete(context, doc.id, name);
                          break;
                        default:
                          _setStatus(context, doc.id, value);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'inquiries', child: Text('View inquiries')),
                      PopupMenuItem(value: 'available', child: Text('Mark as available')),
                      PopupMenuItem(value: 'in_progress', child: Text('Mark adoption in progress')),
                      PopupMenuItem(value: 'adopted', child: Text('Mark as adopted')),
                      PopupMenuItem(value: 'delete', child: Text('Delete')),
                    ],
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
