import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/formatting.dart';
import '../../core/theme.dart';
import '../../data/history.dart';
import '../../domain/sleep_quality.dart';
import '../../l10n/app_localizations.dart';

/// Column chart of hours slept per night, with a 7 h goal line.
///
/// Single series (no legend: the title names it). Bars are ≤ 24 px wide with
/// a 4 px rounded top and a square base, separated by at least 2 px of
/// surface. Tapping a bar shows a tooltip; the list below the chart is the
/// accessible table view.
class SleepBarChart extends StatefulWidget {
  const SleepBarChart({super.key, required this.entries});

  /// Nights in chronological order (oldest first).
  final List<SleepEntry> entries;

  @override
  State<SleepBarChart> createState() => _SleepBarChartState();
}

class _SleepBarChartState extends State<SleepBarChart> {
  int? _selected;

  static const _height = 220.0;
  static const _leftAxis = 36.0;
  static const _bottomAxis = 24.0;
  static const _top = 12.0;

  @override
  void didUpdateWidget(SleepBarChart old) {
    super.didUpdateWidget(old);
    if (_selected != null && _selected! >= widget.entries.length) {
      _selected = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final dayFormat = DateFormat.Md(locale);
    final entries = widget.entries;

    final hours = [for (final e in entries) e.sleepDuration.inMinutes / 60];
    final maxHours = math.max(
      10,
      (hours.fold<double>(0, math.max) / 2).ceil() * 2,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final plotWidth = width - _leftAxis;
        final slot = entries.isEmpty ? plotWidth : plotWidth / entries.length;

        final painter = _BarChartPainter(
          hours: hours,
          maxHours: maxHours,
          goalHours: SleepQuality.idealThreshold.inMinutes / 60,
          selected: _selected,
          barColor: scheme.primary,
          gridColor: scheme.outlineVariant.withValues(alpha: 0.5),
          goalColor: scheme.onSurfaceVariant,
          labelStyle: theme.textTheme.labelSmall!.copyWith(
            color: scheme.onSurfaceVariant,
          ),
          xLabels: [for (final e in entries) dayFormat.format(e.wakeTime)],
          leftAxis: _leftAxis,
          bottomAxis: _bottomAxis,
          top: _top,
        );

        Widget? tooltip;
        if (_selected != null) {
          final e = entries[_selected!];
          const tooltipWidth = 168.0;
          final barCenter = _leftAxis + slot * (_selected! + 0.5);
          final left = (barCenter - tooltipWidth / 2)
              .clamp(0.0, math.max(0.0, width - tooltipWidth))
              .toDouble();
          tooltip = Positioned(
            left: left,
            top: 0,
            width: tooltipWidth,
            child: IgnorePointer(child: _Tooltip(entry: e)),
          );
        }

        final chart = Semantics(
          label: l10n.chartSemantics(
            entries.length,
            formatDuration(
              Duration(
                minutes: entries.isEmpty
                    ? 0
                    : (hours.reduce((a, b) => a + b) / entries.length * 60)
                          .round(),
              ),
            ),
          ),
          child: GestureDetector(
            key: const Key('sleepChart'),
            behavior: HitTestBehavior.opaque,
            onTapUp: (details) {
              final x = details.localPosition.dx - _leftAxis;
              if (x < 0 || entries.isEmpty) {
                setState(() => _selected = null);
                return;
              }
              final i = (x / slot).floor().clamp(0, entries.length - 1);
              setState(() => _selected = _selected == i ? null : i);
            },
            child: SizedBox(
              height: _height,
              width: width,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(child: CustomPaint(painter: painter)),
                  ?tooltip,
                ],
              ),
            ),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            chart,
            const SizedBox(height: 12),
            // Key for the goal line, outside the plot so it never covers bars.
            Row(
              children: [
                Container(width: 16, height: 1, color: scheme.onSurfaceVariant),
                const SizedBox(width: 8),
                Text(
                  l10n.chartGoalLabel,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({required this.entry});

  final SleepEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final q = entry.quality;
    return Material(
      color: scheme.surfaceContainerHighest,
      elevation: 4,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              MaterialLocalizations.of(context).formatMediumDate(entry.bedtime),
              style: theme.textTheme.labelMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            Text(
              formatDuration(entry.sleepDuration),
              style: theme.textTheme.titleMedium?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            Row(
              children: [
                Icon(q.icon, size: 14, color: q.color),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    q.label(l10n),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChartPainter extends CustomPainter {
  _BarChartPainter({
    required this.hours,
    required this.maxHours,
    required this.goalHours,
    required this.selected,
    required this.barColor,
    required this.gridColor,
    required this.goalColor,
    required this.labelStyle,
    required this.xLabels,
    required this.leftAxis,
    required this.bottomAxis,
    required this.top,
  });

  final List<double> hours;
  final int maxHours;
  final double goalHours;
  final int? selected;
  final Color barColor;
  final Color gridColor;
  final Color goalColor;
  final TextStyle labelStyle;
  final List<String> xLabels;
  final double leftAxis;
  final double bottomAxis;
  final double top;

  static const _maxBar = 24.0;
  static const _gap = 2.0;
  static const _radius = Radius.circular(4);

  TextPainter _text(String s) =>
      TextPainter(
          text: TextSpan(text: s, style: labelStyle),
          maxLines: 1,
        )
        ..textDirection = TextDirection.ltr
        ..layout();

  @override
  void paint(Canvas canvas, Size size) {
    final plotW = size.width - leftAxis;
    final plotH = size.height - bottomAxis - top;
    final baseY = top + plotH;
    double yFor(double h) => baseY - (h / maxHours) * plotH;

    // Gridlines: hairline, solid, recessive. Ticks every 2 h.
    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (var h = 0; h <= maxHours; h += 2) {
      final y = yFor(h.toDouble()).roundToDouble() + 0.5;
      canvas.drawLine(Offset(leftAxis, y), Offset(size.width, y), grid);
      final label = _text('${h}h');
      label.paint(
        canvas,
        Offset(leftAxis - 8 - label.width, y - label.height / 2),
      );
    }

    // Bars.
    if (hours.isNotEmpty) {
      final slot = plotW / hours.length;
      final barW = math.max(2.0, math.min(_maxBar, slot - _gap));
      for (var i = 0; i < hours.length; i++) {
        final cx = leftAxis + slot * (i + 0.5);
        final rect = Rect.fromLTRB(
          cx - barW / 2,
          yFor(hours[i]),
          cx + barW / 2,
          baseY,
        );
        final dimmed = selected != null && selected != i;
        canvas.drawRRect(
          RRect.fromRectAndCorners(rect, topLeft: _radius, topRight: _radius),
          Paint()..color = dimmed ? barColor.withValues(alpha: 0.35) : barColor,
        );
      }

      // X labels: as many as fit without colliding (≥ 44 px apart).
      final every = math.max(1, (44 / slot).ceil());
      for (var i = hours.length - 1; i >= 0; i -= every) {
        final label = _text(xLabels[i]);
        final cx = leftAxis + slot * (i + 0.5);
        final x = (cx - label.width / 2).clamp(
          leftAxis,
          size.width - label.width,
        );
        label.paint(canvas, Offset(x, baseY + 6));
      }
    }

    // Goal line drawn over the bars so it stays visible.
    final goalY = yFor(goalHours).roundToDouble() + 0.5;
    canvas.drawLine(
      Offset(leftAxis, goalY),
      Offset(size.width, goalY),
      Paint()
        ..color = goalColor
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_BarChartPainter old) =>
      old.hours != hours ||
      old.selected != selected ||
      old.maxHours != maxHours ||
      old.barColor != barColor ||
      old.xLabels != xLabels;
}
