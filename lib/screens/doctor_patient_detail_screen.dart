import 'dart:math' as math;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:top_snackbar_flutter/custom_snack_bar.dart';
import 'package:top_snackbar_flutter/top_snack_bar.dart';
import '../app_data.dart';
import '../fcm_notification_service.dart';
import 'doctor_chat_screen.dart';
import 'doctor_dashboard.dart';
import 'doctor_profile_screen.dart';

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

  late String _currentDate;
  late String _currentTime;
  late bool _isCancelled;

  // Parâmetros terapêuticos ativos
  late int _icRatio; // 1U por X g HC
  late int _isf; // 1U reduz X mg/dL
  late int _targetGlucose; // mg/dL
  late int _basalUnits; // U/dia

  // Notas clínicas da consulta
  late final TextEditingController _clinicalNotesController;
  bool _isSavingNotes = false;

  final List<String> _availableSlots = [
    "9:00 AM",
    "9:30 AM",
    "11:00 AM",
    "2:30 PM",
    "4:00 PM"
  ];

  double minX = 0;
  double maxX = 6;
  double _baseMinX = 0;
  double _baseMaxX = 6;
  double _baseFocalX = 0;

  bool get _isZoomed => (minX > 0.05 || maxX < 5.95);

  @override
  void initState() {
    super.initState();
    _isCancelled = widget.appointmentData['isCancelled'] == true ||
        (widget.appointmentData['status'] ?? '').toString() == 'cancelled';
    final rawDate = (widget.appointmentData['date'] ?? '').toString().trim();
    final rawTime = (widget.appointmentData['time'] ?? '').toString().trim();
    _currentDate = (_isCancelled || rawDate.isEmpty) ? '--' : rawDate;
    _currentTime = (_isCancelled || rawTime.isEmpty) ? '--' : rawTime;

    final summary = _summary;
    _icRatio =
        int.tryParse((summary['icRatio'] ?? (_isMaria ? '10' : '12')).toString()) ??
            (_isMaria ? 10 : 12);
    _isf =
        int.tryParse((summary['isf'] ?? (_isMaria ? '45' : '50')).toString()) ??
            (_isMaria ? 45 : 50);
    _targetGlucose =
        int.tryParse((summary['targetGlucose'] ?? '110').toString()) ?? 110;
    _basalUnits = int.tryParse(
            (summary['basalUnits'] ?? (_isMaria ? '22' : '18')).toString()) ??
        (_isMaria ? 22 : 18);

    final initialNote = (summary['doctorNotes'] ??
            widget.appointmentData['doctorNotes'] ??
            '')
        .toString();
    _clinicalNotesController = TextEditingController(text: initialNote);
  }

  @override
  void dispose() {
    _clinicalNotesController.dispose();
    super.dispose();
  }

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

  String get _patientId {
    final raw = widget.appointmentData['patientId']?.toString() ?? '';
    if (raw.isNotEmpty) return raw;
    return _isMaria ? 'paciente_maria' : 'paciente_joao';
  }

  String get _initials =>
      (widget.appointmentData['initials'] ?? 'P').toString();

  bool get _isMaria => _patientName.toLowerCase().contains('maria');

  Color get _clinicalAccent =>
      isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF);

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

  void _showSuccessBanner(String message, {Color? bgColor}) {
    if (!mounted) return;
    showTopSnackBar(
      Overlay.of(context),
      CustomSnackBar.success(
        message: message,
        backgroundColor: isHighContrast
            ? const Color(0xFFFFD600)
            : (bgColor ?? const Color(0xFF00E676)),
        textStyle: TextStyle(
          color: isHighContrast ? Colors.black : Colors.white,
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
        borderRadius: const BorderRadius.all(Radius.circular(20)),
      ),
      displayDuration: const Duration(seconds: 2),
      reverseAnimationDuration: const Duration(milliseconds: 400),
      animationDuration: const Duration(milliseconds: 600),
    );
  }

  Future<void> _saveClinicalNotes() async {
    final text = _clinicalNotesController.text.trim();
    setState(() => _isSavingNotes = true);

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(_patientId)
          .set({
        'patientId': _patientId,
        'patientName': _patientName,
        'initials': _initials,
        'doctorNotes': text,
        'clinicalSummary': {
          'doctorNotes': text,
        },
        'updatedBy': 'Dra. Joana Sílvia',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      HapticFeedback.mediumImpact();
      _showSuccessBanner(
        tr('Notas clínicas guardadas!', 'Clinical notes saved!'),
      );
    } catch (e) {
      debugPrint('Erro ao guardar notas clínicas: $e');
    } finally {
      if (mounted) {
        setState(() => _isSavingNotes = false);
      }
    }
  }

  Future<void> _rescheduleDirectly({
    required DateTime newDate,
    required String newTime,
  }) async {
    final String formattedDate = DateFormat('dd/MM/yyyy').format(newDate);
    final String weekdayStr = _formatWeekday(newDate);

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(_patientId)
          .set({
        'patientId': _patientId,
        'patientName': _patientName,
        'initials': _initials,
        'date': formattedDate,
        'time': newTime,
        'status': 'scheduled',
        'isCancelled': false,
        'isCompleted': false,
        'updatedBy': 'Dra. Joana Sílvia',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final String chatMsg = tr(
        '📅 A Dra. Joana Sílvia remarcou a tua consulta para $weekdayStr ($formattedDate) às $newTime.',
        '📅 Dra. Joana Sílvia rescheduled your appointment to $weekdayStr ($formattedDate) at $newTime.',
      );

      await FirebaseFirestore.instance.collection('chat_$_patientId').add({
        'text': chatMsg,
        'senderId': currentUserId.isNotEmpty ? currentUserId : 'medica_joana',
        'timestamp': FieldValue.serverTimestamp(),
      });

      await FcmNotificationService.instance.sendPushToUser(
        targetUserId: _patientId,
        senderName: 'Dra. Joana Sílvia • ${tr('Consulta', 'Appointment')}',
        messageText: chatMsg,
      );

      if (mounted) {
        setState(() {
          _isCancelled = false;
          _currentDate = formattedDate;
          _currentTime = newTime;
        });
        _showSuccessBanner(
          tr(
            'Consulta remarcada e paciente notificado!',
            'Appointment rescheduled and patient notified!',
          ),
        );
      }
    } catch (e) {
      debugPrint("Erro ao remarcar consulta: $e");
    }
  }

  Future<void> _cancelAppointment() async {
    final prevDate = _currentDate;
    final prevTime = _currentTime;

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(_patientId)
          .set({
        'patientId': _patientId,
        'patientName': _patientName,
        'initials': _initials,
        'status': 'cancelled',
        'isCancelled': true,
        'date': '',
        'time': '',
        'updatedBy': 'Dra. Joana Sílvia',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final String chatMsg = tr(
        '❌ A Dra. Joana Sílvia cancelou a tua consulta agendada para $prevDate às $prevTime.',
        '❌ Dra. Joana Sílvia cancelled your appointment scheduled for $prevDate at $prevTime.',
      );

      await FirebaseFirestore.instance.collection('chat_$_patientId').add({
        'text': chatMsg,
        'senderId': currentUserId.isNotEmpty ? currentUserId : 'medica_joana',
        'timestamp': FieldValue.serverTimestamp(),
      });

      await FcmNotificationService.instance.sendPushToUser(
        targetUserId: _patientId,
        senderName: 'Dra. Joana Sílvia • ${tr('Consulta', 'Appointment')}',
        messageText: chatMsg,
      );

      if (mounted) {
        setState(() {
          _isCancelled = true;
          _currentDate = '--';
          _currentTime = '--';
        });
        _showSuccessBanner(
          tr(
            'Consulta cancelada. O doente mantém-se na lista.',
            'Appointment cancelled. Patient remains in the list.',
          ),
          bgColor: Colors.redAccent,
        );
      }
    } catch (e) {
      debugPrint("Erro ao cancelar consulta: $e");
    }
  }

  void _confirmCancelDialog() {
    final dialogBg = isHighContrast ? Colors.black : const Color(0xFF141923);
    final mainText = isHighContrast ? const Color(0xFFFFD600) : Colors.white;

    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: dialogBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
              color: isHighContrast ? const Color(0xFFFFD600) : Colors.white12),
        ),
        title: Text(
          tr('Cancelar Consulta?', 'Cancel Appointment?'),
          style: TextStyle(color: mainText, fontWeight: FontWeight.bold),
        ),
        content: Text(
          tr(
            'Tens a certeza que queres cancelar a consulta de $_patientName ($_currentDate às $_currentTime)? O doente não será apagado e será notificado no chat.',
            'Are you sure you want to cancel $_patientName\'s appointment ($_currentDate at $_currentTime)? The patient will not be deleted and will be notified in chat.',
          ),
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(
              tr('Manter', 'Keep'),
              style: const TextStyle(color: Colors.white60),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              HapticFeedback.heavyImpact();
              Navigator.pop(dialogCtx);
              await _cancelAppointment();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              tr('Sim, Cancelar', 'Yes, Cancel'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _openRescheduleModalHere() {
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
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
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    tr('Agendar / Remarcar Consulta',
                        'Schedule / Reschedule Appointment'),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr(
                      'Seleciona nova data e hora para $_patientName.',
                      'Select a new date and time for $_patientName.',
                    ),
                    style: const TextStyle(color: Colors.white60, fontSize: 13.5),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 78,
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
                            width: 58,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? _clinicalAccent
                                  : Colors.white.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : Colors.white12,
                              ),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _formatShortDay(date),
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.black
                                        : (isWeekend
                                            ? Colors.white24
                                            : Colors.white70),
                                    fontSize: 11.5,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${date.day}',
                                  style: TextStyle(
                                    color: isSelected
                                        ? Colors.black
                                        : (isWeekend
                                            ? Colors.white24
                                            : Colors.white),
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    tr('Horários Disponíveis', 'Available Slots'),
                    style: TextStyle(
                      color: textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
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
                              horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelectedTime
                                ? _clinicalAccent
                                : Colors.white.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelectedTime
                                  ? Colors.transparent
                                  : Colors.white12,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 15,
                                color: isOccupied
                                    ? Colors.white24
                                    : (isSelectedTime
                                        ? Colors.black
                                        : Colors.white70),
                              ),
                              const SizedBox(width: 6),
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
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: tempSelectedTime.isEmpty
                          ? null
                          : () async {
                              HapticFeedback.heavyImpact();
                              Navigator.pop(sheetCtx);
                              await _rescheduleDirectly(
                                newDate: tempSelectedDate,
                                newTime: tempSelectedTime,
                              );
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _clinicalAccent,
                        foregroundColor: Colors.black,
                        disabledBackgroundColor: Colors.white12,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        tr('Confirmar Data', 'Confirm Date'),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _saveTherapeuticParams({
    required int ic,
    required int isf,
    required int target,
    required int basal,
  }) async {
    setState(() {
      _icRatio = ic;
      _isf = isf;
      _targetGlucose = target;
      _basalUnits = basal;
    });

    try {
      await FirebaseFirestore.instance
          .collection('appointments')
          .doc(_patientId)
          .set({
        'patientId': _patientId,
        'patientName': _patientName,
        'initials': _initials,
        'clinicalSummary': {
          'icRatio': ic,
          'isf': isf,
          'targetGlucose': target,
          'basalUnits': basal,
        },
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final String chatMsg = tr(
        '💊 A Dra. Joana Sílvia atualizou o teu plano terapêutico: Rácio I:C 1U:${ic}g • ISF ${isf} mg/dL • Alvo ${target} mg/dL • Basal ${basal}U/dia.',
        '💊 Dra. Joana Sílvia updated your therapy plan: I:C Ratio 1U:${ic}g • ISF ${isf} mg/dL • Target ${target} mg/dL • Basal ${basal}U/day.',
      );

      await FirebaseFirestore.instance.collection('chat_$_patientId').add({
        'text': chatMsg,
        'senderId': currentUserId.isNotEmpty ? currentUserId : 'medica_joana',
        'timestamp': FieldValue.serverTimestamp(),
      });

      _showSuccessBanner(
        tr('Plano terapêutico atualizado!', 'Therapy plan updated!'),
      );
    } catch (e) {
      debugPrint('Erro ao guardar parâmetros terapêuticos: $e');
    }
  }

  void _openTherapyAdjustDialog() {
    int tempIc = _icRatio;
    int tempIsf = _isf;
    int tempTarget = _targetGlucose;
    int tempBasal = _basalUnits;

    final dialogBg = isHighContrast ? Colors.black : const Color(0xFF141923);
    final mainText = isHighContrast ? const Color(0xFFFFD600) : Colors.white;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) {
          Widget stepperRow(String label, String valueStr, VoidCallback onMinus,
              VoidCallback onPlus) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(label,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 13.5)),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: onMinus,
                        icon: const Icon(Icons.remove_circle_outline,
                            color: Colors.white60, size: 22),
                      ),
                      SizedBox(
                        width: 82,
                        child: Text(
                          valueStr,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _clinicalAccent,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: onPlus,
                        icon: Icon(Icons.add_circle_outline,
                            color: _clinicalAccent, size: 22),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }

          return AlertDialog(
            backgroundColor: dialogBg,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(
                  color: isHighContrast
                      ? const Color(0xFFFFD600)
                      : Colors.white12),
            ),
            title: Text(
              tr('Ajustar Parâmetros Terapêuticos',
                  'Adjust Therapeutic Parameters'),
              style: TextStyle(
                  color: mainText, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  stepperRow(
                    tr('Rácio Insulina : Hidratos', 'Insulin : Carb Ratio'),
                    '1U : ${tempIc}g',
                    () => setDialogState(
                        () => tempIc = (tempIc - 1).clamp(4, 30)),
                    () => setDialogState(
                        () => tempIc = (tempIc + 1).clamp(4, 30)),
                  ),
                  stepperRow(
                    tr('Fator Sensibilidade (ISF)', 'Sensitivity Factor (ISF)'),
                    '1U : $tempIsf',
                    () => setDialogState(
                        () => tempIsf = (tempIsf - 5).clamp(15, 120)),
                    () => setDialogState(
                        () => tempIsf = (tempIsf + 5).clamp(15, 120)),
                  ),
                  stepperRow(
                    tr('Alvo Glicémico', 'Target Glucose'),
                    '$tempTarget mg/dL',
                    () => setDialogState(
                        () => tempTarget = (tempTarget - 5).clamp(85, 140)),
                    () => setDialogState(
                        () => tempTarget = (tempTarget + 5).clamp(85, 140)),
                  ),
                  stepperRow(
                    tr('Insulina Basal Diária', 'Daily Basal Insulin'),
                    '$tempBasal U/dia',
                    () => setDialogState(
                        () => tempBasal = (tempBasal - 1).clamp(4, 60)),
                    () => setDialogState(
                        () => tempBasal = (tempBasal + 1).clamp(4, 60)),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogCtx),
                child: Text(tr('Cancelar', 'Cancel'),
                    style: const TextStyle(color: Colors.white60)),
              ),
              ElevatedButton(
                onPressed: () async {
                  HapticFeedback.mediumImpact();
                  Navigator.pop(dialogCtx);
                  await _saveTherapeuticParams(
                    ic: tempIc,
                    isf: tempIsf,
                    target: tempTarget,
                    basal: tempBasal,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: _clinicalAccent,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  tr('Guardar & Notificar', 'Save & Notify'),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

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
    final int hypoInt = int.tryParse(
            (_summary['recentHypos'] ?? (_isMaria ? '3' : '4')).toString()) ??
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

  // --- CARTÃO 1 DIREITA: GESTÃO DA CONSULTA ---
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.event_available, size: 18, color: _clinicalAccent),
                  const SizedBox(width: 8),
                  Text(
                    tr('Gestão da Consulta', 'Appointment Management'),
                    style: TextStyle(
                      color: mainTextColor,
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (_isCancelled)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.redAccent.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border:
                        Border.all(color: Colors.redAccent.withOpacity(0.5)),
                  ),
                  child: Text(
                    tr('Cancelada', 'Cancelled'),
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '${tr('Tipo', 'Type')}: ${widget.appointmentData['type'] ?? tr('Consulta', 'Appointment')}',
            style: TextStyle(color: mainTextColor, fontSize: 13.5),
          ),
          const SizedBox(height: 4),
          Text(
            _isCancelled
                ? '${tr('Estado', 'Status')}: ${tr('Sem consulta agendada (Cancelada)', 'No scheduled visit (Cancelled)')}'
                : '${tr('Data e Hora', 'Date & Time')}: $_currentDate • $_currentTime',
            style: TextStyle(
                color: _isCancelled ? Colors.redAccent : _clinicalAccent,
                fontSize: 13.5,
                fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '${tr('Tendência ROC', 'ROC Trend')}: ${trendInfo.symbol} ${trendInfo.localizedLabel()} • ${tr('Hipos', 'Hypos')}: $recentHypos • ${tr('Bólus ≥15U', 'Bolus ≥15U')}: $highBolusCount',
            style: TextStyle(color: subTextColor, fontSize: 12.5),
          ),
          const SizedBox(height: 6),
          Text(
            '${tr('Contexto', 'Context')}: $contextNote',
            style: TextStyle(color: mainTextColor, fontSize: 12.5),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _openRescheduleModalHere,
                  icon: const Icon(Icons.edit_calendar, size: 17),
                  label: Text(
                    _isCancelled
                        ? tr('Agendar Nova', 'Schedule New')
                        : tr('Remarcar', 'Reschedule'),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isHighContrast
                        ? const Color(0xFFFFD600)
                        : const Color(0xFF3B82F6),
                    foregroundColor:
                        isHighContrast ? Colors.black : Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
              if (!_isCancelled) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _confirmCancelDialog,
                    icon: const Icon(Icons.event_busy, size: 17),
                    label: Text(
                      tr('Cancelar', 'Cancel'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // --- CARTÃO 2 DIREITA: PARÂMETROS TERAPÊUTICOS ---
  Widget _buildTherapeuticParamsCard({
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
    Widget paramTile(String label, String value) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: subTextColor, fontSize: 11)),
            const SizedBox(height: 3),
            Text(
              value,
              style: TextStyle(
                color: _clinicalAccent,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      );
    }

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
              Row(
                children: [
                  Icon(Icons.tune, size: 18, color: _clinicalAccent),
                  const SizedBox(width: 8),
                  Text(
                    tr('Parâmetros Terapêuticos', 'Therapeutic Parameters'),
                    style: TextStyle(
                      color: mainTextColor,
                      fontSize: 15.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              TextButton.icon(
                onPressed: _openTherapyAdjustDialog,
                icon: Icon(Icons.edit, size: 15, color: _clinicalAccent),
                label: Text(
                  tr('Ajustar', 'Adjust'),
                  style: TextStyle(
                    color: _clinicalAccent,
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: paramTile(
                  tr('Rácio I:C', 'I:C Ratio'),
                  '1U : ${_icRatio}g',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: paramTile(
                  tr('Sensibilidade (ISF)', 'Sensitivity (ISF)'),
                  '1U : $_isf mg/dL',
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: paramTile(
                  tr('Alvo Glicémico', 'Target Glucose'),
                  '$_targetGlucose mg/dL',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: paramTile(
                  tr('Insulina Basal', 'Basal Insulin'),
                  '$_basalUnits U/dia',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- CARTÃO 3 DIREITA: ÚLTIMOS BÓLUS & REFEIÇÕES ---
  Widget _buildRecentEventsCard({
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
    final events = _isMaria
        ? [
            {
              'time': '13:15',
              'title': tr('Almoço • 65g HC', 'Lunch • 65g Carbs'),
              'dose': '6.5 U (NovoRapid)',
              'glucose': '142 → 168 mg/dL',
            },
            {
              'time': '08:30',
              'title': tr('Pequeno-almoço • 40g HC', 'Breakfast • 40g Carbs'),
              'dose': '4.0 U (NovoRapid)',
              'glucose': '118 → 148 mg/dL',
            },
            {
              'time': '22:00',
              'title': tr('Basal Noturna', 'Night Basal'),
              'dose': '$_basalUnits U (Toujeo)',
              'glucose': '126 mg/dL',
            },
          ]
        : [
            {
              'time': '13:05',
              'title': tr('Almoço • 72g HC', 'Lunch • 72g Carbs'),
              'dose': '6.0 U (Fiasp)',
              'glucose': '118 → 165 mg/dL',
            },
            {
              'time': '08:10',
              'title': tr('Pequeno-almoço • 48g HC', 'Breakfast • 48g Carbs'),
              'dose': '4.0 U (Fiasp)',
              'glucose': '104 → 130 mg/dL',
            },
            {
              'time': '22:30',
              'title': tr('Basal Noturna', 'Night Basal'),
              'dose': '$_basalUnits U (Tresiba)',
              'glucose': '115 mg/dL',
            },
          ];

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
              Icon(Icons.vaccines, size: 18, color: _clinicalAccent),
              const SizedBox(width: 8),
              Text(
                tr('Últimos Bólus & Refeições', 'Recent Boluses & Meals'),
                style: TextStyle(
                  color: mainTextColor,
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...events.map((ev) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.03),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.white10),
                ),
                child: Row(
                  children: [
                    Text(
                      ev['time']!,
                      style: TextStyle(
                        color: _clinicalAccent,
                        fontWeight: FontWeight.bold,
                        fontSize: 12.5,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            ev['title']!,
                            style: TextStyle(
                              color: mainTextColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${ev['dose']}  •  ${ev['glucose']}',
                            style:
                                TextStyle(color: subTextColor, fontSize: 11.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- CARTÃO 4 DIREITA: NOTAS CLÍNICAS DA CONSULTA ---
  Widget _buildClinicalNotesCard({
    required Color cardColor,
    required Color borderColor,
    required Color mainTextColor,
    required Color subTextColor,
  }) {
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
              Icon(Icons.note_alt_outlined, size: 18, color: _clinicalAccent),
              const SizedBox(width: 8),
              Text(
                tr('Notas Clínicas da Consulta', 'Clinical Consultation Notes'),
                style: TextStyle(
                  color: mainTextColor,
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _clinicalNotesController,
            maxLines: 3,
            style: TextStyle(color: mainTextColor, fontSize: 13.5),
            decoration: InputDecoration(
              hintText: tr(
                'Registar observações clínicas, ajustes sugeridos ou recomendações...',
                'Record clinical observations, suggested adjustments or recommendations...',
              ),
              hintStyle: TextStyle(color: subTextColor, fontSize: 12.5),
              filled: true,
              fillColor: Colors.white.withOpacity(0.03),
              contentPadding: const EdgeInsets.all(12),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.white12),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: _clinicalAccent),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSavingNotes ? null : _saveClinicalNotes,
              icon: _isSavingNotes
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : const Icon(Icons.save_outlined, size: 17),
              label: Text(
                tr('Guardar Notas Clínicas', 'Save Clinical Notes'),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _clinicalAccent,
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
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
    final borderColor =
        isHighContrast ? _clinicalAccent : Colors.white.withOpacity(0.08);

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
          final therapyCard = _buildTherapeuticParamsCard(
            cardColor: cardColor,
            borderColor: borderColor,
            mainTextColor: mainTextColor,
            subTextColor: subTextColor,
          );
          final eventsCard = _buildRecentEventsCard(
            cardColor: cardColor,
            borderColor: borderColor,
            mainTextColor: mainTextColor,
            subTextColor: subTextColor,
          );
          final notesCard = _buildClinicalNotesCard(
            cardColor: cardColor,
            borderColor: borderColor,
            mainTextColor: mainTextColor,
            subTextColor: subTextColor,
          );

          if (kIsWeb && constraints.maxWidth >= 700) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1240),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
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
                        child: ListView(
                          children: [
                            appointmentCard,
                            const SizedBox(height: 16),
                            therapyCard,
                            const SizedBox(height: 16),
                            eventsCard,
                            const SizedBox(height: 16),
                            notesCard,
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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
              const SizedBox(height: 16),
              therapyCard,
              const SizedBox(height: 16),
              eventsCard,
              const SizedBox(height: 16),
              notesCard,
              const SizedBox(height: 32),
            ],
          );
        },
      ),
    );
  }
}