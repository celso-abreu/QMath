import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_controls.dart';
import 'glass_container.dart';

Future<T?> showAppDialog<T>({
  required BuildContext context,
  required String title,
  required String message,
  required IconData icon,
  required String primaryLabel,
  required T primaryValue,
  String? secondaryLabel,
  T? secondaryValue,
  Color accent = AppTheme.primary,
  Color? secondaryColor,
  bool barrierDismissible = false,
}) => showDialog<T>(
  context: context,
  barrierDismissible: barrierDismissible,
  barrierColor: Colors.black.withAlpha(105),
  builder: (dialogContext) => Dialog(
    backgroundColor: Colors.transparent,
    elevation: 0,
    insetPadding: const EdgeInsets.all(20),
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: GlassContainer(
        blur: 30,
        opacity: dialogContext.isDarkTheme ? 0.82 : 0.86,
        borderRadius: 28,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              child: Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withAlpha(24),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icon, color: accent, size: 26),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(dialogContext).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                color: dialogContext.textSecondary,
              ),
            ),
            const SizedBox(height: 22),
            AppButton(
              label: primaryLabel,
              icon: Icons.play_arrow_rounded,
              onPressed: () => Navigator.of(dialogContext).pop(primaryValue),
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 6),
              TextButton(
                onPressed: () {
                  HapticFeedback.selectionClick();
                  Navigator.of(dialogContext).pop(secondaryValue);
                },
                child: Text(
                  secondaryLabel,
                  style: TextStyle(
                    color: secondaryColor ?? dialogContext.textSecondary,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  ),
);
