import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// 空状态：插画 + 说明 + 一个可点的下一步。
class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? desc;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyView({
    super.key,
    this.icon = Icons.sticky_note_2_outlined,
    required this.title,
    this.desc,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: AppColors.accentSoft.withValues(alpha: dark ? 0.18 : 1),
                borderRadius: BorderRadius.circular(32),
              ),
              child: Icon(icon, size: 52, color: AppColors.accent),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (desc != null) ...[
              const SizedBox(height: 8),
              Text(
                desc!,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, height: 1.6, color: sub),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(160, 48),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
