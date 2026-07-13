import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/category_model.dart';
import '../../logic/cubit/category_cubit.dart';
import '../../logic/cubit/transaction_cubit.dart';
import '../../logic/cubit/wallet_cubit.dart';
import 'add_transaction_screen.dart';

class TransactionsView extends StatefulWidget {
  const TransactionsView({super.key});

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  late DateTime _todayStart;
  late DateTime _todayEnd;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _todayStart = DateTime(now.year, now.month, now.day, 0, 0, 0);
    _todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    context.read<TransactionCubit>().loadTransactions(
      startDate: _todayStart,
      endDate: _todayEnd,
    );
  }

  @override
  Widget build(BuildContext context) {
    final categoryState = context.watch<CategoryCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: const Text('دفتر القيود والعمليات اليومية'),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddTransactionScreen(),
            ),
          ).then((_) {
            context.read<TransactionCubit>().loadTransactions(
              startDate: _todayStart,
              endDate: _todayEnd,
            );
          });
        },
        icon: const Icon(Icons.add_card),
        label: const Text('تسجيل قيد جديد'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          BlocBuilder<TransactionCubit, TransactionState>(
            builder: (context, state) {
              if (state is TransactionLoaded) {
                return Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Card(
                          color: Colors.green.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                const Text(
                                  'إيرادات اليوم (+)',
                                  style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${state.totalIn.toStringAsFixed(2)} ج.م',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Card(
                          color: Colors.red.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              children: [
                                const Text(
                                  'مصروفات اليوم (-)',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontSize: 12,
                                  ),
                                ),
                                Text(
                                  '${state.totalOut.toStringAsFixed(2)} ج.م',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const Divider(),
          Expanded(
            child: BlocBuilder<TransactionCubit, TransactionState>(
              builder: (context, state) {
                if (state is TransactionLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state is TransactionLoaded) {
                  if (state.transactions.isEmpty) {
                    return const Center(
                      child: Text('لا توجد عمليات مسجلة لليوم الحالي.'),
                    );
                  }
                  return ListView.builder(
                    itemCount: state.transactions.length,
                    itemBuilder: (context, index) {
                      final tx = state.transactions[index];

                      String categoryName = 'غير مصنف';
                      if (categoryState is CategoryLoaded) {
                        final matchedCat = categoryState.categories.firstWhere(
                          (c) => c.id == tx.categoryId,
                          orElse: () => CategoryModel(id: '', name: 'غير مصنف'),
                        );
                        categoryName = matchedCat.name;
                      }

                      // صياغة وعرض تاريخ ووقت الحركة بشكل واضح ومنظم أمام العين
                      final timeString =
                          "${tx.dateTime.hour.toString().padLeft(2, '0')}:${tx.dateTime.minute.toString().padLeft(2, '0')}";
                      final dateString =
                          "${tx.dateTime.year}-${tx.dateTime.month.toString().padLeft(2, '0')}-${tx.dateTime.day.toString().padLeft(2, '0')}";

                      return Card(
                        child: ListTile(
                          leading: Icon(
                            tx.isExpense
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            color: tx.isExpense ? Colors.red : Colors.green,
                          ),
                          title: Text(
                            tx.note != null && tx.note!.isNotEmpty
                                ? tx.note!
                                : categoryName,
                            textAlign: TextAlign.right,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'التصنيف: $categoryName',
                                textAlign: TextAlign.right,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$dateString | $timeString 📅',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade600,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ],
                          ),
                          // إدراج قائمة الخيارات الثلاث نقاط العمودية
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${tx.amount.toStringAsFixed(2)} ج.م',
                                style: TextStyle(
                                  color: tx.isExpense
                                      ? Colors.red.shade700
                                      : Colors.green.shade700,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: const Icon(Icons.more_vert),
                                onSelected: (action) async {
                                  if (action == 'edit') {
                                    // الانتقال لواجهة الإدخال في وضع التعديل وتمرير معامل القيد الحالي
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            AddTransactionScreen(
                                              existingTransaction: tx,
                                            ),
                                      ),
                                    ).then((_) {
                                      context
                                          .read<TransactionCubit>()
                                          .loadTransactions(
                                            startDate: _todayStart,
                                            endDate: _todayEnd,
                                          );
                                      context.read<WalletCubit>().loadWallets();
                                    });
                                  } else if (action == 'delete') {
                                    await context
                                        .read<TransactionCubit>()
                                        .removeTransaction(
                                          tx.id,
                                          refreshStart: _todayStart,
                                          refreshEnd: _todayEnd,
                                        );
                                    if (context.mounted) {
                                      context.read<WalletCubit>().loadWallets();
                                    }
                                  }
                                },
                                itemBuilder: (BuildContext context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text('تعديل الحركة المالية'),
                                        SizedBox(width: 8),
                                        Icon(Icons.edit, color: Colors.blue),
                                      ],
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        Text(
                                          'حذف وإرجاع للمحفظة',
                                          style: TextStyle(color: Colors.red),
                                        ),
                                        SizedBox(width: 8),
                                        Icon(
                                          Icons.delete_forever,
                                          color: Colors.red,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
                return const Center(child: Text('جاري تهيئة دفتر الحسابات...'));
              },
            ),
          ),
        ],
      ),
    );
  }
}
