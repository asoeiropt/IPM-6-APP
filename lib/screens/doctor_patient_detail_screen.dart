import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../app_data.dart';
import 'doctor_chat_screen.dart';
import 'doctor_dashboard.dart';

class DoctorPatientDetailScreen extends StatefulWidget {
  final String docId;
  final Map<String, dynamic> appointmentData;
  final VoidCallback onReschedulePressed;

  const DoctorPatientDetailScreen({
    super.key,
    required this.docId,
    required this.appointmentData,
    required this.onReschedulePressed,
  });

  @override
  State<DoctorPatientDetailScreen> createState() =>
      _DoctorPatientDetailScreenState();
}

class _DoctorPatientDetailScreenState extends State<DoctorPatientDetailScreen> {
  int _selectedRangeIndex = 0; // 0 = 1D, 1 = 3D, 2 = 1M

  Map<String, dynamic> get _summary {
    final nested = widget.appointmentData['clinicalSummary'];
    if (nested is Map<String, dynamic>) return nested;
    return widget.appointmentData;
  }

  String get _patientName =>
      (widget.appointmentData['patientName'] ?? tr('Paciente', 'Patient'))
          .toString();

  String get _patientId =>
      (widget.appointmentData['patientId'] ?? widget.docId).toString();

  String get _initials =>
      (widget.appointmentData['initials'] ?? 'P').toString();

  List<double> _buildSeriesForRange(List<double> baseSeries) {
    final List<double> seed = baseSeries.isNotEmpty
        ? baseSeries
        : (_patientName.contains('Maria')
            ? [142, 155, 168, 160, 148, 134, 121, 115, 118, 126, 132, 129]
            : [110, 118, 135, 152, 144, 128, 112, 98, 92, 104, 116, 122]);

    if (_selectedRangeIndex == 0) return seed; // 1D
    if (_selectedRangeIndex == 1) {
      return [
        ...seed.map((v) => (v - 8).clamp(55.0, 280.0)),
        ...seed.map((v) => (v + 12).clamp(55.0, 280.0)),
        ...seed,
      ];
    }
    return [
      148, 152, 141, 136, 160, 155, 138, 129, 133, 145,
      139, 127, 122, 131, 140, 134, 125, 119, 126, 122,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isHighContrast ? Colors.black : const Color(0xFF090C10);
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final mainTextColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.white;
    final subTextColor = isHighContrast ? Colors.white70 : Colors.white54;
    final accent =
        isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF);
    final borderColor =
        isHighContrast ? accent : Colors.white.withOpacity(0.08);

    final rawSeries = _summary['recentGlucoseSeries'];
    final List<double> parsedSeries = [];
    if (rawSeries is List) {
      for (final item in rawSeries) {
        final val = double.tryParse(item.toString());
        if (val != null) parsedSeries.add(val);
      }
    }

    final displaySeries = _buildSeriesForRange(parsedSeries);
    final trendInfo = GlycemicRocTrend.fromPoints(
      parsedSeries,
      rawArrow: _summary['trendArrow']?.toString(),
    );

    final String lastGlucose =
        (_summary['lastGlucose'] ?? displaySeries.last.round()).toString();
    final String tir =
        _summary['tirPercent'] != null ? '${_summary['tirPercent']}%' : '74%';
    final String hypos = (_summary['recentHypos'] ?? '0').toString();
    final String highBolus = (_summary['highBolusCount'] ?? '0').toString();
    final String contextNote = (_summary['contextNote'] ??
            tr('Sem nota de contexto registada', 'No context note recorded'))
        .toString();

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: mainTextColor),
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: accent.withOpacity(0.2),
              child: Text(
                _initials,
                style: TextStyle(
                    color: accent, fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _patientName,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: mainTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 19),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DoctorChatScreen(
                    patientName: _patientName,
                    patientInitials: _initials,
                    patientId: _patientId,
                    initialMessages: const [],
                  ),
                ),
              );
            },
            icon: Icon(Icons.chat_bubble_outline, size: 18, color: accent),
            label: Text(
              tr('Chat', 'Chat'),
              style: TextStyle(color: accent, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('glucose_logs')
            .where('patientId', isEqualTo: _patientId)
            .limit(30)
            .snapshots(),
        builder: (context, snapshot) {
          final firestorePoints = <double>[];
          if (snapshot.hasData) {
            for (final d in snapshot.data!.docs) {
              final data = d.data() as Map<String, dynamic>;
              final g = double.tryParse((data['glucose'] ?? '').toString());
              if (g != null) firestorePoints.add(g);
            }
          }

          final chartValues = firestorePoints.length >= 2
              ? _buildSeriesForRange(firestorePoints)
              : displaySeries;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tr('Monitorização Contínua (CGM)',
                                  'Continuous Glucose (CGM)'),
                              style:
                                  TextStyle(color: subTextColor, fontSize: 13),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  '$lastGlucose mg/dL',
                                  style: TextStyle(
                                    color: mainTextColor,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '${trendInfo.symbol} ${trendInfo.localizedLabel()}',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        _buildRangeSelector(
                            accent, mainTextColor, subTextColor),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 230,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _GlucoseLineChartPainter(
                          values: chartValues,
                          lineColor: accent,
                          gridColor: Colors.white12,
                          labelColor: subTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: accent.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: accent.withOpacity(0.5)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tr('Faixa Alvo: 70 – 180 mg/dL',
                              'Target Range: 70 – 180 mg/dL'),
                          style: TextStyle(color: subTextColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: borderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr('Resumo Clínico & Consulta',
                          'Clinical Summary & Appointment'),
                      style: TextStyle(
                        color: mainTextColor,
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                            child: _statBox('TIR', tir, accent, mainTextColor,
                                subTextColor)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _statBox(
                                tr('Hipos', 'Hypos'),
                                hypos,
                                Colors.amberAccent,
                                mainTextColor,
                                subTextColor)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: _statBox(tr('Bólus ≥15U', 'Bolus ≥15U'),
                                highBolus, accent, mainTextColor, subTextColor)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${tr('Consulta', 'Appointment')}: ${widget.appointmentData['type'] ?? tr('Consulta', 'Appointment')} • ${widget.appointmentData['date'] ?? ''} (${widget.appointmentData['time'] ?? ''})',
                      style: TextStyle(color: mainTextColor, fontSize: 13.5),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${tr('Contexto', 'Context')}: $contextNote',
                      style: TextStyle(color: subTextColor, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          widget.onReschedulePressed();
                        },
                        icon: const Icon(Icons.calendar_month, size: 18),
                        label: Text(
                          tr('Remarcar Consulta', 'Reschedule Appointment'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isHighContrast
                              ? const Color(0xFFFFD600)
                              : const Color(0xFF3B82F6),
                          foregroundColor:
                              isHighContrast ? Colors.black : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildRangeSelector(
      Color accent, Color mainTextColor, Color subTextColor) {
    final labels = ['1D', '3D', '1M'];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(labels.length, (index) {
          final selected = _selectedRangeIndex == index;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedRangeIndex = index);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? accent : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                labels[index],
                style: TextStyle(
                  color: selected ? Colors.black : subTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _statBox(String label, String value, Color valueColor,
      Color mainTextColor, Color subTextColor) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value,
              style: TextStyle(
                  color: valueColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: subTextColor, fontSize: 11)),
        ],
      ),
    );
  }
}

class _GlucoseLineChartPainter extends CustomPainter {
  final List<double> values;
  final Color lineColor;
  final Color gridColor;
  final Color labelColor;

  _GlucoseLineChartPainter({
    required this.values,
    required this.lineColor,
    required this.gridColor,
    required this.labelColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    const double minY = 40.0;
    const double maxY = 260.0;
    const double leftPad = 36.0;
    const double rightPad = 12.0;
    const double topPad = 10.0;
    const double bottomPad = 20.0;

    final chartWidth = size.width - leftPad - rightPad;
    final chartHeight = size.height - topPad - bottomPad;

    double yFor(double glucose) {
      final norm = ((glucose - minY) / (maxY - minY)).clamp(0.0, 1.0);
      return topPad + chartHeight * (1.0 - norm);
    }

    final targetPaint = Paint()..color = lineColor.withOpacity(0.10);
    final topTarget = yFor(180);
    final bottomTarget = yFor(70);
    canvas.drawRect(
      Rect.fromLTRB(leftPad, topTarget, leftPad + chartWidth, bottomTarget),
      targetPaint,
    );

    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;

    for (final level in [70.0, 140.0, 180.0, 240.0]) {
      final y = yFor(level);
      canvas.drawLine(
          Offset(leftPad, y), Offset(leftPad + chartWidth, y), gridPaint);

      final tp = TextPainter(
        text: TextSpan(
          text: '${level.toInt()}',
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    final path = Path();
    final stepX = chartWidth / (values.length - 1);

    for (int i = 0; i < values.length; i++) {
      final x = leftPad + stepX * i;
      final y = yFor(values[i]);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()..color = lineColor;
    for (int i = 0; i < values.length; i++) {
      final x = leftPad + stepX * i;
      final y = yFor(values[i]);
      canvas.drawCircle(
          Offset(x, y), i == values.length - 1 ? 4.5 : 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _GlucoseLineChartPainter oldDelegate) {
    return oldDelegate.values != values || oldDelegate.lineColor != lineColor;
  }
}