import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_state.dart';
import '../l10n/strings.dart';
import '../models/ai_result.dart';
import '../services/ai_service.dart';
import '../theme/app_theme.dart';

/// AI 面板返回给编辑页的「应用」结果。
class AiOutcome {
  final AiAction action;
  final String text;

  const AiOutcome(this.action, this.text);
}

class AiSheet extends StatefulWidget {
  final String title;
  final String content;

  const AiSheet({super.key, required this.title, required this.content});

  @override
  State<AiSheet> createState() => _AiSheetState();
}

class _AiSheetState extends State<AiSheet> {
  AiAction? _running;
  AiAction? _lastAction;
  AiResult? _result;

  static const _actions = <_ActionSpec>[
    _ActionSpec(AiAction.summary, Icons.auto_awesome, 'actionSummary', 'actionSummaryDesc'),
    _ActionSpec(AiAction.tags, Icons.sell_outlined, 'actionTags', 'actionTagsDesc'),
    _ActionSpec(AiAction.rewrite, Icons.edit_note, 'actionRewrite', 'actionRewriteDesc'),
    _ActionSpec(AiAction.todo, Icons.checklist, 'actionTodo', 'actionTodoDesc'),
  ];

  String _label(String key) {
    switch (key) {
      case 'actionSummary':
        return context.s.actionSummary;
      case 'actionSummaryDesc':
        return context.s.actionSummaryDesc;
      case 'actionTags':
        return context.s.actionTags;
      case 'actionTagsDesc':
        return context.s.actionTagsDesc;
      case 'actionRewrite':
        return context.s.actionRewrite;
      case 'actionRewriteDesc':
        return context.s.actionRewriteDesc;
      case 'actionTodo':
        return context.s.actionTodo;
      default:
        return context.s.actionTodoDesc;
    }
  }

  Future<void> _run(AiAction action) async {
    if (_running != null) return;
    setState(() {
      _running = action;
      _lastAction = action;
      _result = null;
    });
    final r = await AiService.instance.run(
      action,
      title: widget.title,
      content: widget.content,
    );
    if (!mounted) return;
    setState(() {
      _running = null;
      _result = r;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;

    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: dark ? AppColors.lineDark : AppColors.line,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.accent, size: 20),
                const SizedBox(width: 8),
                Text(s.aiTitle, style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 4),
            Text(s.aiSubtitle,
                style: TextStyle(fontSize: 12.5, color: sub)),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _actionCard(_actions[0], s)),
                const SizedBox(width: 12),
                Expanded(child: _actionCard(_actions[1], s)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _actionCard(_actions[2], s)),
                const SizedBox(width: 12),
                Expanded(child: _actionCard(_actions[3], s)),
              ],
            ),
            if (_running != null) ...[
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: dark ? AppColors.surfaceDark : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                      color: dark ? AppColors.lineDark : AppColors.line),
                ),
                child: Row(
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 12),
                    Text(s.generating,
                        style: TextStyle(fontSize: 13.5, color: sub)),
                  ],
                ),
              ),
            ],
            if (_result != null) ...[
              const SizedBox(height: 20),
              _buildResult(context, s, dark),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionCard(_ActionSpec spec, S s) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final sub = dark ? AppColors.ink2Dark : AppColors.ink2;
    final busy = _running == spec.action;
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: _running == null ? () => _run(spec.action) : null,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: dark ? AppColors.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: busy ? AppColors.accent : (dark ? AppColors.lineDark : AppColors.line),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(spec.icon, size: 20, color: AppColors.accent),
            const SizedBox(height: 10),
            Text(_label(spec.titleKey),
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 2),
            Text(_label(spec.descKey),
                style: TextStyle(fontSize: 11.5, height: 1.4, color: sub)),
          ],
        ),
      ),
    );
  }

  Widget _buildResult(BuildContext context, S s, bool dark) {
    final r = _result!;
    if (!r.ok) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.dangerSoft.withValues(alpha: dark ? 0.25 : 1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          s.error(r.errorKey ?? 'errUnknown'),
          style: const TextStyle(fontSize: 13.5, color: AppColors.danger),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: dark ? AppColors.surfaceDark : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: dark ? AppColors.lineDark : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accentSoft
                      .withValues(alpha: dark ? 0.2 : 1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  r.sourceLabel(s.localNotice),
                  style: const TextStyle(
                      fontSize: 10.5, color: AppColors.accent),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: s.copy,
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: r.text));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(s.copied)),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(
            r.text,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.check, size: 18),
              label: Text(s.applyToNote),
              onPressed: () {
                Navigator.pop(context, AiOutcome(_lastAction!, r.text));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionSpec {
  final AiAction action;
  final IconData icon;
  final String titleKey;
  final String descKey;

  const _ActionSpec(this.action, this.icon, this.titleKey, this.descKey);
}
