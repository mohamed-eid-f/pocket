import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;

import '../../logic/cubit/transaction_cubit.dart';
// قم بتغيير هذه المسارات (Imports) لتطابق أسماء الملفات ومجلدات مشروعك الحقيقية

class AdvancedReportsView extends StatefulWidget {
  const AdvancedReportsView({super.key});

  @override
  State<AdvancedReportsView> createState() => _AdvancedReportsViewState();
}

class _AdvancedReportsViewState extends State<AdvancedReportsView> {
  String _selectedPeriod =
      'day'; // الفترات الافتراضية: 'day', 'week', 'month', 'custom'
  DateTimeRange? _customDateRange;

  // دالة لفتح نافذة اختيار تاريخ مخصص (من .. إلى)
  Future<void> _pickCustomRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: _customDateRange,
      locale: const Locale('ar'),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.teal, // لون الهيدر والتواريخ المحددة
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        _customDateRange = picked;
        _selectedPeriod = 'custom';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير والتحليلات المتقدمة'),
        centerTitle: true,
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: BlocBuilder<TransactionCubit, TransactionState>(
        builder: (context, state) {
          // 1. التحقق من حالة جلب البيانات من الـ Hive
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is TransactionLoaded) {
            // جلب كل المعاملات الحقيقية المخزنة في قاعدة البيانات
            final allTransactions = state.transactions;

            // 2. استدعاء الدالة الذكية لفرز وتجميع المعاملات بناءً على الفلتر المختار
            final reportRows = context
                .read<TransactionCubit>()
                .generateAdvancedReport(
                  allTransactions: allTransactions,
                  periodType: _selectedPeriod,
                  customStartDate: _customDateRange?.start,
                  customEndDate: _customDateRange?.end,
                );

            return Column(
              children: [
                // شريط أزرار الاختيار العلوي (يومي - أسبوعي - شهري - مخصص)
                // شريط أزرار الاختيار العلوي (يومي - أسبوعي - شهري - مخصص)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12.0,
                    horizontal: 8.0,
                  ),
                  child: Directionality(
                    textDirection: TextDirection.values.byName(
                      'rtl',
                    ), // تحديد اتجاه العناصر من اليمين إلى اليسار هنا
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildPeriodButton('day', 'يومي 📆'),
                          _buildPeriodButton('week', 'أسبوعي 🔄'),
                          _buildPeriodButton('month', 'شهري 🗓️'),
                          const SizedBox(width: 4),
                          ElevatedButton.icon(
                            onPressed: _pickCustomRange,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _selectedPeriod == 'custom'
                                  ? Colors.teal
                                  : Colors.grey.shade200,
                              foregroundColor: _selectedPeriod == 'custom'
                                  ? Colors.white
                                  : Colors.black87,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                            icon: const Icon(Icons.date_range, size: 18),
                            label: Text(
                              _customDateRange == null
                                  ? 'تاريخ مخصص'
                                  : 'مخصص: ${intl.DateFormat('MM-dd').format(_customDateRange!.start)} إلى ${intl.DateFormat('MM-dd').format(_customDateRange!.end)}',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const Divider(height: 1),

                // 3. عرض قائمة التقارير المالية المجمعة
                Expanded(
                  child: reportRows.isEmpty
                      ? const Center(
                          child: Text(
                            'لا توجد معاملات مسجلة لهذه الفترة الزرقاء.',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(12),
                          itemCount: reportRows.length,
                          itemBuilder: (context, index) {
                            final report = reportRows[index];
                            final isProfit = report.net >= 0;

                            return Card(
                              margin: const EdgeInsets.symmetric(vertical: 8),
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    // النطاق الزمني أو التاريخ في الأعلى
                                    Text(
                                      report.title,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blueGrey,
                                      ),
                                      textAlign: TextAlign.right,
                                      textDirection: TextDirection.rtl,
                                    ),
                                    const SizedBox(height: 14),

                                    // تفاصيل الوارد والمصروف المقسمة
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceAround,
                                      children: [
                                        _buildFinanceColumn(
                                          'المصروفات 🛑',
                                          report.expense,
                                          Colors.red.shade700,
                                        ),
                                        _buildFinanceColumn(
                                          'الإيرادات 🟢',
                                          report.income,
                                          Colors.green.shade700,
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 24, thickness: 0.5),

                                    // حساب الربح أو الخسارة الصافي
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isProfit
                                                ? Colors.green.shade50
                                                : Colors.red.shade50,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            '${isProfit ? "+" : ""}${report.net.toStringAsFixed(2)} ج.م',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: isProfit
                                                  ? Colors.green.shade800
                                                  : Colors.red.shade800,
                                              fontFamily: 'monospace',
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          isProfit
                                              ? 'صافي الأرباح ✨'
                                              : 'صافي العجز / الخسارة ⚠️',
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            );
          }

          return const Center(
            child: Text('جاري تهيئة ومعالجة التقارير الحية...'),
          );
        },
      ),
    );
  }

  // ودجت بناء أزرار تبديل الفترات (يومي - أسبوعي - شهري)
  Widget _buildPeriodButton(String type, String label) {
    final isSelected = _selectedPeriod == type;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        selectedColor: Colors.teal,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        onSelected: (val) {
          if (val) {
            setState(() {
              _selectedPeriod = type;
              if (type != 'custom')
                _customDateRange =
                    null; // تصفية التاريخ المخصص عند اختيار فترة جاهزة
            });
          }
        },
      ),
    );
  }

  // ودجت داخلية لتنسيق أرقام الإيرادات والمصروفات
  Widget _buildFinanceColumn(String label, double amount, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 6),
        Text(
          '${amount.toStringAsFixed(2)} ج.م',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: color,
            fontFamily: 'monospace',
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
