import 'package:flutter/material.dart';

import '../models/note.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

/// 便签卡：颜色即分类，标题 2 行、正文 4 行。
class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final bg = AppColors.noteColor(note.color, dark);
    final textColor = dark ? AppColors.inkDark : AppColors.ink;
    final subColor = dark ? AppColors.ink2Dark : AppColors.ink2;
    final tags = note.tagList;
    final title = note.title.trim().isEmpty ? note.preview : note.title;

    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: dark ? 0.18 : 0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    title.isEmpty ? ' ' : title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14.5,
                      height: 20 / 14.5,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
                if (note.pinned)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Icon(Icons.push_pin,
                        size: 14, color: subColor.withValues(alpha: 0.9)),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: Text(
                note.title.trim().isEmpty ? '' : note.content,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.55,
                  color: textColor.withValues(alpha: 0.82),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: tags.take(2).map((t) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withValues(alpha: dark ? 0.12 : 0.55),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          t,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10.5, color: subColor),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  cardTime(note.updatedAt),
                  style: TextStyle(fontSize: 10.5, color: subColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
