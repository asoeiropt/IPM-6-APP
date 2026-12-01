import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import '../app_data.dart';
import '../fcm_notification_service.dart';
import 'doctor_chat_screen.dart';
import 'doctor_patient_detail_screen.dart';
import 'doctor_profile_screen.dart';

enum GlycemicTrend {
  risingFast,
  rising,
  steady,
  falling,
  fallingFast,
}

class GlycemicRocTrend {
  final GlycemicTrend trend;
  final double? rocMgDlPerMin;

  const GlycemicRocTrend({
    required this.trend,
    this.rocMgDlPerMin,
  });

  static GlycemicRocTrend fromPoints(
    List<double> values, {
    double intervalMinutes = 5.0,
    String? rawArrow,
  }) {
    if (values.length >= 2 && intervalMinutes > 0) {
      final double prev = values[values.length - 2];
      final double curr = values.last;
      final double roc = (curr - prev) / intervalMinutes;

      if (roc >= 2.0) {
        return GlycemicRocTrend(
            trend: GlycemicTrend.risingFast, rocMgDlPerMin: roc);
      }
      if (roc >= 0.8) {
        return GlycemicRocTrend(
            trend: GlycemicTrend.rising, rocMgDlPerMin: roc);
      }
      if (roc <= -2.0) {
        return GlycemicRocTrend(
            trend: GlycemicTrend.fallingFast, rocMgDlPerMin: roc);
      }
      if (roc <= -0.8) {
        return GlycemicRocTrend(
            trend: GlycemicTrend.falling, rocMgDlPerMin: roc);
      }
      return GlycemicRocTrend(trend: GlycemicTrend.steady, rocMgDlPerMin: roc);
    }

    switch ((rawArrow ?? '').trim()) {
      case '↑↑':
      case '⇑':
        return const GlycemicRocTrend(trend: GlycemicTrend.risingFast);
      case '↑':
      case '↗':
        return const GlycemicRocTrend(trend: GlycemicTrend.rising);
      case '↓↓':
      case '⇓':
        return const GlycemicRocTrend(trend: GlycemicTrend.fallingFast);
      case '↓':
      case '↘':
        return const GlycemicRocTrend(trend: GlycemicTrend.falling);
      default:
        return const GlycemicRocTrend(trend: GlycemicTrend.steady);
    }
  }

  String get symbol {
    switch (trend) {
      case GlycemicTrend.risingFast:
        return '↑↑';
      case GlycemicTrend.rising:
        return '↗';
      case GlycemicTrend.steady:
        return '→';
      case GlycemicTrend.falling:
        return '↘';
      case GlycemicTrend.fallingFast:
        return '↓↓';
    }
  }

  String localizedLabel() {
    switch (trend) {
      case GlycemicTrend.risingFast:
        return tr('A subir rápido', 'Rising fast');
      case GlycemicTrend.rising:
        return tr('A subir', 'Rising');
      case GlycemicTrend.steady:
        return tr('Estável', 'Steady');
      case GlycemicTrend.falling:
        return tr('A descer', 'Falling');
      case GlycemicTrend.fallingFast:
        return tr('A descer rápido', 'Falling fast');
    }
  }

  String formattedRoc() {
    if (rocMgDlPerMin == null) return '';
    final sign = rocMgDlPerMin! > 0 ? '+' : '';
    return '$sign${rocMgDlPerMin!.toStringAsFixed(1)} mg/dL/min';
  }

  bool isPredictiveHypoRisk({
    required double currentGlucoseMgDl,
    double activeInsulinUnits = 0.0,
  }) {
    final bool fallingTrend =
        trend == GlycemicTrend.falling || trend == GlycemicTrend.fallingFast;
    final bool projectedDropSoon = rocMgDlPerMin != null &&
        rocMgDlPerMin! < 0 &&
        (currentGlucoseMgDl + (rocMgDlPerMin! * 20.0)) < 75.0;

    return currentGlucoseMgDl < 70.0 ||
        (fallingTrend && currentGlucoseMgDl < 95.0) ||
        (projectedDropSoon && activeInsulinUnits > 0.5);
  }
}

class DoctorDashboard extends StatefulWidget {
  const DoctorDashboard({super.key});

  @override
  State<DoctorDashboard> createState() => _DoctorDashboardState();
}

class _DoctorDashboardState extends State<DoctorDashboard> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final List<String> _availableSlots = [
    "9:00 AM",
    "9:30 AM",
    "11:00 AM",
    "2:30 PM",
    "4:00 PM"
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<QueryDocumentSnapshot> _filterPatientDocs(
      List<QueryDocumentSnapshot> docs) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return docs;

    return docs.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      final name = (data['patientName'] ?? '').toString().toLowerCase();
      final type = (data['type'] ?? '').toString().toLowerCase();
      final date = (data['date'] ?? '').toString().toLowerCase();
      final time = (data['time'] ?? '').toString().toLowerCase();
      final patientId = (data['patientId'] ?? '').toString().toLowerCase();

      return name.contains(query) ||
          type.contains(query) ||
          date.contains(query) ||
          time.contains(query) ||
          patientId.contains(query);
    }).toList();
  }

  Future<void> _deletePatientFromDatabase(
      String docId, Map<String, dynamic> appt) async {
    final String patientName =
        (appt['patientName'] ?? tr('Paciente', 'Patient')).toString();
    final String patientId = (appt['patientId'] ?? '').toString();

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(docId)
          .delete();

      if (patientId.isNotEmpty) {
        final sosSnap = await FirebaseFirestore.instance
            .collection('sos_alerts')
            .where('patientId', isEqualTo: patientId)
            .get();
        for (final s in sosSnap.docs) {
          await s.reference.delete();
        }
      }

      if (!mounted) return;
      showTopSnackBar(
        Overlay.of(context),
        CustomSnackBar.success(
          message: tr(
            'Doente "$patientName" eliminado da base de dados.',
            'Patient "$patientName" deleted from database.',
          ),
          backgroundColor: isHighContrast
              ? const Color(0xFFFFD600)
              : Colors.redAccent,
          textStyle: TextStyle(
            color: isHighContrast ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
          iconPositionLeft: 12,
          iconPositionTop: -10,
          iconRotationAngle: 0,
          icon: Icon(
            Icons.delete_outline,
            color: isHighContrast
                ? Colors.black.withOpacity(0.5)
                : Colors.white.withOpacity(0.5),
            size: 60,
          ),
          borderRadius: const BorderRadius.all(Radius.circular(20)),
        ),
        displayDuration: const Duration(seconds: 2),
        reverseAnimationDuration: const Duration(milliseconds: 400),
        animationDuration: const Duration(milliseconds: 600),
      );
    } catch (e) {
      debugPrint("Erro ao eliminar doente da base de dados: $e");
    }
  }

  void _confirmDeletePatientDialog(String docId, Map<String, dynamic> appt) {
    HapticFeedback.mediumImpact();
    final String patientName =
        (appt['patientName'] ?? tr('Paciente', 'Patient')).toString();
    final dialogBg = isHighContrast ? Colors.black : const Color(0xFF141923);
    final mainText = isHighContrast ? const Color(0xFFFFD600) : Colors.white;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
              color:
                  isHighContrast ? const Color(0xFFFFD600) : Colors.white12),
        ),
        title: Text(
          tr('Eliminar Doente?', 'Delete Patient?'),
          style: TextStyle(color: mainText, fontWeight: FontWeight.bold),
        ),
        content: Text(
          tr(
            'Tens a certeza que queres eliminar "$patientName" e os seus dados de marcação da base de dados? Esta ação não pode ser desfeita.',
            'Are you sure you want to delete "$patientName" and their appointment records from the database? This action cannot be undone.',
          ),
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              tr('Cancelar', 'Cancel'),
              style: const TextStyle(color: Colors.white60),
            ),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              HapticFeedback.heavyImpact();
              Navigator.pop(dialogCtx);
              await _deletePatientFromDatabase(docId, appt);
            },
            icon: const Icon(Icons.delete_forever, size: 18),
            label: Text(
              tr('Eliminar', 'Delete'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPatientSearchBar({
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
    final accent =
        isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHighContrast ? accent : Colors.white.withOpacity(0.08),
          width: isHighContrast ? 2 : 1,
        ),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value;
          });
        },
        style: TextStyle(color: mainTextColor, fontSize: 14),
        decoration: InputDecoration(
          hintText: tr(
            'Pesquisar doente por nome, data ou consulta...',
            'Search patient by name, date or visit...',
          ),
          hintStyle: TextStyle(color: subTextColor, fontSize: 13.5),
          prefixIcon: Icon(Icons.search, color: accent, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: Icon(Icons.close, color: subTextColor, size: 18),
                  onPressed: () {
                    HapticFeedback.selectionClick();
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  String _formatWeekday(DateTime date) {
    if (!isPortuguese) return DateFormat('EEEE').format(date);
    switch (date.weekday) {
      case 1:
        return 'Segunda-feira';
      case 2:
        return 'Terça-feira';
      case 3:
        return 'Quarta-feira';
      case 4:
        return 'Quinta-feira';
      case 5:
        return 'Sexta-feira';
      case 6:
        return 'Sábado';
      case 7:
        return 'Domingo';
      default:
        return '';
    }
  }

  String _formatShortDay(DateTime date) {
    if (!isPortuguese) return DateFormat('E').format(date);
    const days = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
    return days[date.weekday - 1];
  }

  Map<String, dynamic> _extractClinicalSummary(Map<String, dynamic> appt) {
    final nested = appt['clinicalSummary'];
    if (nested is Map<String, dynamic>) {
      return nested;
    }
    return appt;
  }

  GlycemicRocTrend _resolveTrendFromSummary(Map<String, dynamic> summary) {
    final rawSeries = summary['recentGlucoseSeries'];
    final List<double> series = [];
    if (rawSeries is List) {
      for (final item in rawSeries) {
        final parsed = double.tryParse(item.toString());
        if (parsed != null) series.add(parsed);
      }
    }
    final double interval =
        double.tryParse((summary['sampleIntervalMinutes'] ?? '5').toString()) ??
            5.0;
    final String? arrow = summary['trendArrow']?.toString();

    return GlycemicRocTrend.fromPoints(
      series,
      intervalMinutes: interval,
      rawArrow: arrow,
    );
  }

  void _openPatientChat(String docId, Map<String, dynamic> appt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DoctorChatScreen(
          patientName: appt['patientName'] ?? tr('Paciente', 'Patient'),
          patientInitials: appt['initials'] ?? 'P',
          patientId: (appt['patientId'] ?? docId).toString(),
          initialMessages: const [],
        ),
      ),
    );
  }

  void _openPatientDetail(String docId, Map<String, dynamic> appt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DoctorPatientDetailScreen(
          docId: docId,
          appointmentData: appt,
          onReschedulePressed: () => _showCalendarBottomSheet(docId, appt),
        ),
      ),
    );
  }

  Widget _buildPreConsultationCard({
    required Map<String, dynamic> appt,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
    final summary = _extractClinicalSummary(appt);
    final String tir =
        summary['tirPercent'] != null ? '${summary['tirPercent']}%' : '--';
    final int recentHypos =
        int.tryParse((summary['recentHypos'] ?? '0').toString()) ?? 0;
    final int highBolusCount =
        int.tryParse((summary['highBolusCount'] ?? '0').toString()) ?? 0;
    final String contextNote = (summary['contextNote'] ??
            tr('Sem nota de contexto registada', 'No context note recorded'))
        .toString();

    final trendInfo = _resolveTrendFromSummary(summary);
    final String rocText = trendInfo.formattedRoc();
    final String glucoseInfo = summary['lastGlucose'] != null
        ? '${summary['lastGlucose']} mg/dL ${trendInfo.symbol} • ${trendInfo.localizedLabel()}${rocText.isNotEmpty ? ' ($rocText)' : ''}'
        : '--';

    final accent =
        isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF);
    final warnColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.amberAccent;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isHighContrast ? Colors.black : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isHighContrast ? accent : Colors.white12,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.assignment_ind_outlined, size: 18, color: accent),
              const SizedBox(width: 8),
              Text(
                tr('Resumo Clínico Pré-Consulta', 'Pre-Consultation Summary'),
                style: TextStyle(
                  color: mainTextColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricTile(
                  label: tr('Tempo no Alvo (TIR)', 'Time in Range (TIR)'),
                  value: tir,
                  valueColor: accent,
                  subTextColor: subTextColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  label: tr('Hipos Recentes', 'Recent Hypos'),
                  value: '$recentHypos',
                  valueColor: recentHypos > 0 ? warnColor : mainTextColor,
                  subTextColor: subTextColor,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricTile(
                  label: tr('Bólus ≥ 15U', 'Bolus ≥ 15U'),
                  value: '$highBolusCount',
                  valueColor: highBolusCount > 0 ? warnColor : mainTextColor,
                  subTextColor: subTextColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            '${tr('Última leitura', 'Latest reading')}: $glucoseInfo',
            style: TextStyle(color: subTextColor, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            '${tr('Contexto', 'Context')}: $contextNote',
            style: TextStyle(color: mainTextColor, fontSize: 12.5),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricTile({
    required String label,
    required String value,
    required Color valueColor,
    required Color subTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: isHighContrast ? Colors.black : Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHighContrast ? Colors.white24 : Colors.white10,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: subTextColor, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Future<void> _rescheduleAppointment({
    required String docId,
    required Map<String, dynamic> appt,
    required DateTime newDate,
    required String newTime,
  }) async {
    final String formattedDate = DateFormat('dd/MM/yyyy').format(newDate);
    final String weekdayStr = _formatWeekday(newDate);
    final String patientName =
        (appt['patientName'] ?? tr('Paciente', 'Patient')).toString();

    final String patientId = (appt['patientId'] != null &&
            appt['patientId'].toString().isNotEmpty)
        ? appt['patientId'].toString()
        : (patientName.contains('Maria') ? 'paciente_maria' : 'paciente_joao');

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(docId)
          .set({
        'patientId': patientId,
        'patientName': patientName,
        'date': formattedDate,
        'time': newTime,
        'status': 'scheduled',
        'isCompleted': false,
        'updatedBy': 'Dra. Joana Sílvia',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final String chatMsg = tr(
        '📅 A Dra. Joana Sílvia remarcou a tua consulta para $weekdayStr ($formattedDate) às $newTime.',
        '📅 Dra. Joana Sílvia rescheduled your appointment to $weekdayStr ($formattedDate) at $newTime.',
      );

      await FirebaseFirestore.instance.collection('chat_$patientId').add({
        'text': chatMsg,
        'senderId': currentUserId.isNotEmpty ? currentUserId : 'medica_joana',
        'timestamp': FieldValue.serverTimestamp(),
      });

      await FcmNotificationService.instance.sendPushToUser(
        targetUserId: patientId,
        senderName: 'Dra. Joana Sílvia • ${tr('Consulta', 'Appointment')}',
        messageText: chatMsg,
      );
    } catch (e) {
      debugPrint("Erro ao remarcar consulta e notificar: $e");
    }
  }

  void _showCalendarBottomSheet(String docId, Map<String, dynamic> appt) {
    HapticFeedback.mediumImpact();

    DateTime tempSelectedDate = DateTime.now().add(const Duration(days: 1));
    String tempSelectedTime = "";

    final bgColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final textColor = isHighContrast ? const Color(0xFFFFD600) : Colors.white;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: bgColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(2))),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          tr('Remarcar Consulta', 'Reschedule Appointment'),
                          style: TextStyle(
                            color: textColor,
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetCtx);
                          _openPatientChat(docId, appt);
                        },
                        icon: Icon(
                          Icons.chat_bubble_outline,
                          size: 18,
                          color: isHighContrast
                              ? const Color(0xFFFFD600)
                              : const Color(0xFF2DD4BF),
                        ),
                        label: Text(
                          tr('Abrir Chat', 'Open Chat'),
                          style: TextStyle(
                            color: isHighContrast
                                ? const Color(0xFFFFD600)
                                : const Color(0xFF2DD4BF),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Seleciona uma data e hora para ${appt['patientName']}.',
                      'Select a date and time for ${appt['patientName']}.',
                    ),
                    style: TextStyle(
                      color: isHighContrast ? Colors.white : Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildPreConsultationCard(
                    appt: appt,
                    mainTextColor: textColor,
                    subTextColor:
                        isHighContrast ? Colors.white70 : Colors.white54,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 80,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: 14,
                      itemBuilder: (context, index) {
                        final date = DateTime.now().add(Duration(days: index));
                        final isSelected = date.day == tempSelectedDate.day &&
                            date.month == tempSelectedDate.month;
                        final isWeekend =
                            date.weekday == 6 || date.weekday == 7;

                        return GestureDetector(
                          onTap: isWeekend
                              ? null
                              : () {
                                  HapticFeedback.selectionClick();
                                  setModalState(() {
                                    tempSelectedDate = date;
                                    tempSelectedTime = "";
                                  });
                                },
                          child: Container(
                            width: 60,
                            margin: const EdgeInsets.only(right: 12),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? (isHighContrast
                                      ? const Color(0xFFFFD600)
                                      : const Color(0xFF3B82F6))
                                  : (isHighContrast
                                      ? Colors.transparent
                                      : Colors.white.withOpacity(0.05)),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : (isHighContrast
                                        ? Colors.white38
                                        : Colors.white12),
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(_formatShortDay(date),
                                    style: TextStyle(
                                        color: isSelected
                                            ? Colors.black
                                            : (isWeekend
                                                ? Colors.white24
                                                : Colors.white70),
                                        fontSize: 12,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal)),
                                const SizedBox(height: 4),
                                Text('${date.day}',
                                    style: TextStyle(
                                        color: isSelected
                                            ? Colors.black
                                            : (isWeekend
                                                ? Colors.white24
                                                : Colors.white),
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(tr('Horários Disponíveis', 'Available Slots'),
                      style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: _availableSlots.map((time) {
                      final isSelectedTime = tempSelectedTime == time;
                      final isOccupied = (time == "11:00 AM" &&
                              tempSelectedDate.weekday == 3) ||
                          (time == "2:30 PM" && tempSelectedDate.weekday == 5);

                      return GestureDetector(
                        onTap: isOccupied
                            ? null
                            : () {
                                HapticFeedback.lightImpact();
                                setModalState(() {
                                  tempSelectedTime = time;
                                });
                              },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelectedTime
                                ? (isHighContrast
                                    ? const Color(0xFFFFD600)
                                    : const Color(0xFFE81CFF))
                                : (isHighContrast
                                    ? Colors.transparent
                                    : Colors.white.withOpacity(0.05)),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelectedTime
                                  ? Colors.transparent
                                  : (isHighContrast
                                      ? Colors.white38
                                      : Colors.white12),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.access_time,
                                  size: 16,
                                  color: isOccupied
                                      ? Colors.white24
                                      : (isSelectedTime
                                          ? Colors.black
                                          : Colors.white70)),
                              const SizedBox(width: 8),
                              Text(
                                time,
                                style: TextStyle(
                                  color: isOccupied
                                      ? Colors.white24
                                      : (isSelectedTime
                                          ? Colors.black
                                          : Colors.white),
                                  fontWeight: isSelectedTime
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                  decoration: isOccupied
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),
                  GestureDetector(
                    onTap: tempSelectedTime.isEmpty
                        ? null
                        : () async {
                            HapticFeedback.heavyImpact();
                            Navigator.pop(sheetCtx);

                            await _rescheduleAppointment(
                              docId: docId,
                              appt: appt,
                              newDate: tempSelectedDate,
                              newTime: tempSelectedTime,
                            );

                            if (!mounted) return;
                            showTopSnackBar(
                              Overlay.of(context),
                              CustomSnackBar.success(
                                message: tr(
                                  'Consulta remarcada e paciente notificado!',
                                  'Appointment rescheduled and patient notified!',
                                ),
                                backgroundColor: isHighContrast
                                    ? const Color(0xFFFFD600)
                                    : const Color(0xFF00E676),
                                textStyle: TextStyle(
                                  color: isHighContrast
                                      ? Colors.black
                                      : Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                iconPositionLeft: 12,
                                iconPositionTop: -10,
                                iconRotationAngle: 0,
                                icon: Icon(
                                  Icons.check_circle_outline,
                                  color: isHighContrast
                                      ? Colors.black.withOpacity(0.5)
                                      : Colors.white.withOpacity(0.5),
                                  size: 60,
                                ),
                                borderRadius:
                                    const BorderRadius.all(Radius.circular(20)),
                              ),
                              displayDuration: const Duration(seconds: 2),
                              reverseAnimationDuration:
                                  const Duration(milliseconds: 400),
                              animationDuration:
                                  const Duration(milliseconds: 600),
                            );
                          },
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: tempSelectedTime.isEmpty
                            ? Colors.grey.withOpacity(0.5)
                            : (isHighContrast
                                ? const Color(0xFFFFD600)
                                : const Color(0xFF3B82F6)),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Center(
                        child: Text(
                            tr('Confirmar Consulta', 'Confirm Appointment'),
                            style: TextStyle(
                                color: tempSelectedTime.isEmpty
                                    ? Colors.white54
                                    : (isHighContrast
                                        ? Colors.black
                                        : Colors.white),
                                fontSize: 16,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  List<Widget> _buildSosAlertWidgets({
    required List<QueryDocumentSnapshot> sosDocs,
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
    if (sosDocs.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.check_circle_outline,
                  color: isHighContrast
                      ? const Color(0xFFFFD600)
                      : const Color(0xFF2DD4BF)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                    tr(
                      'Sem alertas SOS ativos neste momento.',
                      'No active SOS alerts at this moment.',
                    ),
                    style: TextStyle(color: subTextColor, fontSize: 13)),
              ),
            ],
          ),
        ),
      ];
    }

    return sosDocs.map((sosDoc) {
      final sos = sosDoc.data() as Map<String, dynamic>;
      final String pName =
          (sos['patientName'] ?? tr('Paciente', 'Patient')).toString();
      final String pId = (sos['patientId'] ?? sosDoc.id).toString();
      final String pInitials = (sos['initials'] ?? 'P').toString();
      final String glucose = (sos['glucose'] ?? '---').toString();

      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isHighContrast
              ? Colors.black
              : Colors.redAccent.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: isHighContrast ? const Color(0xFFFFD600) : Colors.redAccent,
              width: 2),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                  color: Colors.redAccent, shape: BoxShape.circle),
              child: const Icon(Icons.sos, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(pName,
                          style: TextStyle(
                              color: mainTextColor,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                      GestureDetector(
                        onTap: () async {
                          await FirebaseFirestore.instance
                              .collection('sos_alerts')
                              .doc(sosDoc.id)
                              .update({'active': false});
                        },
                        child: Text(tr('Resolver', 'Resolve'),
                            style: TextStyle(
                                color: isHighContrast
                                    ? Colors.white
                                    : Colors.redAccent,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                      tr(
                        'Glicemia a $glucose mg/dL. O paciente acionou o SOS no Care Hub.',
                        'Glucose at $glucose mg/dL. The patient triggered SOS in Care Hub.',
                      ),
                      style: TextStyle(
                          color: subTextColor, fontSize: 13, height: 1.4)),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            HapticFeedback.heavyImpact();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(tr(
                                  '📞 A iniciar chamada de emergência para $pName...',
                                  '📞 Starting emergency call to $pName...',
                                )),
                              ),
                            );
                          },
                          icon: const Icon(Icons.call, size: 18),
                          label: Text(tr('Ligar', 'Call'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isHighContrast
                                ? const Color(0xFFFFD600)
                                : Colors.redAccent,
                            foregroundColor:
                                isHighContrast ? Colors.black : Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (_) => DoctorChatScreen(
                                          patientName: pName,
                                          patientInitials: pInitials,
                                          patientId: pId,
                                          initialMessages: const [],
                                        )));
                          },
                          icon:
                              const Icon(Icons.chat_bubble_outline, size: 18),
                          label: Text(tr('Chat SOS', 'SOS Chat'),
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isHighContrast
                                ? Colors.black
                                : Colors.redAccent.withOpacity(0.15),
                            foregroundColor: isHighContrast
                                ? const Color(0xFFFFD600)
                                : Colors.redAccent,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(
                                  color: isHighContrast
                                      ? const Color(0xFFFFD600)
                                      : Colors.redAccent.withOpacity(0.5)),
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      );
    }).toList();
  }

  List<Widget> _buildAppointmentWidgets({
    required List<QueryDocumentSnapshot> docs,
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
    final filteredDocs = _filterPatientDocs(docs);

    if (docs.isEmpty) {
      return [
        Text(tr('Sem consultas agendadas.', 'No scheduled appointments.'),
            style: TextStyle(color: subTextColor)),
      ];
    }

    if (filteredDocs.isEmpty) {
      return [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.person_search, color: subTextColor, size: 22),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  tr(
                    'Nenhum doente encontrado para "$_searchQuery".',
                    'No patient found matching "$_searchQuery".',
                  ),
                  style: TextStyle(color: subTextColor, fontSize: 13.5),
                ),
              ),
            ],
          ),
        ),
      ];
    }

    return [
      ...filteredDocs.map((doc) {
        final appt = doc.data() as Map<String, dynamic>;
        final docId = doc.id;
        final summary = _extractClinicalSummary(appt);
        final trendInfo = _resolveTrendFromSummary(summary);
        final bool isCancelled =
            (appt['status'] ?? '').toString() == 'cancelled';

        Color statusColor = const Color(0xFF2DD4BF);
        if (isCancelled) {
          statusColor = Colors.redAccent;
        } else if (appt['initials'] == 'MS') {
          statusColor = const Color(0xFFE81CFF);
        }

        final String dateLabel = (!isCancelled &&
                appt['date'] != null &&
                appt['date'].toString() != '--')
            ? ' • ${appt['date']}'
            : '';

        final String tirStr =
            summary['tirPercent'] != null ? 'TIR ${summary['tirPercent']}%' : '';
        final int hypos =
            int.tryParse((summary['recentHypos'] ?? '0').toString()) ?? 0;
        final int highBolus =
            int.tryParse((summary['highBolusCount'] ?? '0').toString()) ?? 0;
        final String ctxShort = (summary['contextNote'] ?? '').toString();
        final String trendPill = summary['lastGlucose'] != null
            ? '${summary['lastGlucose']} mg/dL ${trendInfo.symbol}'
            : trendInfo.symbol;

        final List<String> pills = [
          trendPill,
          if (tirStr.isNotEmpty) tirStr,
          if (hypos > 0) tr('$hypos hypo(s)', '$hypos hypo(s)'),
          if (highBolus > 0)
            tr('$highBolus bólus ≥15U', '$highBolus bolus ≥15U'),
          if (ctxShort.isNotEmpty) ctxShort,
        ];

        return _buildPatientSlot(
          time: isCancelled ? '--' : (appt['time'] ?? '9:30 AM'),
          patientName: appt['patientName'] ?? tr('Paciente', 'Patient'),
          type: '${appt['type'] ?? tr('Consulta', 'Appointment')}$dateLabel',
          summaryPills: pills,
          statusColor: statusColor,
          isCompleted: appt['isCompleted'] ?? false,
          isCancelled: isCancelled,
          cardColor: cardColor,
          borderColor: borderColor,
          mainTextColor: mainTextColor,
          subTextColor: subTextColor,
          onCardTapped: () => _openPatientDetail(docId, appt),
          onRescheduleTapped: () => _showCalendarBottomSheet(docId, appt),
          onChatTapped: () => _openPatientChat(docId, appt),
          onDeleteTapped: () => _confirmDeletePatientDialog(docId, appt),
        );
      }),
      if (_searchQuery.trim().isEmpty) ...[
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isHighContrast
                ? Colors.transparent
                : Colors.white.withOpacity(0.02),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, style: BorderStyle.solid),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 70,
                child: Text('2:30 PM',
                    style: TextStyle(
                        color: subTextColor, fontWeight: FontWeight.bold)),
              ),
              Container(
                  width: 2,
                  height: 30,
                  color: borderColor,
                  margin: const EdgeInsets.symmetric(horizontal: 12)),
              Text(tr('Slot Livre', 'Free Slot'),
                  style: TextStyle(
                      color: subTextColor, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
      ],
    ];
  }

  Widget _buildWebDoctorDashboard({
    required List<QueryDocumentSnapshot> docs,
    required List<QueryDocumentSnapshot> sosDocs,
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
    final accent =
        isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF);

    int predictiveRiskCount = 0;
    int activeAppointmentsCount = 0;
    for (final doc in docs) {
      final appt = doc.data() as Map<String, dynamic>;
      if ((appt['status'] ?? '').toString() != 'cancelled') {
        activeAppointmentsCount++;
      }
      final summary = _extractClinicalSummary(appt);
      final trend = _resolveTrendFromSummary(summary);
      final double? glucose =
          double.tryParse((summary['lastGlucose'] ?? '').toString());
      final double iob =
          double.tryParse((summary['activeInsulinUnits'] ?? '0').toString()) ??
              0.0;
      if (glucose != null &&
          trend.isPredictiveHypoRisk(
            currentGlucoseMgDl: glucose,
            activeInsulinUnits: iob,
          )) {
        predictiveRiskCount++;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(tr('Olá, Dra. Joana 👋', 'Hello, Dra. Joana 👋'),
                      style: TextStyle(
                          color: mainTextColor,
                          fontSize: 28,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                      tr(
                        'Vista Web Clínica • ${sosDocs.length} alerta(s) SOS e $activeAppointmentsCount consulta(s) agendada(s).',
                        'Clinical Web View • ${sosDocs.length} SOS alert(s) and $activeAppointmentsCount scheduled appointment(s).',
                      ),
                      style: TextStyle(color: subTextColor, fontSize: 14)),
                ],
              ),
              Row(
                children: [
                  _buildWebStatChip(
                    label: tr('SOS Ativos', 'Active SOS'),
                    value: '${sosDocs.length}',
                    valueColor: sosDocs.isNotEmpty
                        ? (isHighContrast ? accent : Colors.redAccent)
                        : mainTextColor,
                    borderColor: borderColor,
                    cardColor: cardColor,
                    subTextColor: subTextColor,
                  ),
                  const SizedBox(width: 12),
                  _buildWebStatChip(
                    label: tr('Risco Hipo (ROC)', 'Hypo Risk (ROC)'),
                    value: '$predictiveRiskCount',
                    valueColor: predictiveRiskCount > 0
                        ? (isHighContrast ? accent : Colors.amberAccent)
                        : accent,
                    borderColor: borderColor,
                    cardColor: cardColor,
                    subTextColor: subTextColor,
                  ),
                  const SizedBox(width: 12),
                  _buildWebStatChip(
                    label: tr('Consultas', 'Appointments'),
                    value: '$activeAppointmentsCount',
                    valueColor: mainTextColor,
                    borderColor: borderColor,
                    cardColor: cardColor,
                    subTextColor: subTextColor,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: ListView(
                    children: [
                      Text(tr('Alertas Urgentes', 'Urgent Alerts'),
                          style: TextStyle(
                              color: mainTextColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ..._buildSosAlertWidgets(
                        sosDocs: sosDocs,
                        cardColor: cardColor,
                        borderColor: borderColor,
                        mainTextColor: mainTextColor,
                        subTextColor: subTextColor,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 24),
                Expanded(
                  flex: 7,
                  child: ListView(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              tr('Pacientes & Consultas',
                                  'Patients & Appointments'),
                              style: TextStyle(
                                  color: mainTextColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          Icon(Icons.calendar_month,
                              color: subTextColor, size: 20),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildPatientSearchBar(
                        cardColor: cardColor,
                        borderColor: borderColor,
                        mainTextColor: mainTextColor,
                        subTextColor: subTextColor,
                      ),
                      ..._buildAppointmentWidgets(
                        docs: docs,
                        cardColor: cardColor,
                        borderColor: borderColor,
                        mainTextColor: mainTextColor,
                        subTextColor: subTextColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWebStatChip({
    required String label,
    required String value,
    required Color valueColor,
    required Color borderColor,
    required Color cardColor,
    required Color subTextColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(color: subTextColor, fontSize: 11),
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
    final subTextColor = isHighContrast ? Colors.white : Colors.white54;
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.05);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Icon(Icons.medical_services,
                color: isHighContrast
                    ? const Color(0xFFFFD600)
                    : const Color(0xFF2DD4BF)),
            const SizedBox(width: 8),
            Text('SmartGlyco Pro',
                style: TextStyle(
                    color: mainTextColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0, left: 4.0),
            child: GestureDetector(
              onTap: () async {
                HapticFeedback.lightImpact();
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DoctorProfileScreen(
                      onSettingsChanged: () {
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                );
                if (mounted) setState(() {});
              },
              child: Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                      color: isHighContrast ? mainTextColor : Colors.white24,
                      width: 1),
                ),
                child: CircleAvatar(
                  radius: 15,
                  backgroundColor: isHighContrast
                      ? const Color(0xFFFFD600)
                      : const Color(0xFF387A76),
                  child: Icon(Icons.person,
                      color: isHighContrast ? Colors.black : Colors.white,
                      size: 18),
                ),
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream:
            FirebaseFirestore.instance.collection('appointments').snapshots(),
        builder: (context, apptSnapshot) {
          if (apptSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = apptSnapshot.data?.docs ?? [];
          final int activeCount = docs
              .where((d) =>
                  ((d.data() as Map<String, dynamic>)['status'] ?? '')
                      .toString() !=
                  'cancelled')
              .length;

          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('sos_alerts')
                .where('active', isEqualTo: true)
                .snapshots(),
            builder: (context, sosSnapshot) {
              final sosDocs = sosSnapshot.data?.docs ?? [];

              return LayoutBuilder(
                builder: (context, constraints) {
                  final bool useWebWideLayout =
                      kIsWeb && constraints.maxWidth >= 900;

                  if (useWebWideLayout) {
                    return _buildWebDoctorDashboard(
                      docs: docs,
                      sosDocs: sosDocs,
                      cardColor: cardColor,
                      borderColor: borderColor,
                      mainTextColor: mainTextColor,
                      subTextColor: subTextColor,
                    );
                  }

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(tr('Olá, Dra. Joana 👋', 'Hello, Dra. Joana 👋'),
                          style: TextStyle(
                              color: mainTextColor,
                              fontSize: 28,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(
                          tr(
                            'Tens ${sosDocs.length} alerta(s) urgente(s) e $activeCount consulta(s) agendada(s).',
                            'You have ${sosDocs.length} urgent alert(s) and $activeCount scheduled appointment(s).',
                          ),
                          style: TextStyle(color: subTextColor, fontSize: 14)),
                      const SizedBox(height: 24),
                      Text(tr('Alertas Urgentes', 'Urgent Alerts'),
                          style: TextStyle(
                              color: mainTextColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      ..._buildSosAlertWidgets(
                        sosDocs: sosDocs,
                        cardColor: cardColor,
                        borderColor: borderColor,
                        mainTextColor: mainTextColor,
                        subTextColor: subTextColor,
                      ),
                      const SizedBox(height: 32),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                              tr('Pacientes & Consultas',
                                  'Patients & Appointments'),
                              style: TextStyle(
                                  color: mainTextColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold)),
                          Icon(Icons.calendar_month,
                              color: subTextColor, size: 20),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildPatientSearchBar(
                        cardColor: cardColor,
                        borderColor: borderColor,
                        mainTextColor: mainTextColor,
                        subTextColor: subTextColor,
                      ),
                      ..._buildAppointmentWidgets(
                        docs: docs,
                        cardColor: cardColor,
                        borderColor: borderColor,
                        mainTextColor: mainTextColor,
                        subTextColor: subTextColor,
                      ),
                    ],
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildPatientSlot({
    required String time,
    required String patientName,
    required String type,
    required List<String> summaryPills,
    required Color statusColor,
    required bool isCompleted,
    required bool isCancelled,
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
    required VoidCallback onCardTapped,
    required VoidCallback onRescheduleTapped,
    required VoidCallback onChatTapped,
    required VoidCallback onDeleteTapped,
  }) {
    final double opacity = isCompleted ? 0.4 : 1.0;

    return GestureDetector(
      onTap: onCardTapped,
      child: Opacity(
        opacity: opacity,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: borderColor, width: isHighContrast ? 2 : 1),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 70,
                child: Text(
                  isCancelled ? tr('Cancelada', 'Cancelled') : time,
                  style: TextStyle(
                    color: isCancelled
                        ? Colors.redAccent
                        : (isCompleted ? subTextColor : mainTextColor),
                    fontWeight: FontWeight.bold,
                    fontSize: isCancelled ? 12 : 14,
                    decoration:
                        isCompleted ? TextDecoration.lineThrough : null,
                  ),
                ),
              ),
              Container(
                width: 3,
                height: 44,
                color: isCompleted
                    ? Colors.grey
                    : (isHighContrast
                        ? const Color(0xFFFFD600)
                        : statusColor),
                margin: const EdgeInsets.symmetric(horizontal: 12),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(patientName,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  color: mainTextColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold)),
                        ),
                        if (isCancelled) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                  color: Colors.redAccent.withOpacity(0.5)),
                            ),
                            child: Text(
                              tr('Sem consulta', 'No visit'),
                              style: const TextStyle(
                                color: Colors.redAccent,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isCompleted
                          ? tr('Concluída', 'Completed')
                          : (isCancelled
                              ? tr('Consulta cancelada • Clica para ver ficha',
                                  'Appointment cancelled • Tap for record')
                              : type),
                      style: TextStyle(color: subTextColor, fontSize: 13),
                    ),
                    if (!isCompleted && summaryPills.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: summaryPills.map((pill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: isHighContrast
                                  ? Colors.black
                                  : Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isHighContrast
                                    ? const Color(0xFFFFD600)
                                    : Colors.white12,
                              ),
                            ),
                            child: Text(
                              pill,
                              style: TextStyle(
                                color: isHighContrast
                                    ? const Color(0xFFFFD600)
                                    : Colors.white70,
                                fontSize: 11,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onRescheduleTapped();
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.transparent,
                  child: Icon(Icons.edit_calendar,
                      color: isHighContrast
                          ? const Color(0xFFFFD600)
                          : Colors.white24,
                      size: 22),
                ),
              ),
              GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  onChatTapped();
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.transparent,
                  child: Icon(Icons.chat_bubble,
                      color: isHighContrast
                          ? const Color(0xFFFFD600)
                          : Colors.white24,
                      size: 22),
                ),
              ),
              GestureDetector(
                onTap: onDeleteTapped,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.transparent,
                  child: Icon(Icons.delete_outline,
                      color: isHighContrast
                          ? const Color(0xFFFFD600)
                          : Colors.redAccent.withOpacity(0.75),
                      size: 22),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}