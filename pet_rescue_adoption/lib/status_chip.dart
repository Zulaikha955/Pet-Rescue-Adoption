import 'package:flutter/material.dart';

/// Status chip for a pet listing: available, in_progress or adopted.
class PetStatusChip extends StatelessWidget {
  final String status;
  const PetStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;
    switch (status) {
      case 'in_progress':
        label = 'Adoption in progress';
        color = Colors.orange;
        break;
      case 'adopted':
        label = 'Adopted';
        color = Colors.blueGrey;
        break;
      default:
        label = 'Available';
        color = Colors.green;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
