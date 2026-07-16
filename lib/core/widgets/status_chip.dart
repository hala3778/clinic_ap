import 'package:flutter/material.dart';

class StatusChip extends StatelessWidget {
  final String status;
  final bool onDark;
  const StatusChip({super.key, required this.status, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      'pending' => (const Color(0xFFFFA726), 'Pending'),
      'confirmed' => (const Color(0xFF42A5F5), 'Confirmed'),
      'completed' => (const Color(0xFF66BB6A), 'Completed'),
      'cancelled' => (const Color(0xFFEF5350), 'Cancelled'),
      _ => (const Color(0xFF9E9E9E), status),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: onDark ? Colors.white.withValues(alpha: 0.2) : color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: onDark ? Colors.white : color,
        ),
      ),
    );
  }
}
