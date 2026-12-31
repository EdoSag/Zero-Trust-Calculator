import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app/calculator.dart';
import '../app/settings.dart';
import '../engine/format.dart';
import '../engine/value.dart';
import '../l10n/l10n.dart';

/// The three lines above the keys: the calculation just answered, the
/// calculation being typed (or its answer), and the answer so far or why
/// there is none.
class Display extends ConsumerWidget {
  const Display({super.key, this.onCopy});

  /// A long press on the main line.
  final VoidCallback? onCopy;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = ref.watch(calculatorProvider);
    final preview = ref.watch(previewProvider);
    final angle = ref.watch(angleProvider);
    final main = state.tokens.isEmpty ? '0' : formatTokens(state.tokens);
    final answered = state.answered;
    final error = state.error;
    final dim = scheme.onSurfaceVariant;
    final topStyle = theme.textTheme.bodyLarge?.copyWith(color: dim);
    final previewStyle = theme.textTheme.headlineSmall;
    // Numbers and signs read left to right in Hebrew too.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scaler = MediaQuery.textScalerOf(context);
            final topHeight = scaler.scale(topStyle?.fontSize ?? 16) * 1.5;
            final previewHeight =
                scaler.scale(previewStyle?.fontSize ?? 24) * 1.4;
            // The main line is as large as its length and the room allow.
            final byLength = main.length <= 9
                ? 60.0
                : main.length <= 13
                ? 46.0
                : main.length <= 18
                ? 36.0
                : 30.0;
            final room = constraints.maxHeight - topHeight - previewHeight;
            final mainSize = math.min(byLength, math.max(22.0, room / 1.25));
            return SingleChildScrollView(
              // Never an overflow on a very short window: the top line
              // goes out of sight first.
              reverse: true,
              physics: const NeverScrollableScrollPhysics(),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    height: topHeight,
                    child: Row(
                      children: [
                        Tooltip(
                          message: angle == AngleUnit.degrees
                              ? l.angleDegrees
                              : l.angleRadians,
                          child: Text(
                            angle == AngleUnit.degrees ? 'DEG' : 'RAD',
                            key: const Key('display-angle'),
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: dim,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            reverse: true,
                            child: Text(
                              answered == null ? '' : '$answered =',
                              key: const Key('display-top'),
                              maxLines: 1,
                              style: topStyle,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onLongPress: onCopy,
                    child: SizedBox(
                      height: mainSize * 1.25,
                      child: SingleChildScrollView(
                        key: const Key('display-main-scroll'),
                        scrollDirection: Axis.horizontal,
                        // The end of a long calculation stays in sight.
                        reverse: true,
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            main,
                            key: const Key('display-main'),
                            maxLines: 1,
                            // Already as large as the room allows.
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontSize: mainSize,
                              height: 1.25,
                              fontWeight: FontWeight.w400,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: previewHeight,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: error != null
                            ? Text(
                                l.error(error),
                                key: const Key('display-error'),
                                maxLines: 1,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: scheme.error,
                                ),
                              )
                            : Text(
                                preview == null ? '' : '= $preview',
                                key: const Key('display-preview'),
                                maxLines: 1,
                                style: previewStyle?.copyWith(color: dim),
                              ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
