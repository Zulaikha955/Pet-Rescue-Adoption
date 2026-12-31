import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'app_utils.dart';
import 'pet_detail_screen.dart';
import 'status_chip.dart';

class AdoptScreen extends StatefulWidget {
  const AdoptScreen({super.key});

  @override
  State<AdoptScreen> createState() => _AdoptScreenState();
}

class _AdoptScreenState extends State<AdoptScreen> {
  late final Stream<QuerySnapshot<Map<String, dynamic>>> _stream;
  String _search = '';
  String? _type; // null = all types
  bool _availableOnly = false;

  @override
  void initState() {
    super.initState();
    // Created once, so typing in the search box does not restart the stream.
    _stream = FirebaseFirestore.instance
        .collection('pets')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Adopt a Pet')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name, city or description',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
            ),
          ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final t in kAnimalTypes)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(t),
                      selected: _type == t,
                      onSelected: (sel) => setState(() => _type = sel ? t : null),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: const Text('Available only'),
                    selected: _availableOnly,
                    onSelected: (v) => setState(() => _availableOnly = v),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: _stream,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Could not load pets. Check your connection.'));
                }
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final docs = snapshot.data!.docs.where((d) {
                  final p = d.data();
                  final status = (p['status'] ?? 'available') as String;
                  if (status == 'adopted') return false; // adopted pets are hidden
                  if (_availableOnly && status != 'available') return false;
                  if (_type != null && p['type'] != _type) return false;
                  if (_search.isNotEmpty) {
                    final text = '${p['name']} ${p['city']} ${p['description']}'.toLowerCase();
                    if (!text.contains(_search)) return false;
                  }
                  return true;
                }).toList();

                if (docs.isEmpty) {
                  return const Center(child: Text('No pets found.'));
                }
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text('${docs.length} pet${docs.length == 1 ? '' : 's'} found'),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: docs.length,
                        itemBuilder: (context, i) {
                          final doc = docs[i];
                          final p = doc.data();
                          return Card(
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(10),
                              leading: thumbnail(context, photosOf(p), size: 64),
                              title: Text('${p['name'] ?? 'Unnamed'}',
                                  style: const TextStyle(fontWeight: FontWeight.bold)),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('${p['type'] ?? ''} • ${p['age'] ?? ''} • ${p['city'] ?? ''}'),
                                    const SizedBox(height: 4),
                                    PetStatusChip(status: (p['status'] ?? 'available') as String),
                                  ],
                                ),
                              ),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => PetDetailScreen(petId: doc.id, pet: p),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
