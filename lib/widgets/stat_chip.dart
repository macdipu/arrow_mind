import 'package:material_ui/material_ui.dart';

/// Small icon + number pill for coins, hints and stars.
class StatChip extends StatelessWidget {
  const StatChip({
    required this.icon,
    required this.value,
    required this.color,
    super.key,
  });

  final IconData icon;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => Chip(
    avatar: Icon(icon, color: color, size: 20),
    label: Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}
