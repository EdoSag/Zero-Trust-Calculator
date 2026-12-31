import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/calculator.dart';
import '../app/history.dart';
import '../app/settings.dart';
import '../l10n/l10n.dart';

/// Opens the finished calculations over the keys.
Future<void> showHistory(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => const HistorySheet(),
);

/// Asks once, then forgets every calculation. True when it did.
Future<bool> confirmClearHistory(BuildContext context, WidgetRef ref) async {
  final l = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l.clearHistoryTitle),
      content: Text(l.clearHistoryBody),
      actions: [
        TextButton(
          key: const Key('clear-history-cancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.cancel),
        ),
        FilledButton(
          key: const Key('clear-history-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.clearHistoryConfirm),
        ),
      ],
    ),
  );
  if (yes != true) return false;
  await ref.read(historyProvider.notifier).clear();
  messenger.showSnackBar(SnackBar(content: Text(l.historyCleared)));
  return true;
}

/// The finished calculations, newest first. A tap puts an answer into the
/// calculation being typed.
class HistorySheet extends ConsumerWidget {
  const HistorySheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final entries = ref.watch(historyProvider);
    final keep = ref.watch(keepHistoryProvider);
    // Calculations read left to right, and sit at the start of the row.
    final align = Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l.historyTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                if (entries.isNotEmpty)
                  TextButton(
                    key: const Key('history-clear'),
                    onPressed: () => confirmClearHistory(context, ref),
                    child: Text(l.clearHistory),
                  ),
              ],
            ),
          ),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
              child: Text(
                keep ? l.historyEmpty : l.historyOff,
                key: const Key('history-empty'),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: 16),
                itemCount: entries.length,
                itemBuilder: (context, i) {
                  final entry = entries[i];
                  return Tooltip(
                    message: l.historyUse,
                    child: ListTile(
                      key: Key('history-$i'),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 24,
                      ),
                      title: Text(
                        entry.expression,
                        textDirection: TextDirection.ltr,
                        textAlign: align,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '= ${entry.result}',
                        textDirection: TextDirection.ltr,
                        textAlign: align,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge,
                      ),
                      onTap: () {
                        ref.read(calculatorProvider.notifier).use(entry.value);
                        Navigator.of(context).pop();
                      },
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
