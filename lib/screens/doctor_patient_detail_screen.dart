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

    final trendInfo = GlycemicRocTrend.fromPoints(
      const [],
      rawArrow: _summary['trendArrow']?.toString(),
    );

    final String lastGlucose = (_summary['lastGlucose'] ?? '--').toString();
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
      body: ListView(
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
                Text(
                  tr('Resumo Clínico & Consulta',
                      'Clinical Summary & Appointment'),
                  style: TextStyle(
                    color: mainTextColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${tr('Última glicemia', 'Latest glucose')}: $lastGlucose mg/dL ${trendInfo.symbol}',
                  style: TextStyle(color: accent, fontSize: 14),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                        child: _statBox(
                            'TIR', tir, accent, mainTextColor, subTextColor)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _statBox(tr('Hipos', 'Hypos'), hypos,
                            Colors.amberAccent, mainTextColor, subTextColor)),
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