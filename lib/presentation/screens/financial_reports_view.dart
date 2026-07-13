import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/category_model.dart';
import '../../logic/cubit/category_cubit.dart';
import '../../logic/cubit/transaction_cubit.dart';

class FinancialReportsView extends StatefulWidget {
  const FinancialReportsView({super.key});

  @override
  State<FinancialReportsView> createState() => _FinancialReportsViewState();
}

class _FinancialReportsViewState extends State<FinancialReportsView> {
  // الافتراضي هو عرض تقرير الشهر الحالي من يوم 1 حتى اليوم
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _startDate = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      1,
      0,
      0,
      0,
    );
    _endDate = DateTime.now();
    _fetchFilteredData();
  }

  void _fetchFilteredData() {
    context.read<TransactionCubit>().loadTransactions(
      startDate: _startDate,
      endDate: _endDate,
    );
  }

  // 🎯 تعديل دالة الفلترة السريعة لإرسال التواريخ الصحيحة فوراً
  void _applyQuickPeriod(String periodType) {
    final now = DateTime.now();
    DateTime computedStart = _startDate;
    DateTime computedEnd = now;

    if (periodType == 'day') {
      computedStart = DateTime(now.year, now.month, now.day, 0, 0, 0);
      computedEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    } else if (periodType == 'week') {
      computedStart = now.subtract(const Duration(days: 7));
      computedEnd = now;
    } else if (periodType == 'month') {
      computedStart = DateTime(now.year, now.month, 1, 0, 0, 0);
      computedEnd = now;
    }

    setState(() {
      _startDate = computedStart;
      _endDate = computedEnd;
    });

    // جلب البيانات بالتواريخ المحسوبة الجديدة فوراً
    context.read<TransactionCubit>().loadTransactions(
      startDate: computedStart,
      endDate: computedEnd,
    );
  }

  // دالة فتح ميكانيكية اختيار تاريخ حر ومخصص بالكامل (من وإلى)
  Future<void> _pickCustomDateRange() async {
    final pickedRange = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: DateTimeRange(start: _startDate, end: _endDate),
    );
    if (pickedRange != null) {
      final computedStart = DateTime(
        pickedRange.start.year,
        pickedRange.start.month,
        pickedRange.start.day,
        0,
        0,
        0,
      );
      final computedEnd = DateTime(
        pickedRange.end.year,
        pickedRange.end.month,
        pickedRange.end.day,
        23,
        59,
        59,
      );

      setState(() {
        _startDate = computedStart;
        _endDate = computedEnd;
      });

      context.read<TransactionCubit>().loadTransactions(
        startDate: computedStart,
        endDate: computedEnd,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoryState = context.watch<CategoryCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('تقارير وتحليلات التصنيفات الحرة'),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // شريط أزرار الفلترة الزمنية
          Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 8.0,
              horizontal: 12.0,
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _pickCustomDateRange,
                    icon: const Icon(Icons.date_range),
                    label: const Text('تاريخ مخصص 📅'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => _applyQuickPeriod('month'),
                    child: const Text('هذا الشهر'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => _applyQuickPeriod('week'),
                    child: const Text('آخر 7 أيام'),
                  ),
                  const SizedBox(width: 8),
                  OutlinedButton(
                    onPressed: () => _applyQuickPeriod('day'),
                    child: const Text('اليوم الحالي'),
                  ),
                ],
              ),
            ),
          ),
          // مؤشر يعرض الفترة الحالية المطبقة بدقة
          Padding(
            padding: const EdgeInsets.all(4.0),
            child: Text(
              'النطاق الفعلي: ${_startDate.toString().substring(0, 10)}  إلى  ${_endDate.toString().substring(0, 10)}',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Divider(),

          // عرض النتائج والتحليلات البيانية
          Expanded(
            child: BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                if (state is TransactionLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is TransactionLoaded) {
                  if (state.transactions.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا توجد قيود مالية مسجلة خلال هذه الفترة المختارة.',
                      ),
                    );
                  }

                  // تجميع المبالغ بحسب اسم التصنيف
                  Map<String, double> categorySums = {};
                  if (categoryState is CategoryLoaded) {
                    for (var tx in state.transactions) {
                      final matchedCat = categoryState.categories.firstWhere(
                        (c) => c.id == tx.categoryId,
                        orElse: () => CategoryModel(id: '', name: 'غير مصنف'),
                      );
                      categorySums[matchedCat.name] =
                          (categorySums[matchedCat.name] ?? 0.0) + tx.amount;
                    }
                  }

                  // تحويل خريطة البيانات المسجلة إلى عناصر للرسم الدائري
                  List<PieChartSectionData> chartSections = [];
                  int colorPointer = 0;
                  final List<Color> colorPalette = [
                    Colors.indigo,
                    Colors.teal,
                    Colors.amber,
                    Colors.red,
                    Colors.purple,
                    Colors.orange,
                    Colors.blue,
                  ];

                  categorySums.forEach((categoryName, totalAmount) {
                    // حماية: إذا كانت قيمة المعاملات بالسالب، نحولها للموجب للرسم البياني فقط
                    final displayAmount = totalAmount.abs();
                    if (displayAmount > 0) {
                      chartSections.add(
                        PieChartSectionData(
                          value: displayAmount,
                          title:
                              '$categoryName\n${displayAmount.toStringAsFixed(0)} ج.م',
                          color:
                              colorPalette[colorPointer % colorPalette.length],
                          radius: 65,
                          titleStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                      colorPointer++;
                    }
                  });

                  return SingleChildScrollView(
                    child: Column(
                      children: [
                        // كروت الملخص المالي للفترة المحددة
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildMetricCard(
                                'إجمالي التدفق الداخل',
                                state.totalIn,
                                Colors.green,
                              ),
                              _buildMetricCard(
                                'إجمالي التدفق الخارج',
                                state.totalOut,
                                Colors.red,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),

                        // حاوية الرسم البياني التفاعلي
                        if (chartSections.isNotEmpty)
                          SizedBox(
                            height: 200,
                            child: PieChart(
                              PieChartData(
                                sections: chartSections,
                                centerSpaceRadius: 45,
                                sectionsSpace: 2,
                              ),
                            ),
                          )
                        else
                          const SizedBox(
                            height: 100,
                            child: Center(
                              child: Text(
                                'لا توجد مصاريف أو إيرادات للرسم البياني.',
                              ),
                            ),
                          ),
                        const SizedBox(height: 24),

                        const Text(
                          'تفاصيل كشف الحساب للفترة المسحوبة',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 10),

                        // قائمة الحركات التفصيلية بالأسفل
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: state.transactions.length,
                          itemBuilder: (context, idx) {
                            final tx = state.transactions[idx];
                            return ListTile(
                              leading: Icon(
                                tx.isExpense
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                color: tx.isExpense ? Colors.red : Colors.green,
                              ),
                              title: Text(
                                tx.note != null && tx.note!.isNotEmpty
                                    ? tx.note!
                                    : 'معاملة مالية',
                                textAlign: TextAlign.right,
                              ),
                              subtitle: Text(
                                tx.dateTime.toString().substring(0, 16),
                                textAlign: TextAlign.right,
                              ),
                              trailing: Text(
                                '${tx.amount.toStringAsFixed(2)} ج.م',
                                style: TextStyle(
                                  color: tx.isExpense
                                      ? Colors.red
                                      : Colors.green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  );
                }
                return const Center(
                  child: Text('الرجاء اختيار فترة زمنية للتحليل.'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, double amount, Color themeColor) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: themeColor,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${amount.toStringAsFixed(2)} ج.م',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
