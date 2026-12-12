import 'package:flutter/material.dart';
import 'package:oktop_app/core/functions/navigation.dart';

/// «نسخة احتياطية»: opens the backup screen. [builder] draws the row in the look of the screen it sits in.
class BackupTile extends StatelessWidget {
  const BackupTile({super.key, required this.builder});

  final Widget Function(BuildContext context, VoidCallback? onTap) builder;

  @override
  Widget build(BuildContext context) =>
      builder(context, () => customNavigate(context, '/backup'));
}
