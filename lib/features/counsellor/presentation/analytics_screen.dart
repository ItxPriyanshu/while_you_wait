import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _period = 'Last 30 days';

  List<String> get _periodLabels {
    if (_period == 'Last 7 days') {
      return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    }
    if (_period == 'Last 90 days') {
      return const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
    }
    return const ['W1', 'W2', 'W3', 'W4', 'W5', 'W6'];
  }

  List<double> get _demandValues {
    if (_period == 'Last 7 days') {
      return const [0.72, 0.82, 0.66, 0.88, 0.95, 0.7, 0.78];
    }
    if (_period == 'Last 90 days') {
      return const [0.62, 0.7, 0.66, 0.82, 0.76, 0.9];
    }
    return const [0.72, 0.82, 0.66, 0.88, 0.95, 0.7];
  }

  List<double> get _availabilityValues {
    if (_period == 'Last 7 days') {
      return const [0.38, 0.35, 0.42, 0.3, 0.28, 0.4, 0.36];
    }
    if (_period == 'Last 90 days') {
      return const [0.45, 0.4, 0.38, 0.32, 0.35, 0.3];
    }
    return const [0.4, 0.36, 0.42, 0.33, 0.3, 0.38];
  }

  List<double> get _patternValues {
    if (_period == 'Last 7 days') {
      return const [0.25, 0.32, 0.3, 0.46, 0.5, 0.43, 0.61];
    }
    if (_period == 'Last 90 days') {
      return const [0.28, 0.32, 0.36, 0.44, 0.52, 0.61];
    }
    return const [0.25, 0.32, 0.3, 0.46, 0.5, 0.61];
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const PageHeading(
                title: 'Leadership analytics',
                subtitle: 'Anonymous trends to help plan timely support.',
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  DropdownButton<String>(
                    value: _period,
                    items: const ['Last 7 days', 'Last 30 days', 'Last 90 days']
                        .map(
                          (period) => DropdownMenuItem(
                            value: period,
                            child: Text(period),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _period = value ?? _period),
                  ),
                ],
              ),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: const [
                  _KpiCard(
                    'Students waiting',
                    '142',
                    Icons.people_outline_rounded,
                  ),
                  _KpiCard(
                    'Showing deterioration',
                    '19',
                    Icons.show_chart_rounded,
                    color: AppTheme.warning,
                  ),
                  _KpiCard(
                    'Available appointment slots',
                    '3',
                    Icons.event_available_outlined,
                    color: Color(0xFF42A879),
                  ),
                  _KpiCard(
                    'Alerts requiring review',
                    '8',
                    Icons.inbox_outlined,
                    color: AppTheme.warning,
                  ),
                  _KpiCard(
                    'Average waiting time',
                    '18 days',
                    Icons.schedule_rounded,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              LayoutBuilder(
                builder: (context, constraints) {
                  final trend = _TrendChartCard(
                    title: 'Weekly wellbeing response trends',
                    subtitle: 'Check-in patterns · $_period',
                    period: _period,
                  );
                  final demand = _ChartCard(
                    title: 'Appointment availability vs demand',
                    subtitle: 'Requests and released slots · $_period',
                    values: _demandValues,
                    secondaryValues: _availabilityValues,
                    labels: _periodLabels,
                    seriesLabel: 'Requests',
                    secondaryLabel: 'Available slots',
                  );
                  if (constraints.maxWidth < 760) {
                    return Column(
                      children: [trend, const SizedBox(height: 14), demand],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: trend),
                      const SizedBox(width: 14),
                      Expanded(child: demand),
                    ],
                  );
                },
              ),
              const SizedBox(height: 14),
              LayoutBuilder(
                builder: (context, constraints) {
                  final patterns = _ChartCard(
                    title: 'Deterioration patterns over time',
                    subtitle: 'Aggregate changes · $_period',
                    values: _patternValues,
                    labels: _periodLabels,
                    color: AppTheme.warning,
                    seriesLabel: 'Rising patterns',
                  );
                  final waits = _DistributionCard(
                    title: 'Waiting time distribution',
                    subtitle: 'Students by time on the waiting list · $_period',
                    period: _period,
                  );
                  if (constraints.maxWidth < 760) {
                    return Column(
                      children: [patterns, const SizedBox(height: 14), waits],
                    );
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: patterns),
                      const SizedBox(width: 14),
                      Expanded(child: waits),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              const AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'What the trends suggest',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 17,
                      ),
                    ),
                    SizedBox(height: 10),
                    Text('• Demand is increasing during examination periods.'),
                    SizedBox(height: 6),
                    Text(
                      '• Appointment availability is lower than projected support demand.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const AppCard(
                child: Row(
                  children: [
                    Icon(Icons.privacy_tip_outlined, color: AppTheme.navy),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Only anonymised aggregate information is shown. Small groups are hidden to protect student privacy.',
                        style: TextStyle(
                          color: AppTheme.mutedText,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              const _ServiceNowArchitectureCard(),
            ],
          ),
        ),
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard(
    this.label,
    this.value,
    this.icon, {
    this.color = AppTheme.navy,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 205,
      child: AppCard(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    value,
                    style: TextStyle(
                      color: color,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Icon(icon, color: color, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: AppTheme.mutedText,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendChartCard extends StatelessWidget {
  const _TrendChartCard({
    required this.title,
    required this.subtitle,
    required this.period,
  });

  final String title;
  final String subtitle;
  final String period;

  List<double> get checkInValues {
    if (period == 'Last 7 days') {
      return const [0.35, 0.4, 0.34, 0.58, 0.65, 0.48, 0.7];
    }
    if (period == 'Last 90 days') {
      return const [0.42, 0.48, 0.52, 0.54, 0.62, 0.7];
    }
    return const [0.5, 0.56, 0.52, 0.62, 0.67, 0.7];
  }

  List<double> get wellbeingValues {
    if (period == 'Last 7 days') {
      return const [0.7, 0.64, 0.67, 0.58, 0.52, 0.56, 0.49];
    }
    if (period == 'Last 90 days') {
      return const [0.68, 0.63, 0.6, 0.56, 0.53, 0.5];
    }
    return const [0.68, 0.65, 0.61, 0.59, 0.55, 0.52];
  }

  List<String> get labels {
    if (period == 'Last 7 days') {
      return const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    }
    if (period == 'Last 90 days') {
      return const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
    }
    return const ['W1', 'W2', 'W3', 'W4', 'W5', 'W6'];
  }

  int? get examIndex {
    if (period == 'Last 7 days') return null;
    return period == 'Last 90 days' ? 3 : 4;
  }

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 150,
            width: double.infinity,
            child: CustomPaint(
              painter: _TrendPainter(
                checkIns: checkInValues,
                wellbeing: wellbeingValues,
                examIndex: examIndex,
              ),
            ),
          ),
          const SizedBox(height: 7),
          Row(
            children: labels
                .map(
                  (label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: const TextStyle(
                          color: AppTheme.mutedText,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 16,
            runSpacing: 8,
            children: const [
              _ChartLegend(color: AppTheme.navy, label: 'Check-in activity'),
              _ChartLegend(color: Color(0xFF42A879), label: 'Wellbeing trend'),
            ],
          ),
          if (examIndex != null) ...[
            const SizedBox(height: 8),
            const Text(
              'Exam period is marked on the chart.',
              style: TextStyle(color: AppTheme.mutedText, fontSize: 11),
            ),
          ],
        ],
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.checkIns,
    required this.wellbeing,
    required this.examIndex,
  });

  final List<double> checkIns;
  final List<double> wellbeing;
  final int? examIndex;

  @override
  void paint(Canvas canvas, Size size) {
    const horizontalPadding = 8.0;
    const verticalPadding = 12.0;
    final chartHeight = size.height - verticalPadding * 2;
    final chartWidth = size.width - horizontalPadding * 2;

    final gridPaint = Paint()
      ..color = AppTheme.border
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = verticalPadding + chartHeight * row / 3;
      canvas.drawLine(
        Offset(horizontalPadding, y),
        Offset(size.width - horizontalPadding, y),
        gridPaint,
      );
    }

    if (examIndex != null) {
      final x =
          horizontalPadding + chartWidth * examIndex! / (checkIns.length - 1);
      final examPaint = Paint()
        ..color = AppTheme.warning
        ..strokeWidth = 1.5;
      for (var y = verticalPadding; y < size.height - verticalPadding; y += 8) {
        canvas.drawLine(Offset(x, y), Offset(x, y + 4), examPaint);
      }
    }

    _drawLine(canvas, size, checkIns, AppTheme.navy);
    _drawLine(canvas, size, wellbeing, const Color(0xFF42A879));
  }

  void _drawLine(Canvas canvas, Size size, List<double> values, Color color) {
    const horizontalPadding = 8.0;
    const verticalPadding = 12.0;
    final chartHeight = size.height - verticalPadding * 2;
    final chartWidth = size.width - horizontalPadding * 2;
    final points = List.generate(values.length, (index) {
      final x = horizontalPadding + chartWidth * index / (values.length - 1);
      final y = size.height - verticalPadding - values[index] * chartHeight;
      return Offset(x, y);
    });

    final line = Path()..moveTo(points.first.dx, points.first.dy);
    for (final point in points.skip(1)) {
      line.lineTo(point.dx, point.dy);
    }
    canvas.drawPath(
      line,
      Paint()
        ..color = color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );

    for (final point in points) {
      canvas.drawCircle(point, 4, Paint()..color = Colors.white);
      canvas.drawCircle(point, 2.5, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.checkIns != checkIns ||
      oldDelegate.wellbeing != wellbeing ||
      oldDelegate.examIndex != examIndex;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _DistributionCard extends StatelessWidget {
  const _DistributionCard({
    required this.title,
    required this.subtitle,
    required this.period,
  });

  final String title;
  final String subtitle;
  final String period;

  List<int> get values {
    if (period == 'Last 7 days') return const [42, 26, 17, 9, 6];
    if (period == 'Last 90 days') return const [31, 27, 20, 13, 9];
    return const [38, 27, 18, 11, 6];
  }

  static const _labels = [
    '0–7 days',
    '8–14 days',
    '15–21 days',
    '22–28 days',
    '29+ days',
  ];
  static const _colors = [
    AppTheme.navy,
    Color(0xFF42A879),
    Color(0xFF68B5A5),
    AppTheme.warning,
    Color(0xFFD8E1EA),
  ];

  @override
  Widget build(BuildContext context) {
    final distributionValues = values;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              SizedBox(
                width: 132,
                height: 132,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CustomPaint(
                      size: const Size(132, 132),
                      painter: _DonutPainter(
                        values: distributionValues,
                        colors: _colors,
                      ),
                    ),
                    const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '142',
                          style: TextStyle(
                            color: AppTheme.navy,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'students',
                          style: TextStyle(
                            color: AppTheme.mutedText,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(_labels.length, (index) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(
                              color: _colors[index],
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Expanded(
                            child: Text(
                              _labels[index],
                              style: const TextStyle(
                                color: AppTheme.mutedText,
                                fontSize: 11,
                              ),
                            ),
                          ),
                          Text(
                            '${distributionValues[index]}%',
                            style: const TextStyle(
                              color: AppTheme.navy,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DonutPainter extends CustomPainter {
  const _DonutPainter({required this.values, required this.colors});

  final List<int> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(10, 10, size.width - 20, size.height - 20);
    final total = values.fold<int>(0, (sum, value) => sum + value);
    var startAngle = -math.pi / 2;

    for (var index = 0; index < values.length; index++) {
      final sweepAngle = values[index] / total * math.pi * 2;
      canvas.drawArc(
        rect,
        startAngle,
        sweepAngle - 0.025,
        false,
        Paint()
          ..color = colors[index]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 18
          ..strokeCap = StrokeCap.butt,
      );
      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) => false;
}

class _ServiceNowArchitectureCard extends StatelessWidget {
  const _ServiceNowArchitectureCard();

  @override
  Widget build(BuildContext context) {
    return const AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Proposed ServiceNow workflow',
            style: TextStyle(
              color: AppTheme.navy,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'A future integration outline only. This app currently runs locally and is not connected to ServiceNow.',
            style: TextStyle(color: AppTheme.mutedText, height: 1.4),
          ),
          SizedBox(height: 16),
          Wrap(
            spacing: 24,
            runSpacing: 12,
            children: [
              _ArchitectureStep(
                title: 'Check-in schedule',
                detail: 'Flow Designer reminder',
              ),
              _ArchitectureStep(
                title: 'Pattern review',
                detail: 'Decision Table rules',
              ),
              _ArchitectureStep(
                title: 'Human follow-up',
                detail: 'Restricted counsellor task',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ArchitectureStep extends StatelessWidget {
  const _ArchitectureStep({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 205,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            detail,
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.title,
    required this.subtitle,
    required this.values,
    required this.labels,
    this.color = AppTheme.navy,
    this.secondaryValues,
    this.secondaryColor = const Color(0xFF42A879),
    this.seriesLabel = 'Response volume',
    this.secondaryLabel = 'Available slots',
    this.examMarker = false,
  });

  final String title;
  final String subtitle;
  final List<double> values;
  final List<String> labels;
  final Color color;
  final List<double>? secondaryValues;
  final Color secondaryColor;
  final String seriesLabel;
  final String secondaryLabel;
  final bool examMarker;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(color: AppTheme.mutedText, fontSize: 12),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(values.length, (index) {
                final value = values[index];
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (examMarker && index == 4)
                          const Text('Exams', style: TextStyle(fontSize: 9)),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: Tooltip(
                                    message:
                                        '${labels[index]} $seriesLabel: ${(value * 100).round()}%',
                                    child: Container(
                                      height: value * 105,
                                      decoration: BoxDecoration(
                                        color: color.withValues(alpha: 0.8),
                                        borderRadius:
                                            const BorderRadius.vertical(
                                              top: Radius.circular(7),
                                            ),
                                      ),
                                    ),
                                  ),
                                ),
                                if (secondaryValues != null)
                                  Expanded(
                                    child: Tooltip(
                                      message:
                                          '${labels[index]} $secondaryLabel: ${(secondaryValues![index] * 100).round()}%',
                                      child: Container(
                                        height: secondaryValues![index] * 105,
                                        decoration: BoxDecoration(
                                          color: secondaryColor.withValues(
                                            alpha: 0.8,
                                          ),
                                          borderRadius:
                                              const BorderRadius.vertical(
                                                top: Radius.circular(7),
                                              ),
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          labels[index],
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _ChartLegend(color: color, label: seriesLabel),
              if (secondaryValues != null) ...[
                const SizedBox(width: 14),
                _ChartLegend(color: secondaryColor, label: secondaryLabel),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
