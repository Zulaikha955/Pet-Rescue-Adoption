import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'app_utils.dart';
import 'inquiry_screen.dart';
import 'status_chip.dart';

class PetDetailScreen extends StatelessWidget {
  final String petId;
  final Map<String, dynamic> pet;
  const PetDetailScreen({super.key, required this.petId, required this.pet});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    final isOwner = pet['ownerId'] == uid;
    final status = (pet['status'] ?? 'available') as String;
    final phone = (pet['phone'] ?? '') as String;

    String buttonText;
    VoidCallback? onPressed;
    if (isOwner) {
      buttonText = 'This is your listing';
    } else if (status == 'adopted') {
      buttonText = 'Already adopted';
    } else if (status == 'in_progress') {
      buttonText = 'Adoption in progress';
    } else {
      buttonText = 'Adopt this pet';
      onPressed = () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InquiryScreen(
                petId: petId,
                petName: '${pet['name'] ?? ''}',
                ownerId: '${pet['ownerId'] ?? ''}',
              ),
            ),
          );
    }

    return Scaffold(
      appBar: AppBar(title: Text('${pet['name'] ?? 'Pet'}')),
      body: ListView(
        children: [
          PhotoGallery(photos: photosOf(pet)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('${pet['name'] ?? ''}',
                          style: Theme.of(context)
                              .textTheme
                              .headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                    ),
                    PetStatusChip(status: status),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    Chip(avatar: const Icon(Icons.pets, size: 18), label: Text('${pet['type'] ?? ''}')),
                    Chip(avatar: const Icon(Icons.cake_outlined, size: 18), label: Text('${pet['age'] ?? ''}')),
                    Chip(avatar: const Icon(Icons.location_city, size: 18), label: Text('${pet['city'] ?? ''}')),
                  ],
                ),
                const SizedBox(height: 16),
                Text('About', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text('${pet['description'] ?? ''}'),
                const SizedBox(height: 8),
                Text('Listed on ${formatDate(pet['createdAt'])}',
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(onPressed: onPressed, child: Text(buttonText)),
                ),
                if (phone.isNotEmpty && !isOwner) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () => openUrl(context, 'tel:$phone'),
                      icon: const Icon(Icons.call),
                      label: const Text('Call owner'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
