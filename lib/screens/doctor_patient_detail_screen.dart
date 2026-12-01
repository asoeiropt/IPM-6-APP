import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  String _selectedMainTime = '7d';
  String _selectedTrendTime = '7d';

  double minX = 0;
  double maxX = 6;
  double _baseMinX = 0;
  double _baseMaxX = 6;
  double _baseFocalX = 0;

  bool get _isZoomed => (minX > 0.05 || maxX < 5.95);

  void _resetZoom() {
    HapticFeedback.selectionClick();
    setState(() {
      minX = 0;
      maxX = 6;
    });
  }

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

  bool get _isMaria => _patientName.toLowerCase().contains('maria');

  Color get _clinicalAccent =>
      isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF);

  // --- SELETOR DE JANELA TEMPORAL ---
  Widget _buildMainTimeSelector() {
    final times = ['3h', '6h', '12h', '24h', '7d'];
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.08);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 1),
      ),
      child: Row(
        children: times.map((t) {
          final isSelected = _selectedMainTime == t;
          final textColor = isSelected
              ? Colors.black
              : (isHighContrast ? Colors.white : Colors.white60);

          return Expanded(
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                setState(() {
                  _selectedMainTime = t;
                  if (t == '24h' || t == '7d') {
                    _selectedTrendTime = t;
                  }
                  minX = 0;
                  maxX = 6;
                });
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: isSelected ? _clinicalAccent : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    t,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  List<FlSpot> _getSpotsForLineChart() {
    final rawSeries = _summary['recentGlucoseSeries'];
    if (rawSeries is List && rawSeries.length >= 2) {
      final parsed = <double>[];
      for (final item in rawSeries) {
        final v = double.tryParse(item.toString());
        if (v != null) parsed.add(v.clamp(50.0, 220.0));
      }
      if (parsed.length >= 2) {
        final take =
            parsed.length > 7 ? parsed.sublist(parsed.length - 7) : parsed;
        return List.generate(
          take.length,
          (i) => FlSpot(i * (6.0 / (take.length - 1)), take[i]),
        );
      }
    }

    if (_selectedTrendTime == '24h') {
      return _isMaria
          ? const [
              FlSpot(0, 118),
              FlSpot(1, 148),
              FlSpot(2, 186),
              FlSpot(3, 152),
              FlSpot(4, 134),
              FlSpot(5, 140),
              FlSpot(6, 129),
            ]
          : const [
              FlSpot(0, 95),
              FlSpot(1, 130),
              FlSpot(2, 66),
              FlSpot(3, 145),
              FlSpot(4, 110),
              FlSpot(5, 160),
              FlSpot(6, 125),
            ];
    } else if (_selectedTrendTime == '30d') {
      return _isMaria
          ? const [
              FlSpot(0, 142),
              FlSpot(1, 155),
              FlSpot(2, 138),
              FlSpot(3, 150),
              FlSpot(4, 162),
              FlSpot(5, 136),
              FlSpot(6, 128),
            ]
          : const [
              FlSpot(0, 130),
              FlSpot(1, 145),
              FlSpot(2, 120),
              FlSpot(3, 140),
              FlSpot(4, 155),
              FlSpot(5, 135),
              FlSpot(6, 120),
            ];
    }

    return _isMaria
        ? const [
            FlSpot(0, 125),
            FlSpot(1, 140),
            FlSpot(2, 184),
            FlSpot(3, 170),
            FlSpot(4, 146),
            FlSpot(5, 132),
            FlSpot(6, 129),
          ]
        : const [
            FlSpot(0, 110),
            FlSpot(1, 122),
            FlSpot(2, 118),
            FlSpot(3, 165),
            FlSpot(4, 150),
            FlSpot(5, 115),
            FlSpot(6, 130),
          ];
  }

  Widget _getBottomTitlesForLineChart(double value, TitleMeta meta) {
    if (value % 1 != 0) return const SizedBox();
    final int index = value.toInt();
    if (index < 0 || index > 6) return const SizedBox();

    String text = '';
    if (_selectedTrendTime == '24h') {
      const labels = ['12AM', '4AM', '8AM', '12PM', '4PM', '8PM', '11PM'];
      text = labels[index];
    } else if (_selectedTrendTime == '30d') {
      const labels = ['1', '5', '10', '15', '20', '25', '30'];
      text = labels[index];
    } else {
      final labels = isPortuguese
          ? ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom']
          : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
      text = labels[index];
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8.0),
      child: Text(
        text,
        style: TextStyle(
          color: isHighContrast ? Colors.white : Colors.white54,
          fontSize: 11,
        ),
      ),
    );
  }

  Widget _miniPill(String text) {
    final isSelected = _selectedTrendTime == text;

    return GestureDetector(
      onTap: () {
        HapticFeedback.selectionClick();
        setState(() {
          _selectedTrendTime = text;
          if (text == '24h' || text == '7d') {
            _selectedMainTime = text;
          }
          minX = 0;
          maxX = 6;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected ? _clinicalAccent : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: isSelected
                ? Colors.black
                : (isHighContrast ? Colors.white : Colors.white54),
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // --- GRÁFICO CGM CLÍNICO COM BANDA ALVO 70-180 mg/dL ---
  Widget _buildLineChartCard() {
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.08);
    final mainTextColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.white;
    final gridColor = isHighContrast
        ? Colors.white.withOpacity(0.3)
        : Colors.white.withOpacity(0.07);
    final bgColor = isHighContrast ? Colors.black : const Color(0xFF090C10);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 1),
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
                    tr('Perfil Ambulatório de Glicose (AGP / CGM)',
                        'Ambulatory Glucose Profile (AGP / CGM)'),
                    style: TextStyle(
                      color: mainTextColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    tr('Faixa Alvo Clínica: 70 – 180 mg/dL',
                        'Clinical Target Range: 70 – 180 mg/dL'),
                    style: TextStyle(color: _clinicalAccent, fontSize: 11.5),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isHighContrast
                        ? const Color(0xFFFFD600)
                        : Colors.white12,
                  ),
                ),
                child: Row(
                  children: [
                    _miniPill('24h'),
                    _miniPill('7d'),
                    _miniPill('30d'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, constraints) {
              final chartWidth =
                  (constraints.maxWidth - 36).clamp(100.0, 2000.0);

              return GestureDetector(
                onDoubleTap: _resetZoom,
                onScaleStart: (details) {
                  _baseMinX = minX;
                  _baseMaxX = maxX;
                  _baseFocalX = details.localFocalPoint.dx;
                },
                onScaleUpdate: (details) {
                  final baseSpan = _baseMaxX - _baseMinX;
                  if (baseSpan <= 0) return;

                  final newSpan = (baseSpan / details.scale).clamp(1.5, 6.0);
                  final center = (_baseMinX + _baseMaxX) / 2.0;

                  final dx = details.localFocalPoint.dx - _baseFocalX;
                  final panDelta = -(dx / chartWidth) * newSpan;

                  double nextMin = center - (newSpan / 2.0) + panDelta;
                  double nextMax = center + (newSpan / 2.0) + panDelta;

                  if (nextMin < 0) {
                    nextMin = 0;
                    nextMax = newSpan;
                  }
                  if (nextMax > 6) {
                    nextMax = 6;
                    nextMin = (6 - newSpan).clamp(0.0, 6.0);
                  }

                  setState(() {
                    minX = nextMin;
                    maxX = nextMax;
                  });
                },
                child: SizedBox(
                  height: 190,
                  child: LineChart(
                    LineChartData(
                      minY: 50,
                      maxY: 220,
                      minX: minX,
                      maxX: maxX,
                      clipData: const FlClipData.all(),
                      rangeAnnotations: RangeAnnotations(
                        horizontalRangeAnnotations: [
                          HorizontalRangeAnnotation(
                            y1: 70,
                            y2: 180,
                            color: _clinicalAccent.withOpacity(0.07),
                          ),
                        ],
                      ),
                      lineTouchData: LineTouchData(
                        touchSpotThreshold: 20,
                        handleBuiltInTouches: true,
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 10,
                        getDrawingHorizontalLine: (value) {
                          if (value == 70.0) {
                            return FlLine(
                              color: Colors.redAccent.withOpacity(0.55),
                              strokeWidth: 1.2,
                              dashArray: [5, 4],
                            );
                          }
                          if (value == 180.0) {
                            return FlLine(
                              color: Colors.amberAccent.withOpacity(0.55),
                              strokeWidth: 1.2,
                              dashArray: [5, 4],
                            );
                          }
                          return FlLine(
                            color: gridColor,
                            strokeWidth: isHighContrast ? 2 : 1,
                          );
                        },
                        checkToShowHorizontalLine: (value) =>
                            [70.0, 110.0, 140.0, 180.0].contains(value),
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 38,
                            interval: 10,
                            getTitlesWidget: (value, meta) {
                              if (![70.0, 110.0, 140.0, 180.0]
                                  .contains(value)) {
                                return const SizedBox();
                              }
                              Color lblColor = isHighContrast
                                  ? Colors.white
                                  : Colors.white60;
                              if (value == 70.0) lblColor = Colors.redAccent;
                              if (value == 180.0) lblColor = Colors.amberAccent;
                              return Text(
                                value.toInt().toString(),
                                style: TextStyle(
                                  color: lblColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: _getBottomTitlesForLineChart,
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _getSpotsForLineChart(),
                          isCurved: true,
                          curveSmoothness: 0.3,
                          color: _clinicalAccent,
                          barWidth: isHighContrast ? 4 : 2.8,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              Color dotColor = _clinicalAccent;
                              if (spot.y < 70) {
                                dotColor = Colors.redAccent;
                              } else if (spot.y > 180) {
                                dotColor = Colors.amberAccent;
                              }
                              final isLast =
                                  index == _getSpotsForLineChart().length - 1;
                              return FlDotCirclePainter(
                                radius: isLast ? 5 : 3.5,
                                color: dotColor,
                                strokeWidth: 1.5,
                                strokeColor: const Color(0xFF090C10),
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: !isHighContrast,
                            gradient: LinearGradient(
                              colors: [
                                _clinicalAccent.withOpacity(0.16),
                                Colors.transparent,
                              ],
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _legendDot(Colors.redAccent, '<70 Hipo'),
                  const SizedBox(width: 12),
                  _legendDot(_clinicalAccent, '70–180 Alvo'),
                  const SizedBox(width: 12),
                  _legendDot(Colors.amberAccent, '>180 Hiper'),
                ],
              ),
              if (_isZoomed)
                GestureDetector(
                  onTap: _resetZoom,
                  child: Text(
                    tr('Repor zoom', 'Reset zoom'),
                    style: TextStyle(
                      color: _clinicalAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label,
            style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }

  // --- INDICADORES MÉDICOS + BARRA DE DISTRIBUIÇÃO TIR ---
  Widget _buildClinicalMetricsCard() {
    final spots = _getSpotsForLineChart();
    final values = spots.map((s) => s.y).toList();
    final double mean = values.reduce((a, b) => a + b) / values.length;
    final int avgGlucose = _summary['lastGlucose'] != null
        ? (int.tryParse(_summary['lastGlucose'].toString()) ?? mean.round())
        : mean.round();

    final double variance = values
            .map((v) => math.pow(v - mean, 2))
            .reduce((a, b) => a + b) /
        values.length;
    final double cvPercent =
        mean > 0 ? (math.sqrt(variance) / mean) * 100.0 : 28.0;

    final int tirInt = _summary['tirPercent'] != null
        ? (int.tryParse(_summary['tirPercent'].toString()) ?? 82)
        : (_isMaria ? 76 : 82);
    final int hypoInt =
        int.tryParse((_summary['recentHypos'] ?? (_isMaria ? '3' : '4'))
                .toString()) ??
            4;
    final int hyperInt = (100 - tirInt - hypoInt).clamp(0, 100);
    final String gmiValue = ((avgGlucose + 46.7) / 28.7).toStringAsFixed(1);

    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.08);
    final mainTextColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.white;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _metricColumn(
                  tr('Glicemia Média', 'Mean Glucose'),
                  '$avgGlucose',
                  'mg/dL',
                  mainTextColor,
                ),
              ),
              Expanded(
                child: _metricColumn(
                  tr('GMI / HbA1c Est.', 'GMI / Est. HbA1c'),
                  gmiValue,
                  '%',
                  mainTextColor,
                ),
              ),
              Expanded(
                child: _metricColumn(
                  tr('Variabilidade (CV)', 'Variability (CV)'),
                  cvPercent.toStringAsFixed(0),
                  '% (alvo <36%)',
                  cvPercent <= 36 ? _clinicalAccent : Colors.amberAccent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                tr('Distribuição Tempo no Alvo (TIR)',
                    'Time in Range Distribution (TIR)'),
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                '$tirInt% ${tr('no alvo', 'in range')}',
                style: TextStyle(
                  color: _clinicalAccent,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              height: 12,
              child: Row(
                children: [
                  if (hypoInt > 0)
                    Expanded(
                      flex: hypoInt,
                      child: Container(color: Colors.redAccent),
                    ),
                  Expanded(
                    flex: tirInt,
                    child: Container(color: _clinicalAccent),
                  ),
                  if (hyperInt > 0)
                    Expanded(
                      flex: hyperInt,
                      child: Container(color: Colors.amberAccent),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('<70: $hypoInt%',
                  style:
                      const TextStyle(color: Colors.redAccent, fontSize: 11)),
              Text('70–180: $tirInt%',
                  style: TextStyle(color: _clinicalAccent, fontSize: 11)),
              Text('>180: $hyperInt%',
                  style:
                      const TextStyle(color: Colors.amberAccent, fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metricColumn(
      String label, String value, String unit, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(color: Colors.white54, fontSize: 11.5)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(value,
                style: TextStyle(
                    color: valueColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
            const SizedBox(width: 4),
            Flexible(
              child: Text(unit,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white54, fontSize: 10.5)),
            ),
          ],
        ),
      ],
    );
  }

  // --- GRÁFICO DE BARRAS (PADRÃO HORÁRIO) ---
  Widget _buildBarChartCard() {
    final barHeights = _getHeightsForBarChart();
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.08);
    final mainTextColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.white;
    final gridColor = isHighContrast
        ? Colors.white.withOpacity(0.3)
        : Colors.white.withOpacity(0.07);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(tr('Padrão Horário (24h)', 'Hourly Pattern (24h)'),
              style: TextStyle(
                  color: mainTextColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 20),
          SizedBox(
            height: 130,
            child: BarChart(
              BarChartData(
                maxY: 200,
                barTouchData: BarTouchData(
                  enabled: true,
                  handleBuiltInTouches: true,
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 10,
                  getDrawingHorizontalLine: (value) => FlLine(
                      color: gridColor, strokeWidth: isHighContrast ? 2 : 1),
                  checkToShowHorizontalLine: (value) =>
                      [70.0, 140.0, 180.0].contains(value),
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 10,
                      getTitlesWidget: (value, meta) {
                        if (![70.0, 140.0, 180.0].contains(value)) {
                          return const SizedBox();
                        }
                        return Text(value.toInt().toString(),
                            style: TextStyle(
                                color: isHighContrast
                                    ? Colors.white
                                    : Colors.white60,
                                fontSize: 10,
                                fontWeight: FontWeight.w600));
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        const labels = [
                          '12 AM',
                          '6 AM',
                          '12 PM',
                          '6 PM',
                          '12 AM'
                        ];
                        if (value.toInt() % 6 == 0 &&
                            value.toInt() ~/ 6 < labels.length) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(labels[value.toInt() ~/ 6],
                                style: TextStyle(
                                    color: isHighContrast
                                        ? Colors.white
                                        : Colors.white54,
                                    fontSize: 10)),
                          );
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(25, (index) {
                  final double val = barHeights[index].toDouble();
                  Color barColor = _clinicalAccent;
                  if (val < 70) {
                    barColor = Colors.redAccent;
                  } else if (val > 180) {
                    barColor = Colors.amberAccent;
                  }
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: val,
                        width: 6,
                        color: barColor,
                        borderRadius: BorderRadius.circular(3),
                      )
                    ],
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<int> _getHeightsForBarChart() {
    switch (_selectedMainTime) {
      case '3h':
        return [
          100, 105, 110, 120, 115, 110, 105, 100, 95, 105, 115, 125, 135, 140,
          130, 120, 110, 105, 100, 95, 105, 115, 120, 110, 105
        ];
      case '6h':
        return [
          90, 98, 108, 118, 125, 132, 128, 120, 112, 104, 98, 92, 96, 105, 115,
          126, 136, 130, 122, 114, 106, 100, 108, 112, 106
        ];
      case '12h':
        return [
          80, 90, 100, 110, 130, 140, 135, 125, 115, 105, 95, 85, 90, 100, 110,
          120, 130, 125, 115, 105, 95, 85, 90, 100, 110
        ];
      case '24h':
        return [
          75, 82, 92, 108, 118, 134, 126, 112, 138, 128, 116, 102, 96, 104, 114,
          124, 142, 132, 118, 140, 126, 112, 128, 114, 102
        ];
      default:
        return [
          70, 85, 95, 110, 105, 120, 115, 100, 145, 120, 110, 95, 100, 105, 115,
          125, 140, 120, 110, 145, 125, 110, 135, 110, 105
        ];
    }
  }

  Widget _buildAppointmentCard({
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
    required GlycemicRocTrend trendInfo,
    required String contextNote,
  }) {
    final int recentHypos =
        int.tryParse((_summary['recentHypos'] ?? '0').toString()) ?? 0;
    final int highBolusCount =
        int.tryParse((_summary['highBolusCount'] ?? '0').toString()) ?? 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            tr('Detalhes da Consulta & Notas', 'Appointment Details & Notes'),
            style: TextStyle(
              color: mainTextColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${tr('Tipo', 'Type')}: ${widget.appointmentData['type'] ?? tr('Consulta', 'Appointment')}',
            style: TextStyle(color: mainTextColor, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            '${tr('Data e Hora', 'Date & Time')}: ${widget.appointmentData['date'] ?? '--'} • ${widget.appointmentData['time'] ?? '--'}',
            style: TextStyle(color: subTextColor, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            '${tr('Tendência ROC', 'ROC Trend')}: ${trendInfo.symbol} ${trendInfo.localizedLabel()} • ${tr('Hipos', 'Hypos')}: $recentHypos • ${tr('Bólus ≥15U', 'Bolus ≥15U')}: $highBolusCount',
            style: TextStyle(color: subTextColor, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            '${tr('Contexto', 'Context')}: $contextNote',
            style: TextStyle(color: mainTextColor, fontSize: 13),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                widget.onReschedulePressed();
              },
              icon: const Icon(Icons.edit_calendar, size: 18),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isHighContrast ? Colors.black : const Color(0xFF090C10);
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final mainTextColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.white;
    final subTextColor = isHighContrast ? Colors.white70 : Colors.white54;
    final borderColor = isHighContrast
        ? _clinicalAccent
        : Colors.white.withOpacity(0.08);

    final trendInfo = GlycemicRocTrend.fromPoints(
      const [],
      rawArrow: _summary['trendArrow']?.toString(),
    );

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
              backgroundColor: _clinicalAccent.withOpacity(0.2),
              child: Text(
                _initials,
                style: TextStyle(
                    color: _clinicalAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 13),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _patientName,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: mainTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18),
                  ),
                  Text(
                    tr('Diabetes Tipo 1 • Ficha Clínica',
                        'Type 1 Diabetes • Clinical Record'),
                    style: TextStyle(color: subTextColor, fontSize: 11),
                  ),
                ],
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
            icon: Icon(Icons.chat_bubble_outline,
                size: 18, color: _clinicalAccent),
            label: Text(
              tr('Chat', 'Chat'),
              style: TextStyle(
                  color: _clinicalAccent, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final appointmentCard = _buildAppointmentCard(
            cardColor: cardColor,
            borderColor: borderColor,
            mainTextColor: mainTextColor,
            subTextColor: subTextColor,
            trendInfo: trendInfo,
            contextNote: contextNote,
          );

          if (kIsWeb && constraints.maxWidth >= 900) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 7,
                    child: ListView(
                      children: [
                        _buildMainTimeSelector(),
                        const SizedBox(height: 16),
                        _buildLineChartCard(),
                        const SizedBox(height: 16),
                        _buildClinicalMetricsCard(),
                        const SizedBox(height: 16),
                        _buildBarChartCard(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    flex: 5,
                    child: appointmentCard,
                  ),
                ],
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMainTimeSelector(),
              const SizedBox(height: 16),
              _buildLineChartCard(),
              const SizedBox(height: 16),
              _buildClinicalMetricsCard(),
              const SizedBox(height: 16),
              _buildBarChartCard(),
              const SizedBox(height: 16),
              appointmentCard,
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}