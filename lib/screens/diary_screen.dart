import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';
import '../app_data.dart';

class DiaryTab extends StatefulWidget {
  const DiaryTab({super.key});

  @override
  State<DiaryTab> createState() => _DiaryTabState();
}

class _DiaryTabState extends State<DiaryTab> {
  String _selectedTab = 'Log Meal';
  bool _isLoadingBarcode = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, double> _calculateDailyTotals() {
    double totalCarbs = 0;
    double totalInsulin = 0;
    for (var item in globalDiary) {
      totalCarbs += (item['carbs'] as num?)?.toDouble() ?? 0.0;
      totalInsulin += (item['insulin'] as num?)?.toDouble() ?? 0.0;
    }
    return {'carbs': totalCarbs, 'insulin': totalInsulin};
  }

  Future<void> _scanBarcode() async {
    HapticFeedback.lightImpact();

    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final bgColor = isHighContrast ? Colors.black : const Color(0xFF090C10);

    try {
      String? barcodeScanRes = await Navigator.push<String>(
        context,
        MaterialPageRoute(
          builder: (context) => Scaffold(
            backgroundColor: bgColor,
            appBar: AppBar(
              title: Text(tr('Digitalizar Código', 'Scan Barcode'),
                  style: TextStyle(
                      color: isHighContrast
                          ? const Color(0xFFFFD600)
                          : Colors.white,
                      fontSize: 16)),
              backgroundColor: cardColor,
              iconTheme: IconThemeData(
                  color:
                      isHighContrast ? const Color(0xFFFFD600) : Colors.white),
            ),
            body: MobileScanner(
              onDetect: (capture) {
                final List<Barcode> barcodes = capture.barcodes;
                if (barcodes.isNotEmpty) {
                  final String? code = barcodes.first.rawValue;
                  if (code != null) {
                    HapticFeedback.mediumImpact();
                    Navigator.pop(context, code);
                  }
                }
              },
            ),
          ),
        ),
      );

      if (barcodeScanRes != null &&
          barcodeScanRes != '-1' &&
          barcodeScanRes.isNotEmpty) {
        setState(() {
          _isLoadingBarcode = true;
        });
        final url = Uri.parse(
            'https://world.openfoodfacts.org/api/v0/product/$barcodeScanRes.json');
        final response = await http.get(url);

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body);
          if (data['status'] == 1) {
            final product = data['product'];
            final double rawCarbs = double.tryParse(
                    (product['nutriments']?['carbohydrates_100g'] ?? 0)
                        .toString()) ??
                0.0;
            final double carbs = rawCarbs.clamp(0.0, 500.0);
            final double insulin =
                (globalIcr > 0 ? (carbs / globalIcr) : 0.0).clamp(0.0, 100.0);

            setState(() {
              globalDiary.insert(0, {
                'title': product['product_name'] ??
                    tr('Produto Desconhecido', 'Unknown Product'),
                'carbs': carbs,
                'insulin': double.parse(insulin.toStringAsFixed(1)),
                'time':
                    '${DateTime.now().hour.toString().padLeft(2, '0')}:${DateTime.now().minute.toString().padLeft(2, '0')}',
                'type': 'meal',
                'imagePath': null,
                'tags': []
              });
            });
            saveData();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content:
                      Text(tr('✅ Refeição Registada!', '✅ Meal Logged!')),
                  backgroundColor: isHighContrast
                      ? const Color(0xFFFFD600)
                      : const Color(0xFF2DD4BF)));
            }
          } else {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(
                      tr('⚠️ Produto não encontrado.', '⚠️ Product not found.')),
                  backgroundColor: Colors.orangeAccent));
            }
          }
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('❌ ${tr('Erro', 'Error')}: $e'),
            backgroundColor: Colors.redAccent));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingBarcode = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = isHighContrast ? Colors.black : const Color(0xFF090C10);

    return ValueListenableBuilder<int>(
      valueListenable: appDataVersion,
      builder: (context, _, __) {
        final totals = _calculateDailyTotals();

        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildTabSelector(),
                const SizedBox(height: 24),
                _buildSearchBar(),
                const SizedBox(height: 24),
                if (_selectedTab == 'Log Meal') ...[
                  _buildNutritionSummaryCard(totals['carbs'] ?? 0),
                  const SizedBox(height: 24),
                  Text(tr('Hoje', 'Today'),
                      style: TextStyle(
                          color: isHighContrast
                              ? const Color(0xFFFFD600)
                              : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                ] else ...[
                  Text(
                      tr('Todo o Histórico (${globalDiary.length})',
                          'All History (${globalDiary.length})'),
                      style: TextStyle(
                          color: isHighContrast
                              ? const Color(0xFFFFD600)
                              : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                ],
                _buildDiaryList(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final mainTextColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.white;
    final subTextColor = isHighContrast ? Colors.white : const Color(0xFF64748B);
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.05);
    final iconColor = isHighContrast ? const Color(0xFFFFD600) : Colors.white54;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tr('Nutrição', 'Nutrition'),
                style: TextStyle(
                    color: mainTextColor,
                    fontSize: 26,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(tr('Alimenta os teus objetivos', 'Fuel your goals'),
                style: TextStyle(color: subTextColor, fontSize: 14)),
          ],
        ),
        GestureDetector(
          onTap: () {
            HapticFeedback.lightImpact();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(tr(
                    '⏰ Lembretes de refeição ativos (8:00, 13:00, 20:00).',
                    '⏰ Meal logging reminders active (8:00, 13:00, 20:00).')),
                duration: const Duration(seconds: 2),
              ),
            );
          },
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cardColor,
              shape: BoxShape.circle,
              border: Border.all(
                  color: borderColor, width: isHighContrast ? 2 : 1),
            ),
            child: Icon(Icons.alarm, color: iconColor, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildTabSelector() {
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.transparent;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 0),
      ),
      child: Row(
        children: [
          _buildTabButton('Log Meal', tr('Refeições', 'Log Meal')),
          _buildTabButton('History', tr('Histórico', 'History')),
        ],
      ),
    );
  }

  Widget _buildTabButton(String key, String label) {
    final isSelected = _selectedTab == key;
    const neonGradient =
        LinearGradient(colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)]);

    BoxDecoration? decoration;
    if (isSelected) {
      decoration = isHighContrast
          ? BoxDecoration(
              color: const Color(0xFFFFD600),
              borderRadius: BorderRadius.circular(24))
          : BoxDecoration(
              gradient: neonGradient,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                  BoxShadow(
                      color: const Color(0xFF3B82F6).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4))
                ]);
    }

    final textColor = isSelected
        ? (isHighContrast ? Colors.black : Colors.white)
        : (isHighContrast ? Colors.white : Colors.white54);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _selectedTab = key);
        },
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: decoration,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.05);

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 1),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: tr('Pesquisar alimento ou código de barras',
              'Search food or scan barcode'),
          hintStyle: TextStyle(
              color: isHighContrast ? Colors.white54 : Colors.white38),
          prefixIcon: Icon(Icons.search,
              color:
                  isHighContrast ? const Color(0xFFFFD600) : Colors.white54),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_searchQuery.isNotEmpty)
                IconButton(
                  icon: Icon(Icons.close,
                      color: isHighContrast
                          ? const Color(0xFFFFD600)
                          : Colors.white54,
                      size: 18),
                  onPressed: () {
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  },
                ),
              IconButton(
                icon: _isLoadingBarcode
                    ? SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: isHighContrast
                                ? const Color(0xFFFFD600)
                                : Colors.white54))
                    : Icon(Icons.qr_code_scanner,
                        color: isHighContrast
                            ? const Color(0xFFFFD600)
                            : Colors.white54),
                onPressed: _isLoadingBarcode ? null : _scanBarcode,
              ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildNutritionSummaryCard(double dynamicCarbs) {
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor = isHighContrast
        ? const Color(0xFFFFD600)
        : Colors.white.withOpacity(0.05);

    final int carbsGrams = dynamicCarbs.round();
    final int proteinGrams = (dynamicCarbs * 0.22).round();
    final int fatsGrams = (dynamicCarbs * 0.14).round();
    final int totalCalories =
        (carbsGrams * 4) + (proteinGrams * 4) + (fatsGrams * 9);

    final bool hasData = dynamicCarbs > 0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 1),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 120,
            height: 120,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 0,
                    centerSpaceRadius: 45,
                    startDegreeOffset: -90,
                    sections: hasData
                        ? [
                            PieChartSectionData(
                                color: isHighContrast
                                    ? Colors.white
                                    : const Color(0xFFE81CFF),
                                value: proteinGrams.toDouble(),
                                title: '',
                                radius: 10),
                            PieChartSectionData(
                                color: isHighContrast
                                    ? const Color(0xFFFFD600)
                                    : const Color(0xFF3B82F6),
                                value: carbsGrams.toDouble(),
                                title: '',
                                radius: 10),
                            PieChartSectionData(
                                color: isHighContrast
                                    ? Colors.grey
                                    : const Color(0xFF2DD4BF),
                                value: fatsGrams.toDouble(),
                                title: '',
                                radius: 10),
                          ]
                        : [
                            PieChartSectionData(
                                color: Colors.white12,
                                value: 1,
                                title: '',
                                radius: 10),
                          ],
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('$totalCalories',
                          style: TextStyle(
                              color: isHighContrast
                                  ? const Color(0xFFFFD600)
                                  : Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold)),
                      Text(tr('Calorias', 'Calories'),
                          style: TextStyle(
                              color: isHighContrast
                                  ? Colors.white
                                  : Colors.white54,
                              fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              children: [
                _buildMacroRow(
                    isHighContrast ? Colors.white : const Color(0xFFE81CFF),
                    tr('Proteína', 'Protein'),
                    '${proteinGrams}g'),
                const SizedBox(height: 12),
                _buildMacroRow(
                    isHighContrast
                        ? const Color(0xFFFFD600)
                        : const Color(0xFF3B82F6),
                    tr('Hidratos', 'Carbs'),
                    '${carbsGrams}g'),
                const SizedBox(height: 12),
                _buildMacroRow(
                    isHighContrast ? Colors.grey : const Color(0xFF2DD4BF),
                    tr('Gorduras', 'Fats'),
                    '${fatsGrams}g'),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMacroRow(Color color, String name, String amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.stop_circle_outlined, color: color, size: 16),
            const SizedBox(width: 8),
            Text(name,
                style: TextStyle(
                    color: isHighContrast ? Colors.white : Colors.white70,
                    fontSize: 14)),
          ],
        ),
        Text(amount,
            style: TextStyle(
                color:
                    isHighContrast ? const Color(0xFFFFD600) : Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _buildDiaryList() {
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);
    final borderColor =
        isHighContrast ? const Color(0xFFFFD600) : Colors.transparent;

    final filteredEntries = <MapEntry<int, dynamic>>[];
    for (int i = 0; i < globalDiary.length; i++) {
      final item = globalDiary[i];
      final title = (item['title'] ?? '').toString().toLowerCase();
      final tags = (item['tags'] as List?)?.join(' ').toLowerCase() ?? '';
      if (_searchQuery.isEmpty ||
          title.contains(_searchQuery) ||
          tags.contains(_searchQuery)) {
        filteredEntries.add(MapEntry(i, item));
      }
    }

    if (filteredEntries.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 40),
          child: Column(
            children: [
              Lottie.network(
                'https://lottie.host/233076a0-5cb0-4f51-b06f-f6bb2d174780/kC6H40z2H8.json',
                width: 150,
                height: 150,
                errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.restaurant,
                    size: 64,
                    color: Colors.white.withOpacity(0.3)),
              ),
              const SizedBox(height: 16),
              Text(
                  _searchQuery.isEmpty
                      ? tr('Ainda não há refeições registadas.',
                          'No meals logged yet.')
                      : tr('Sem resultados para "$_searchQuery".',
                          'No matching entries for "$_searchQuery".'),
                  style: TextStyle(
                      color: isHighContrast ? Colors.white : Colors.white54,
                      fontSize: 14)),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: borderColor, width: isHighContrast ? 2 : 0),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: filteredEntries.length,
        separatorBuilder: (context, index) => Divider(
            color: isHighContrast
                ? const Color(0xFFFFD600)
                : Colors.white.withOpacity(0.05),
            height: 1,
            indent: 70,
            thickness: isHighContrast ? 2 : 1),
        itemBuilder: (context, idx) {
          final originalIndex = filteredEntries[idx].key;
          final item = filteredEntries[idx].value;
          final String? imgPath = item['imagePath'];
          final String heroTag = 'hero_icon_$originalIndex';

          return InkWell(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(
                    builder: (_) => DiaryDetailScreen(
                        itemIndex: originalIndex, heroTag: heroTag)))
                .then((_) => setState(() {})),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Hero(
                    tag: heroTag,
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: isHighContrast
                          ? Colors.transparent
                          : Colors.white.withOpacity(0.05),
                      backgroundImage:
                          imgPath != null ? FileImage(File(imgPath)) : null,
                      child: imgPath == null
                          ? Icon(Icons.restaurant,
                              color: isHighContrast
                                  ? const Color(0xFFFFD600)
                                  : Colors.white54)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item['title'],
                            style: TextStyle(
                                color: isHighContrast
                                    ? const Color(0xFFFFD600)
                                    : Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 4),
                        Text(
                            '${item['time']} • ${item['carbs']}g ${tr('hidratos', 'carbs')} • ${item['insulin']}U',
                            style: TextStyle(
                                color: isHighContrast
                                    ? Colors.white
                                    : Colors.white54,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right,
                      color: isHighContrast
                          ? const Color(0xFFFFD600)
                          : Colors.white38,
                      size: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// ECRÃ DE EDIÇÃO E DETALHE DO DIÁRIO
// ==========================================
class DiaryDetailScreen extends StatefulWidget {
  final int itemIndex;
  final String heroTag;
  const DiaryDetailScreen(
      {super.key, required this.itemIndex, required this.heroTag});

  @override
  State<DiaryDetailScreen> createState() => _DiaryDetailScreenState();
}

class _DiaryDetailScreenState extends State<DiaryDetailScreen> {
  late TextEditingController tCtrl, cCtrl, iCtrl, hCtrl;
  String? _timeError;
  String? _titleError;
  String? _carbsError;
  String? _insulinError;

  List<String> get _availableTags => [
        tr('🏋️ Pós-Treino', '🏋️ Post-Workout'),
        tr('🤒 Doente', '🤒 Sick'),
        tr('😤 Stress', '😤 Stress'),
        tr('🏃 Ativo', '🏃 Active'),
      ];
  late List<String> _selectedTags;

  @override
  void initState() {
    super.initState();
    final item = globalDiary[widget.itemIndex];
    tCtrl = TextEditingController(text: item['title']);
    cCtrl = TextEditingController(text: item['carbs'].toString());
    iCtrl = TextEditingController(text: item['insulin'].toString());
    hCtrl = TextEditingController(text: item['time']);
    _selectedTags =
        item['tags'] != null ? List<String>.from(item['tags']) : [];

    hCtrl.addListener(() {
      if (_timeError != null) setState(() => _timeError = null);
    });
    tCtrl.addListener(() {
      if (_titleError != null) setState(() => _titleError = null);
    });
    cCtrl.addListener(() {
      if (_carbsError != null) setState(() => _carbsError = null);
    });
    iCtrl.addListener(() {
      if (_insulinError != null) setState(() => _insulinError = null);
    });
  }

  @override
  void dispose() {
    tCtrl.dispose();
    cCtrl.dispose();
    iCtrl.dispose();
    hCtrl.dispose();
    super.dispose();
  }

  String? _validateTime(String raw) {
    final trimmed = raw.trim();
    final match = RegExp(r'^([01]?\d|2[0-3]):([0-5]\d)$').firstMatch(trimmed);
    if (match == null) {
      return tr('Usa o formato HH:MM (ex.: 13:30).',
          'Use HH:MM format (e.g. 13:30).');
    }
    return null;
  }

  void _saveEdits() {
    final String? timeErr = _validateTime(hCtrl.text);
    final String? titleErr = tCtrl.text.trim().isEmpty
        ? tr('Introduz uma descrição.', 'Enter a description.')
        : null;
    final String? carbsErr = validateCarbs(cCtrl.text, allowZero: true);
    final String? insulinErr = validateInsulin(iCtrl.text, allowZero: true);

    final double safeCarbs = parseSafeDouble(cCtrl.text) ?? 0.0;
    final double safeInsulin = parseSafeDouble(iCtrl.text) ?? 0.0;

    String? combinedZeroErr = carbsErr;
    if (carbsErr == null &&
        insulinErr == null &&
        safeCarbs <= 0 &&
        safeInsulin <= 0) {
      combinedZeroErr = tr(
        'Os hidratos ou a insulina devem ser superiores a 0.',
        'Carbs or insulin must be greater than 0.',
      );
    }

    if (timeErr != null ||
        titleErr != null ||
        combinedZeroErr != null ||
        insulinErr != null) {
      setState(() {
        _timeError = timeErr;
        _titleError = titleErr;
        _carbsError = combinedZeroErr;
        _insulinError = insulinErr;
      });
      HapticFeedback.heavyImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '⚠️ ${timeErr ?? titleErr ?? combinedZeroErr ?? insulinErr}',
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.bold),
          ),
          backgroundColor: const Color(0xFFF43F5E),
        ),
      );
      return;
    }

    final parts = hCtrl.text.trim().split(':');
    final formattedTime =
        '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';

    globalDiary[widget.itemIndex]['time'] = formattedTime;
    globalDiary[widget.itemIndex]['title'] = tCtrl.text.trim();
    globalDiary[widget.itemIndex]['carbs'] = safeCarbs;
    globalDiary[widget.itemIndex]['insulin'] = safeInsulin;
    globalDiary[widget.itemIndex]['tags'] = List<String>.from(_selectedTags);
    saveData();

    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(tr('✅ Atualizado!', '✅ Updated!'),
            style: const TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold)),
        backgroundColor:
            isHighContrast ? const Color(0xFFFFD600) : Colors.white));
    Navigator.of(context).pop();
  }

  void _deleteRecord() {
    showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
                backgroundColor:
                    isHighContrast ? Colors.black : const Color(0xFF141923),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                        color: isHighContrast
                            ? const Color(0xFFFFD600)
                            : Colors.white.withOpacity(0.05),
                        width: isHighContrast ? 2 : 1)),
                title: Text(tr('🗑️ Eliminar Registo?', '🗑️ Delete Log?'),
                    style: TextStyle(
                        color: isHighContrast
                            ? const Color(0xFFFFD600)
                            : Colors.white)),
                content: Text(
                    tr('Esta ação não pode ser desfeita.',
                        'This action cannot be undone.'),
                    style: TextStyle(
                        color: isHighContrast ? Colors.white : Colors.white54)),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(tr('Cancelar', 'Cancel'),
                          style: TextStyle(
                              color: isHighContrast
                                  ? Colors.white
                                  : Colors.white54))),
                  ElevatedButton(
                      onPressed: () {
                        globalDiary.removeAt(widget.itemIndex);
                        saveData();
                        Navigator.pop(ctx);
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(tr('🗑️ Eliminado', '🗑️ Deleted'),
                                style: const TextStyle(color: Colors.white)),
                            backgroundColor: isHighContrast
                                ? Colors.black
                                : Colors.redAccent));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: isHighContrast
                              ? const Color(0xFFFFD600)
                              : Colors.redAccent,
                          foregroundColor:
                              isHighContrast ? Colors.black : Colors.white,
                          elevation: 0),
                      child: Text(tr('Eliminar', 'Delete'),
                          style: const TextStyle(fontWeight: FontWeight.bold)))
                ]));
  }

  InputDecoration _customInputDeco(String label, String suffix,
      {String? errorText}) {
    final Color errColor =
        isHighContrast ? const Color(0xFFFFD600) : const Color(0xFFF43F5E);
    return InputDecoration(
      counterText: '',
      labelText: label,
      errorText: errorText,
      errorMaxLines: 2,
      errorStyle: TextStyle(
          color: errColor, fontSize: 12, fontWeight: FontWeight.w600),
      labelStyle: TextStyle(
          color: isHighContrast ? Colors.white : Colors.white54, fontSize: 14),
      suffixText: suffix,
      suffixStyle:
          TextStyle(color: isHighContrast ? Colors.white : Colors.white54),
      filled: true,
      fillColor: isHighContrast ? Colors.black : const Color(0xFF090C10),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
              color: isHighContrast
                  ? const Color(0xFFFFD600)
                  : Colors.white.withOpacity(0.05),
              width: isHighContrast ? 2 : 1)),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
              color: isHighContrast ? const Color(0xFFFFD600) : Colors.white,
              width: 2)),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: errColor, width: 1.5)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: errColor, width: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = globalDiary[widget.itemIndex];
    final String? img = item['imagePath'];

    final bgColor = isHighContrast ? Colors.black : const Color(0xFF090C10);
    final cardColor = isHighContrast ? Colors.black : const Color(0xFF141923);

    final List<TextInputFormatter> numericFormatters = [
      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
      LengthLimitingTextInputFormatter(6),
    ];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
          title: Text(tr('📝 Editar Registo', '📝 Edit Log'),
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color:
                      isHighContrast ? const Color(0xFFFFD600) : Colors.white)),
          backgroundColor: cardColor,
          elevation: 0,
          shape: Border(
              bottom: BorderSide(
                  color: isHighContrast
                      ? const Color(0xFFFFD600)
                      : Colors.white.withOpacity(0.05),
                  width: isHighContrast ? 2 : 1)),
          iconTheme: IconThemeData(
              color: isHighContrast ? const Color(0xFFFFD600) : Colors.white),
          actions: [
            IconButton(
                icon: Icon(Icons.delete_outline,
                    color: isHighContrast
                        ? const Color(0xFFFFD600)
                        : Colors.redAccent),
                onPressed: _deleteRecord)
          ]),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Hero(
              tag: widget.heroTag,
              child: Material(
                type: MaterialType.transparency,
                child: img != null
                    ? SizedBox(
                        width: double.infinity,
                        height: 250,
                        child: Image.file(File(img), fit: BoxFit.cover))
                    : Container(
                        width: double.infinity,
                        height: 150,
                        decoration: BoxDecoration(
                          color: cardColor,
                          border: Border(
                              bottom: BorderSide(
                                  color: isHighContrast
                                      ? const Color(0xFFFFD600)
                                      : Colors.transparent,
                                  width: 2)),
                        ),
                        child: Icon(
                            item['type'] == 'meal'
                                ? Icons.restaurant
                                : Icons.water_drop,
                            size: 40,
                            color: isHighContrast
                                ? const Color(0xFFFFD600)
                                : Colors.white.withOpacity(0.2))),
              ),
            ),
            Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                          controller: hCtrl,
                          maxLength: 5,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(RegExp(r'[0-9:]')),
                          ],
                          style: const TextStyle(color: Colors.white),
                          decoration: _customInputDeco(
                              tr('🕐 Hora (HH:MM)', '🕐 Time (HH:MM)'), '',
                              errorText: _timeError)),
                      const SizedBox(height: 16),
                      TextField(
                          controller: tCtrl,
                          maxLength: 60,
                          style: const TextStyle(color: Colors.white),
                          decoration: _customInputDeco(
                              tr('📝 Descrição', '📝 Description'), '',
                              errorText: _titleError)),
                      const SizedBox(height: 16),
                      TextField(
                          controller: cCtrl,
                          inputFormatters: numericFormatters,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: const TextStyle(color: Colors.white),
                          decoration: _customInputDeco(
                              tr('🍞 Hidratos (máx. 500)',
                                  '🍞 Carbs (max 500)'),
                              'g',
                              errorText: _carbsError)),
                      const SizedBox(height: 16),
                      TextField(
                          controller: iCtrl,
                          inputFormatters: numericFormatters,
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true),
                          style: const TextStyle(color: Colors.white),
                          decoration: _customInputDeco(
                              tr('💉 Insulina (máx. 100)',
                                  '💉 Insulin (max 100)'),
                              'U',
                              errorText: _insulinError)),
                      const SizedBox(height: 24),
                      Text(tr('Etiquetas', 'Tags'),
                          style: TextStyle(
                              color: isHighContrast
                                  ? const Color(0xFFFFD600)
                                  : Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8.0,
                        runSpacing: 8.0,
                        children: _availableTags.map((tag) {
                          final isSelected = _selectedTags.contains(tag);
                          return FilterChip(
                            label: Text(tag,
                                style: TextStyle(
                                    color: isSelected
                                        ? Colors.black
                                        : (isHighContrast
                                            ? Colors.white
                                            : Colors.white54),
                                    fontSize: 12,
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal)),
                            selected: isSelected,
                            selectedColor: isHighContrast
                                ? const Color(0xFFFFD600)
                                : Colors.white,
                            backgroundColor: bgColor,
                            checkmarkColor: Colors.black,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                                side: BorderSide(
                                    color: isSelected
                                        ? Colors.transparent
                                        : (isHighContrast
                                            ? const Color(0xFFFFD600)
                                            : Colors.white.withOpacity(0.05)),
                                    width: isHighContrast ? 2 : 1)),
                            onSelected: (bool selected) {
                              setState(() {
                                if (selected) {
                                  _selectedTags.add(tag);
                                } else {
                                  _selectedTags.remove(tag);
                                }
                              });
                            },
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                          onPressed: _saveEdits,
                          style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: isHighContrast
                                  ? const Color(0xFFFFD600)
                                  : Colors.white,
                              foregroundColor: Colors.black,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8))),
                          child: Text(
                              tr('🔄 Guardar Alterações', '🔄 Update Changes'),
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold)))
                    ]))
          ],
        ),
      ),
    );
  }
}