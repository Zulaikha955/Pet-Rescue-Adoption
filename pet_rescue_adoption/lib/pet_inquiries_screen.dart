import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_utils.dart';

/// The owner's view of all inquiries for one pet.
class PetInquiriesScreen extends StatelessWidget {
  final String petId;
  final String petName;
  const PetInquiriesScreen({super.key, required this.petId, required this.petName});

  Future<void> _markInProgress(BuildContext context) async {
    try {
      await FirebaseFirestore.instance
          .collection('pets')
          .doc(petId)
          .update({'status': 'in_progress'});
      if (context.mounted) showSnack(context, 'Marked as adoption in progress.');
    } catch (_) {
      if (context.mounted) showSnack(context, 'Could not update the status.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    // Both filters are needed so the security rules allow the query.
    final stream = FirebaseFirestore.instance
        .collection('adoption_inquiries')
        .where('petId', isEqualTo: petId)
        .where('ownerId', isEqualTo: uid)
        .snapshots();

    return Scaffold(
      appBar: AppBar(title: Text('Inquiries for $petName')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load inquiries.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data!.docs.toList()
            ..sort((a, b) => createdMillis(b.data()).compareTo(createdMillis(a.data())));
          if (docs.isEmpty) {
            return const Center(child: Text('No inquiries yet.'));
          }
          return ListView(
            padding: const EdgeInsets.all(12),
            children: [
              for (final doc in docs)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${doc.data()['name'] ?? ''}',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 2),
                        Text('${doc.data()['senderEmail'] ?? ''}'),
                        Text('Sent ${formatDate(doc.data()['createdAt'])}',
                            style: Theme.of(context).textTheme.bodySmall),
                        const SizedBox(height: 8),
                        Text('${doc.data()['message'] ?? ''}'),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          children: [
                            OutlinedButton.icon(
                              onPressed: () => openUrl(context, 'tel:${doc.data()['phone']}'),
                              icon: const Icon(Icons.call),
                              label: Text('${doc.data()['phone'] ?? ''}'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => _markInProgress(context),
                icon: const Icon(Icons.handshake_outlined),
                label: const Text('Mark adoption in progress'),
              ),
            ],
          );
        },
      ),
    );
  }
}
