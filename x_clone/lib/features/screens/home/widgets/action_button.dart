import 'package:flutter/material.dart';

class ActionButton extends StatelessWidget {
  final IconData icon;
  final int? count;
  final Color color;

  const ActionButton({
    required this.icon,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 4),
        if (count != null && count! > 0) // Only show if not null and > 0
          Padding(
            padding: const EdgeInsets.only(left: 4),
            child: Text(
              _formatCount(count!),
              style: TextStyle(color: color, fontSize: 13),
            ),
          ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) {
      return '${(count / 1000000).toStringAsFixed(1)}M';
    } else if (count >= 1000) {
      return '${(count / 1000).toStringAsFixed(1)}K';
    }
    return count.toString();
  }
}
