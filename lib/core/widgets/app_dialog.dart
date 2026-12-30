import 'package:flutter/material.dart';

import '../theme/brand.dart';

enum DialogTone {
  success(Brand.success, Icons.check_rounded),
  error(Brand.danger, Icons.close_rounded),
  warning(Brand.warning, Icons.priority_high_rounded),
  info(Brand.blue, Icons.notifications_active_rounded);

  const DialogTone(this.color, this.icon);
  final Color color;
  final IconData icon;
}

/// The one animated dialog used for every user-facing message.
/// Returns true when the primary button is pressed.
Future<bool> showAppDialog(
  BuildContext context, {
  required DialogTone tone,
  required String title,
  required String message,
  String confirmLabel = 'تمام',
  String? cancelLabel,
}) async {
  final still = MediaQuery.of(context).disableAnimations;
  final result = await showGeneralDialog<bool>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'إغلاق',
    barrierColor: Brand.navy.withValues(alpha: 0.45),
    transitionDuration: Duration(milliseconds: still ? 0 : 320),
    transitionBuilder: (_, animation, _, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
        child: child,
      ),
    ),
    pageBuilder: (dialogContext, _, _) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      icon: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.elasticOut,
        builder: (_, value, child) =>
            Transform.scale(scale: value, child: child),
        child: CircleAvatar(
          radius: 34,
          backgroundColor: tone.color.withValues(alpha: 0.12),
          child: Icon(tone.icon, color: tone.color, size: 36),
        ),
      ),
      title: Text(title, textAlign: TextAlign.center),
      content: Text(message, textAlign: TextAlign.center),
      actions: [
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: tone.color),
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
        if (cancelLabel != null)
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Center(child: Text(cancelLabel)),
          ),
      ],
    ),
  );
  return result ?? false;
}
