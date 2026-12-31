import 'package:flutter/material.dart';

/// Status chip for a stray report: reported, in_progress or rescued.
class StrayStatusChip extends StatelessWidget {
  final String status;
  const StrayStatusChip({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    late final String label;
    late final Color color;
    switch (status) {
      case 'in_progress':
        label = 'Rescue in progress';
        color = Colors.orange;
        break;
      case 'rescued':
        label = 'Rescued';
        color = Colors.green;
        break;
      default:
        label = 'Needs help';
        color = Colors.red;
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
