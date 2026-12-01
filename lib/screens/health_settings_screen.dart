import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_data.dart';

class HealthSettingsScreen extends StatefulWidget {
  const HealthSettingsScreen({super.key});

  @override
  State<HealthSettingsScreen> createState() => _HealthSettingsScreenState();
}

class _HealthSettingsScreenState extends State<HealthSettingsScreen> {
  late final TextEditingController _lowTargetCtrl;
  late final TextEditingController _highTargetCtrl;
  late final TextEditingController _icrCtrl;
  late final TextEditingController _isfCtrl;
  late final TextEditingController _basalCtrl;

  String? _lowError;
  String? _highError;
  String? _icrError;
  String? _isfError;
  String? _basalError;

  bool _predictiveAlerts = true;
  bool _shareDataWithDoctor = true;

  @override
  void initState() {
    super.initState();
    _lowTargetCtrl = TextEditingController(text: '70');
    _highTargetCtrl = TextEditingController(text: '180');
    _icrCtrl = TextEditingController(text: globalIcr.toStringAsFixed(0));
    _isfCtrl = TextEditingController(text: globalIsf.toStringAsFixed(0));
    _basalCtrl = TextEditingController(text: '14');

    _lowTargetCtrl.addListener(() {
      if (_lowError != null) setState(() => _lowError = null);
    });
    _highTargetCtrl.addListener(() {
      if (_highError != null) setState(() => _highError = null);
    });
    _icrCtrl.addListener(() {
      if (_icrError != null) setState(() => _icrError = null);
    });
    _isfCtrl.addListener(() {
      if (_isfError != null) setState(() => _isfError = null);
    });
    _basalCtrl.addListener(() {
      if (_basalError != null) setState(() => _basalError = null);
    });
  }

  @override
  void dispose() {
    _lowTargetCtrl.dispose();
    _highTargetCtrl.dispose();
    _icrCtrl.dispose();
    _isfCtrl.dispose();
    _basalCtrl.dispose();
    super.dispose();
  }

  String? _validateLowTarget(String raw) {
    final val = parseSafeDouble(raw);
    if (val == null || val < 50 || val > 120) {
      return tr(
        'Mínimo inválido (50–120 mg/dL).',
        'Invalid low target (50–120 mg/dL).',
      );
    }
    return null;
  }

  String? _validateHighTarget(String raw, double? lowVal) {
    final val = parseSafeDouble(raw);
    if (val == null || val < 120 || val > 300) {
      return tr(
        'Máximo inválido (120–300 mg/dL).',
        'Invalid high target (120–300 mg/dL).',
      );
    }
    if (lowVal != null && val <= lowVal) {
      return tr(
        'Deve ser superior ao mínimo.',
        'Must be higher than low target.',
      );
    }
    return null;
  }

  String? _validateBasal(String raw) {
    final val = parseSafeDouble(raw);
    if (val == null || val < 0 || val > 150) {
      return tr(
        'Insulina basal inválida (0–150 U/dia).',
        'Invalid daily basal insulin (0–150 U/day).',
      );
    }
    return null;
  }

  void _saveHealthSettings() {
    final lowErr = _validateLowTarget(_lowTargetCtrl.text);
    final parsedLow = parseSafeDouble(_lowTargetCtrl.text);
    final highErr = _validateHighTarget(_highTargetCtrl.text, parsedLow);
    final icrErr = validateIcr(_icrCtrl.text);
    final isfErr = validateIsf(_isfCtrl.text);
    final basalErr = _validateBasal(_basalCtrl.text);

    if (lowErr != null ||
        highErr != null ||
        icrErr != null ||
        isfErr != null ||
        basalErr != null) {
      setState(() {
        _lowError = lowErr;
        _highError = highErr;
        _icrError = icrErr;
        _isfError = isfErr;
        _basalError = basalErr;
      });
      HapticFeedback.heavyImpact();
      final firstError = lowErr ?? highErr ?? icrErr ?? isfErr ?? basalErr!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '⚠️ $firstError',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFF43F5E),
        ),
      );
      return;
    }

    HapticFeedback.mediumImpact();
    globalIcr = parseSafeDouble(_icrCtrl.text)!;
    globalIsf = parseSafeDouble(_isfCtrl.text)!;
    saveData();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            '✅ Definições clínicas guardadas! (ICR: ${globalIcr.toStringAsFixed(0)}g/U, ISF: ${globalIsf.toStringAsFixed(0)})',
            '✅ Health Settings Saved! (ICR: ${globalIcr.toStringAsFixed(0)}g/U, ISF: ${globalIsf.toStringAsFixed(0)})',
          ),
          style: TextStyle(
            color: isHighContrast ? Colors.black : Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor:
            isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF2DD4BF),
      ),
    );
    Navigator.pop(context);
  }

  InputDecoration _customInputDeco(String label, String suffix, Color cardColor,
      Color borderColor, Color textColor, Color subTextColor,
      {String? errorText}) {
    final Color errColor =
        isHighContrast ? const Color(0xFFFFD600) : const Color(0xFFF43F5E);
    return InputDecoration(
      labelText: label,
      errorText: errorText,
      errorMaxLines: 2,
      errorStyle: TextStyle(
          color: errColor, fontSize: 12, fontWeight: FontWeight.w600),
      labelStyle: TextStyle(color: subTextColor, fontSize: 13),
      suffixText: suffix,
      suffixStyle: TextStyle(color: subTextColor, fontWeight: FontWeight.bold),
      filled: true,
      fillColor: isHighContrast ? Colors.black : cardColor,
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide:
              BorderSide(color: borderColor, width: isHighContrast ? 2 : 1)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
              color: isHighContrast
                  ? const Color(0xFFFFD600)
                  : const Color(0xFF3B82F6),
              width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: errColor, width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: errColor, width: 2)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
    final actionColor =
        isHighContrast ? const Color(0xFFFFD600) : const Color(0xFF3B82F6);

    final List<TextInputFormatter> numericFormatters = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      LengthLimitingTextInputFormatter(5),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: mainTextColor, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(tr('Definições Clínicas', 'Health Settings'),
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: mainTextColor)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // --- GLUCOSE TARGETS ---
              Text(tr('ALVOS DE GLICEMIA', 'GLUCOSE TARGETS'),
                  style: TextStyle(
                      color: subTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _lowTargetCtrl,
                      inputFormatters: numericFormatters,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                      decoration: _customInputDeco(
                        tr('Limite Mínimo', 'Low Target'),
                        'mg/dL',
                        cardColor,
                        borderColor,
                        mainTextColor,
                        subTextColor,
                        errorText: _lowError,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _highTargetCtrl,
                      inputFormatters: numericFormatters,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                      decoration: _customInputDeco(
                        tr('Limite Máximo', 'High Target'),
                        'mg/dL',
                        cardColor,
                        borderColor,
                        mainTextColor,
                        subTextColor,
                        errorText: _highError,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // --- INSULIN PARAMETERS ---
              Text(tr('PARÂMETROS DE INSULINA', 'INSULIN PARAMETERS'),
                  style: TextStyle(
                      color: subTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2)),
              const SizedBox(height: 12),
              TextFormField(
                controller: _icrCtrl,
                inputFormatters: numericFormatters,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: _customInputDeco(
                  tr('Rácio Insulina/Hidratos (1–150)',
                      'Insulin-to-Carb Ratio (1–150)'),
                  'g / U',
                  cardColor,
                  borderColor,
                  mainTextColor,
                  subTextColor,
                  errorText: _icrError,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _isfCtrl,
                inputFormatters: numericFormatters,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: _customInputDeco(
                  tr('Fator de Sensibilidade (5–400)',
                      'Insulin Sensitivity Factor (5–400)'),
                  'mg/dL / U',
                  cardColor,
                  borderColor,
                  mainTextColor,
                  subTextColor,
                  errorText: _isfError,
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _basalCtrl,
                inputFormatters: numericFormatters,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: _customInputDeco(
                  tr('Insulina Basal Diária (0–150)',
                      'Daily Basal Insulin (0–150)'),
                  'U',
                  cardColor,
                  borderColor,
                  mainTextColor,
                  subTextColor,
                  errorText: _basalError,
                ),
              ),
              const SizedBox(height: 32),

              // --- PREFERENCES & ALERTS ---
              Text(tr('PREFERÊNCIAS & ALERTAS', 'PREFERENCES & ALERTS'),
                  style: TextStyle(
                      color: subTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2)),
              const SizedBox(height: 12),
              Container(
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: borderColor, width: isHighContrast ? 2 : 1),
                ),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: Text(
                          tr('Alertas Preditivos', 'Predictive Alerts'),
                          style: TextStyle(
                              color: mainTextColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(
                          tr('Avisar antes de hipoglicemia',
                              'Warn before hypoglycemia'),
                          style: TextStyle(color: subTextColor, fontSize: 12)),
                      activeColor: isHighContrast ? Colors.black : actionColor,
                      activeTrackColor:
                          isHighContrast ? const Color(0xFFFFD600) : null,
                      value: _predictiveAlerts,
                      onChanged: (bool value) {
                        HapticFeedback.lightImpact();
                        setState(() => _predictiveAlerts = value);
                      },
                    ),
                    Divider(
                        color: borderColor,
                        height: 1,
                        indent: 20,
                        endIndent: 20,
                        thickness: isHighContrast ? 2 : 1),
                    SwitchListTile(
                      title: Text(
                          tr('Partilhar com o Médico', 'Share with Doctor'),
                          style: TextStyle(
                              color: mainTextColor,
                              fontSize: 15,
                              fontWeight: FontWeight.w500)),
                      subtitle: Text(
                          tr('Sincronizar relatórios no Centro de Saúde',
                              'Auto-sync reports to Care Hub'),
                          style: TextStyle(color: subTextColor, fontSize: 12)),
                      activeColor: isHighContrast ? Colors.black : actionColor,
                      activeTrackColor:
                          isHighContrast ? const Color(0xFFFFD600) : null,
                      value: _shareDataWithDoctor,
                      onChanged: (bool value) {
                        HapticFeedback.lightImpact();
                        setState(() => _shareDataWithDoctor = value);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // --- BOTÃO GRAVAR ---
              GestureDetector(
                onTap: _saveHealthSettings,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  decoration: BoxDecoration(
                    color: isHighContrast ? const Color(0xFFFFD600) : null,
                    gradient: isHighContrast
                        ? null
                        : const LinearGradient(
                            colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: isHighContrast
                        ? null
                        : [
                            BoxShadow(
                                color: const Color(0xFF3B82F6).withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4))
                          ],
                  ),
                  child: Center(
                    child: Text(tr('Guardar Definições', 'Save Settings'),
                        style: TextStyle(
                            color: isHighContrast ? Colors.black : Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}