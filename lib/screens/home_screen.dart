import 'dart:ui';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/services.dart';
import 'trends_screen.dart';
import 'medication_screen.dart';
import 'activity_screen.dart';
import 'report_screen.dart';
import '../app_data.dart';
import '../adaptive_glass.dart';

class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String _currentIOB = "0.0";

  double _currentGlucose = 0;
  double _trendValue = 0;
  final List<FlSpot> _realSpots = [];
  final List<FlSpot> _forecastSpots = [];
  double _forecastTarget = 0;
  bool _hasActiveInsulin = false;
  double _maxX = 10;

  @override
  void initState() {
    super.initState();
    appDataVersion.addListener(_onAppDataChanged);
    _refreshData();
  }

  @override
  void dispose() {
    appDataVersion.removeListener(_onAppDataChanged);
    super.dispose();
  }

  void _onAppDataChanged() {
    if (mounted) {
      _refreshData();
    }
  }

  void _refreshData() {
    if (globalGlucose.isEmpty) {
      final now = DateTime.now();
      globalGlucose = [
        {'time': now.subtract(const Duration(minutes: 60)).toIso8601String(), 'value': 110.0},
        {'time': now.subtract(const Duration(minutes: 50)).toIso8601String(), 'value': 115.0},
        {'time': now.subtract(const Duration(minutes: 40)).toIso8601String(), 'value': 130.0},
        {'time': now.subtract(const Duration(minutes: 30)).toIso8601String(), 'value': 145.0},
        {'time': now.subtract(const Duration(minutes: 20)).toIso8601String(), 'value': 135.0},
        {'time': now.subtract(const Duration(minutes: 10)).toIso8601String(), 'value': 115.0},
        {'time': now.toIso8601String(), 'value': 112.0},
      ];
    }

    _realSpots.clear();
    for (int i = 0; i < globalGlucose.length; i++) {
      _realSpots.add(FlSpot(i.toDouble(), (globalGlucose[i]['value'] as num).toDouble()));
    }

    _currentGlucose = _realSpots.last.y;

    if (_realSpots.length > 1) {
      _trendValue = _currentGlucose - _realSpots.first.y;
    }

    double currentIob = calculateIOB();
    double expectedDrop = currentIob * globalIsf;
    double forecastTarget = _currentGlucose - expectedDrop;

    if (forecastTarget < 40) forecastTarget = 40;

    _forecastSpots.clear();
    double lastIndex = (_realSpots.length - 1).toDouble();
    _forecastSpots.add(FlSpot(lastIndex, _currentGlucose));

    int forecastSteps = 4;
    double stepDrop = (_currentGlucose - forecastTarget) / forecastSteps;

    for (int i = 1; i <= forecastSteps; i++) {
      _forecastSpots.add(FlSpot(lastIndex + i, _currentGlucose - (stepDrop * i)));
    }

    _maxX = lastIndex + forecastSteps;

    setState(() {
      _currentIOB = currentIob.toStringAsFixed(1);
      _hasActiveInsulin = currentIob > 0.1;
      _forecastTarget = forecastTarget;
    });
  }

  Widget _buildGlucoseChart({
    required double height,
    required Color chartRealColor,
    required Color chartForecastColor,
    required Color gridLineColor,
    required Color mainTextColor,
    required Color bgColor,
  }) {
    return SizedBox(
      height: height,
      child: _realSpots.isEmpty
          ? const SizedBox()
          : LineChart(
              LineChartData(
                minY: 40,
                maxY: 220,
                minX: 0,
                maxX: _maxX,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    if (value == 70 || value == 180) {
                      return FlLine(
                          color: gridLineColor,
                          strokeWidth: isHighContrast ? 2 : 1,
                          dashArray: [4, 4]);
                    }
                    return const FlLine(color: Colors.transparent);
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      getTitlesWidget: (value, meta) {
                        if (value == 70 || value == 180) {
                          return Text(value.toInt().toString(),
                              style: TextStyle(
                                  color: mainTextColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold));
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _realSpots,
                    isCurved: true,
                    curveSmoothness: 0.4,
                    color: chartRealColor,
                    barWidth: isHighContrast ? 4 : 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, barData) => spot.x == _realSpots.last.x,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                          radius: 6,
                          color: chartRealColor,
                          strokeWidth: 3,
                          strokeColor: bgColor),
                    ),
                    belowBarData: BarAreaData(
                      show: !isHighContrast,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [chartRealColor.withOpacity(0.25), Colors.transparent],
                      ),
                    ),
                  ),
                  LineChartBarData(
                    spots: _forecastSpots,
                    isCurved: true,
                    curveSmoothness: 0.4,
                    color: chartForecastColor,
                    barWidth: isHighContrast ? 4 : 3,
                    isStrokeCapRound: true,
                    dashArray: [8, 6],
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, barData) => spot.x == _forecastSpots.last.x,
                      getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                          radius: 4,
                          color: isHighContrast ? bgColor : Colors.transparent,
                          strokeWidth: 2,
                          strokeColor: chartForecastColor),
                    ),
                    belowBarData: BarAreaData(show: false),
                  ),
                ],
              ),
            ),
    );
  }

  List<Widget> _buildMetricCards({bool colorfulWeb = false}) {
    return [
      _buildMetricCard(
        title: tr('Tempo no Alvo', 'Time in Range'),
        value: '82%',
        subtitle: '70–180 mg/dL',
        icon: Icons.access_time,
        accentColor: const Color(0xFF2DD4BF),
        colorfulWeb: colorfulWeb,
        onTap: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => const TrendsScreen()));
        },
      ),
      _buildMetricCard(
        title: tr('Insulina Ativa', 'Active Insulin'),
        value: '$_currentIOB U',
        subtitle: tr('IOB dos registos', 'IOB based on logs'),
        icon: Icons.water_drop_outlined,
        accentColor: const Color(0xFFF43F5E),
        colorfulWeb: colorfulWeb,
        onTap: () {
          Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const MedicationScreen()))
              .then((_) {
            _refreshData();
          });
        },
      ),
      _buildMetricCard(
        title: tr('Atividade', 'Activity'),
        value: '4,280',
        subtitle: tr('passos', 'steps'),
        icon: Icons.local_fire_department,
        accentColor: const Color(0xFF3B82F6),
        colorfulWeb: colorfulWeb,
        onTap: () {
          Navigator.push(context,
              MaterialPageRoute(builder: (context) => const ActivityScreen()));
        },
      ),
      _buildMetricCard(
        title: tr('Relatório Semanal', 'Weekly Report'),
        value: tr('Análise', 'Insights'),
        subtitle: tr('& padrões', '& patterns'),
        icon: Icons.insert_drive_file_outlined,
        accentColor: const Color(0xFFF59E0B),
        colorfulWeb: colorfulWeb,
        onTap: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => const ReportScreen()));
        },
      ),
    ];
  }

  Widget _buildNextMedicationCard({
    required Color mainTextColor,
    required Color subTextColor,
    bool colorfulWeb = false,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
            context, MaterialPageRoute(builder: (context) => const MedicationScreen()));
      },
      child: _buildGlassOrSolidWrapper(
        borderRadius: 24,
        tintColors: [
          const Color(0xFF3B82F6).withOpacity(0.18),
          const Color(0xFF141923).withOpacity(0.85),
        ],
        gradient: colorfulWeb
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  const Color(0xFF3B82F6).withOpacity(0.28),
                  const Color(0xFF8B5CF6).withOpacity(0.18),
                  const Color(0xFF141923),
                ],
              )
            : null,
        solidColor: const Color(0xFF141923),
        borderColor: isHighContrast
            ? const Color(0xFFFFD600)
            : (colorfulWeb
                ? const Color(0xFF3B82F6).withOpacity(0.45)
                : Colors.white.withOpacity(0.08)),
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isHighContrast
                    ? Colors.transparent
                    : (colorfulWeb
                        ? const Color(0xFF3B82F6).withOpacity(0.28)
                        : const Color(0xFF3B82F6).withOpacity(0.15)),
                shape: BoxShape.circle,
                border: isHighContrast
                    ? Border.all(color: const Color(0xFFFFD600))
                    : (colorfulWeb
                        ? Border.all(color: const Color(0xFF60A5FA).withOpacity(0.5))
                        : null),
              ),
              child: Icon(Icons.medication_outlined,
                  color: isHighContrast
                      ? const Color(0xFFFFD600)
                      : const Color(0xFF60A5FA),
                  size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Próxima medicação', 'Next medication'),
                      style: TextStyle(
                          color: mainTextColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(tr('Metformina 500mg', 'Metformin 500mg'),
                      style: TextStyle(
                          color: colorfulWeb ? Colors.white : subTextColor,
                          fontSize: 14)),
                  const SizedBox(height: 2),
                  Text(tr('Hoje • 8:00 AM', 'Today • 8:00 AM'),
                      style: TextStyle(
                          color: isHighContrast
                              ? Colors.white
                              : (colorfulWeb
                                  ? const Color(0xFF93C5FD)
                                  : Colors.white54),
                          fontSize: 12,
                          fontWeight: colorfulWeb ? FontWeight.w600 : FontWeight.normal)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isHighContrast
                    ? Colors.transparent
                    : (colorfulWeb
                        ? const Color(0xFF3B82F6).withOpacity(0.25)
                        : Colors.white.withOpacity(0.06)),
                shape: BoxShape.circle,
                border: isHighContrast ? Border.all(color: Colors.white) : null,
              ),
              child: Icon(Icons.chevron_right,
                  color: isHighContrast ? const Color(0xFFFFD600) : Colors.white,
                  size: 20),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildWebLayout({
    required Color bgColor,
    required Color mainTextColor,
    required Color subTextColor,
    required Color chartRealColor,
    required Color chartForecastColor,
    required Color gridLineColor,
    required Color trendColor,
    required IconData trendIcon,
    required String trendPrefix,
    required String aiForecastText,
  }) {
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : chartRealColor.withOpacity(0.28);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(28, 16, 28, 110),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // COLUNA ESQUERDA: Glicemia + Gráfico CGM + Previsão IA
              Expanded(
                flex: 6,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isHighContrast ? Colors.black : null,
                    gradient: isHighContrast
                        ? null
                        : LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              const Color(0xFF141D2B),
                              const Color(0xFF141923),
                              chartRealColor.withOpacity(0.08),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: borderColor,
                      width: isHighContrast ? 2 : 1.2,
                    ),
                    boxShadow: isHighContrast
                        ? null
                        : [
                            BoxShadow(
                              color: chartRealColor.withOpacity(0.08),
                              blurRadius: 28,
                              offset: const Offset(0, 12),
                            ),
                          ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 9,
                                height: 9,
                                decoration: BoxDecoration(
                                  color: chartRealColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: chartRealColor.withOpacity(0.7),
                                      blurRadius: 8,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(tr('Glicemia', 'Glucose'),
                                  style: TextStyle(
                                      color: mainTextColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: isHighContrast
                                  ? Colors.transparent
                                  : chartRealColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                                tr('Atualizado agora mesmo', 'Updated just now'),
                                style: TextStyle(
                                    color: isHighContrast
                                        ? Colors.white
                                        : chartRealColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          GestureDetector(
                            onLongPress: () {
                              HapticFeedback.heavyImpact();
                              triggerHypoAlert();
                            },
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text('${_currentGlucose.toInt()}',
                                    style: TextStyle(
                                        color: mainTextColor,
                                        fontSize: 68,
                                        fontWeight: FontWeight.w900,
                                        height: 1.0,
                                        letterSpacing: 1.5)),
                                const SizedBox(width: 8),
                                Text('mg/dL',
                                    style: TextStyle(
                                        color: subTextColor, fontSize: 16)),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: isHighContrast
                                  ? Colors.transparent
                                  : trendColor.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isHighContrast
                                    ? trendColor
                                    : trendColor.withOpacity(0.45),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(trendIcon, color: trendColor, size: 14),
                                const SizedBox(width: 6),
                                Text('$trendPrefix${_trendValue.toInt()} mg/dL ',
                                    style: TextStyle(
                                        color: trendColor,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold)),
                                Text(tr('vs. última hora', 'vs. last hour'),
                                    style: TextStyle(
                                        color: subTextColor, fontSize: 12.5)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildGlucoseChart(
                        height: 210,
                        chartRealColor: chartRealColor,
                        chartForecastColor: chartForecastColor,
                        gridLineColor: gridLineColor,
                        mainTextColor: mainTextColor,
                        bgColor: bgColor,
                      ),
                      const SizedBox(height: 18),
                      _buildGlassOrSolidWrapper(
                        borderRadius: 14,
                        tintColors: [
                          chartForecastColor.withOpacity(0.18),
                          chartForecastColor.withOpacity(0.08),
                        ],
                        gradient: isHighContrast
                            ? null
                            : LinearGradient(
                                colors: [
                                  chartForecastColor.withOpacity(0.24),
                                  const Color(0xFF8B5CF6).withOpacity(0.16),
                                ],
                              ),
                        solidColor: isHighContrast
                            ? Colors.black
                            : chartForecastColor.withOpacity(0.16),
                        borderColor: isHighContrast
                            ? Colors.white
                            : chartForecastColor.withOpacity(0.45),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Row(
                          children: [
                            Icon(Icons.auto_awesome,
                                color: chartForecastColor, size: 17),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(aiForecastText,
                                  style: TextStyle(
                                      color: chartForecastColor,
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),

              // COLUNA DIREITA: 4 Indicadores coloridos (2x2) + Próxima Medicação
              Expanded(
                flex: 5,
                child: Column(
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 1.4,
                      children: _buildMetricCards(colorfulWeb: true),
                    ),
                    const SizedBox(height: 16),
                    _buildNextMedicationCard(
                      mainTextColor: mainTextColor,
                      subTextColor: subTextColor,
                      colorfulWeb: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isHighContrast ? Colors.black : const Color(0xFF090C10);
    final mainTextColor = isHighContrast ? const Color(0xFFFFD600) : Colors.white;
    final subTextColor = isHighContrast ? Colors.white : Colors.white70;

    final chartRealColor = isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF);
    final chartForecastColor = isHighContrast ? Colors.white : const Color(0xFFE81CFF);
    final gridLineColor = isHighContrast ? Colors.white.withOpacity(0.5) : Colors.white.withOpacity(0.15);

    bool isTrendDown = _trendValue <= 0;
    Color trendColor = isHighContrast
        ? (isTrendDown ? Colors.white : const Color(0xFFFFD600))
        : (isTrendDown ? Colors.tealAccent : Colors.orangeAccent);
    IconData trendIcon = isTrendDown ? Icons.arrow_downward : Icons.arrow_upward;
    String trendPrefix = _trendValue > 0 ? '+' : '';

    final String aiForecastText = _hasActiveInsulin
        ? tr(
            'Previsão IA: Queda para ${_forecastTarget.toInt()} mg/dL',
            'AI Forecast: Drop to ${_forecastTarget.toInt()} mg/dL',
          )
        : tr(
            'Previsão IA: Estável (Sem insulina ativa)',
            'AI Forecast: Stable (No active insulin)',
          );

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (kIsWeb && constraints.maxWidth >= 700) {
              return _buildWebLayout(
                bgColor: bgColor,
                mainTextColor: mainTextColor,
                subTextColor: subTextColor,
                chartRealColor: chartRealColor,
                chartForecastColor: chartForecastColor,
                gridLineColor: gridLineColor,
                trendColor: trendColor,
                trendIcon: trendIcon,
                trendPrefix: trendPrefix,
                aiForecastText: aiForecastText,
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 20),
                  Text(tr('Glicemia', 'Glucose'),
                      style: TextStyle(color: mainTextColor, fontSize: 18, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),

                  // --- TRUQUE DE APRESENTAÇÃO (ACIONA NOTIFICAÇÃO) ---
                  GestureDetector(
                    onLongPress: () {
                      HapticFeedback.heavyImpact();
                      triggerHypoAlert();
                      debugPrint("Notificação Preditiva Disparada!");
                    },
                    child: Text('${_currentGlucose.toInt()}',
                        style: TextStyle(
                            color: mainTextColor,
                            fontSize: 80,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                            letterSpacing: 2)),
                  ),

                  Text('mg/dL', style: TextStyle(color: subTextColor, fontSize: 16)),
                  const SizedBox(height: 16),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                            color: isHighContrast ? Colors.transparent : trendColor.withOpacity(0.2),
                            shape: BoxShape.circle,
                            border: isHighContrast ? Border.all(color: trendColor) : null),
                        child: Icon(trendIcon, color: trendColor, size: 14),
                      ),
                      const SizedBox(width: 8),
                      Text('$trendPrefix${_trendValue.toInt()} mg/dL ',
                          style: TextStyle(color: trendColor, fontSize: 14, fontWeight: FontWeight.bold)),
                      Text(tr('vs. última hora', 'vs. last hour'),
                          style: TextStyle(color: subTextColor, fontSize: 14)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(tr('Atualizado agora mesmo', 'Updated just now'),
                      style: TextStyle(color: subTextColor, fontSize: 13)),
                  const SizedBox(height: 24),

                  _buildGlucoseChart(
                    height: 120,
                    chartRealColor: chartRealColor,
                    chartForecastColor: chartForecastColor,
                    gridLineColor: gridLineColor,
                    mainTextColor: mainTextColor,
                    bgColor: bgColor,
                  ),
                  const SizedBox(height: 12),

                  // --- CARTÃO DE PREVISÃO IA (DESTAQUE PRIMÁRIO) ---
                  _buildGlassOrSolidWrapper(
                    borderRadius: 14,
                    tintColors: [
                      chartForecastColor.withOpacity(0.18),
                      chartForecastColor.withOpacity(0.08),
                    ],
                    solidColor: isHighContrast ? Colors.black : chartForecastColor.withOpacity(0.12),
                    borderColor: isHighContrast
                        ? Colors.white
                        : (isIosLiquidGlass
                            ? Colors.white.withOpacity(0.25)
                            : chartForecastColor.withOpacity(0.35)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, color: chartForecastColor, size: 16),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(aiForecastText,
                              style: TextStyle(
                                  color: chartForecastColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // --- CARTÕES SECUNDÁRIOS COM SUPERFÍCIE COESA ---
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.15,
                    children: _buildMetricCards(),
                  ),
                  const SizedBox(height: 16),

                  // --- CARTÃO PRÓXIMA MEDICAÇÃO ---
                  _buildNextMedicationCard(
                    mainTextColor: mainTextColor,
                    subTextColor: subTextColor,
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Aplica vidro translúcido tingido APENAS no iPhone (isIosLiquidGlass),
  /// mantendo exatamente o design sólido no Android, Web e Alto Contraste.
  Widget _buildGlassOrSolidWrapper({
    required Widget child,
    required double borderRadius,
    required List<Color> tintColors,
    Gradient? gradient,
    Color? solidColor,
    Color? borderColor,
    required EdgeInsetsGeometry padding,
  }) {
    if (!isIosLiquidGlass) {
      return Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: isHighContrast ? Colors.black : (gradient == null ? solidColor : null),
          gradient: isHighContrast ? null : gradient,
          borderRadius: BorderRadius.circular(borderRadius),
          border: isHighContrast
              ? Border.all(color: const Color(0xFFFFD600), width: 2)
              : (borderColor != null
                  ? Border.all(color: borderColor, width: 1)
                  : null),
        ),
        child: child,
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: tintColors,
            ),
            border: Border.all(
              color: Colors.white.withOpacity(0.22),
              width: 1.2,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color accentColor,
    bool colorfulWeb = false,
    VoidCallback? onTap,
  }) {
    final Color effectiveAccent =
        isHighContrast ? const Color(0xFFFFD600) : accentColor;

    return GestureDetector(
      onTap: onTap,
      child: _buildGlassOrSolidWrapper(
        borderRadius: 20,
        tintColors: [
          const Color(0xFF141923).withOpacity(0.85),
          const Color(0xFF090C10).withOpacity(0.75),
        ],
        gradient: colorfulWeb
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  effectiveAccent.withOpacity(0.22),
                  const Color(0xFF141923),
                ],
              )
            : null,
        solidColor: const Color(0xFF141923),
        borderColor: colorfulWeb
            ? effectiveAccent.withOpacity(0.42)
            : Colors.white.withOpacity(0.06),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isHighContrast
                        ? Colors.transparent
                        : effectiveAccent.withOpacity(colorfulWeb ? 0.25 : 0.14),
                    borderRadius: BorderRadius.circular(10),
                    border: isHighContrast
                        ? Border.all(color: effectiveAccent)
                        : (colorfulWeb
                            ? Border.all(color: effectiveAccent.withOpacity(0.45))
                            : null),
                  ),
                  child: Icon(icon, color: effectiveAccent, size: 18),
                ),
                Icon(Icons.chevron_right,
                    color: isHighContrast
                        ? Colors.white
                        : (colorfulWeb ? effectiveAccent : Colors.white38),
                    size: 18),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                        color: isHighContrast
                            ? const Color(0xFFFFD600)
                            : (colorfulWeb ? Colors.white : Colors.white70),
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(value,
                    style: TextStyle(
                        color: isHighContrast ? const Color(0xFFFFD600) : Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle,
                    style: TextStyle(
                        color: isHighContrast
                            ? Colors.white
                            : (colorfulWeb
                                ? effectiveAccent.withOpacity(0.9)
                                : Colors.white54),
                        fontSize: 12,
                        fontWeight: colorfulWeb ? FontWeight.w500 : FontWeight.normal)),
              ],
            )
          ],
        ),
      ),
    );
  }
}