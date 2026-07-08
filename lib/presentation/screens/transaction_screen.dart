import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pocket/core/constants/app_constants.dart';
import 'package:pocket/data/models/transaction_model.dart';
import 'package:pocket/logic/cubits/account_cubit.dart';
import 'package:pocket/logic/cubits/transaction_cubit.dart';
import 'package:pocket/presentation/widgets/custom_button.dart';
import 'package:pocket/presentation/widgets/custom_text_form_field.dart';

import '../../core/extensions.dart';
import '../../data/models/account_model.dart';
import '../../data/models/category_model.dart';
import '../../logic/cubits/category_cubit.dart';

class TransactionScreen extends StatefulWidget {
  const TransactionScreen({super.key});

  @override
  State<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends State<TransactionScreen> {
  bool _isIncome = false;
  AccountModel? selectedAccount;
  CategoryModel? selectedCategory;
  DateTime? date;
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  // late List<AccountModel> accounts;
  // late List<CategoryModel> categories;
  @override
  void initState() {
    super.initState();
    // accounts = Hive.box<AccountModel>(HiveBoxes.accountBox).values.toList();
    // categories = Hive.box<CategoryModel>(HiveBoxes.categoryBox).values.toList();
    // accounts = [];
    // _amountController.text = "0.00";
    // if (accounts.isNotEmpty) {
    //   selectedAccount = accounts[0];
    // }
    // if (categories.isNotEmpty) {
    //   selectedCategory = categories[0];
    // }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Future.delayed(Duration(seconds: 2)).then((value) {
    //   showSnackbar(context, accounts.length.toString(), Colors.blue);
    // });
    return Scaffold(
      backgroundColor: _isIncome ? Colors.green.shade50 : Colors.red.shade50,
      appBar: AppBar(
        title: Text("تسجيل معاملات"),
        backgroundColor: _isIncome ? Colors.green : Colors.red,
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          // controller: ,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _isIncome ? "تسجيل إيداع" : "تسجيل مصروف",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              SwitchListTile(
                value: _isIncome,
                title: Text(_isIncome ? "دخول أموال" : "خروج أموال"),
                onChanged: (val) => setState(() {
                  _isIncome = val;
                }),
                activeThumbColor: Colors.green,
                inactiveThumbColor: Colors.red,
              ),

              // choice chip
              BlocBuilder<AccountCubit, AccountState>(
                builder: (context, state) {
                  if (state is AccountsLoaded && state.accounts.isNotEmpty) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal, // التمرير أفقي
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        // تحويل الـ List إلى ويدجتس
                        children: state.accounts.map((AccountModel account) {
                          // التحقق هل هذا العنصر هو المحدد حالياً؟
                          final isSelected = selectedAccount == account;

                          return Padding(
                            padding: const EdgeInsets.only(
                              left: 8.0,
                            ), // مسافة بين الـ Chips
                            child: ChoiceChip(
                              label: Text(account.name),
                              selected: isSelected,
                              selectedColor: _isIncome
                                  ? Colors.green
                                  : Colors.red,
                              backgroundColor:
                                  Colors.grey[200], // لون الـ Chip الافتراضي
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              onSelected: (bool selected) {
                                if (selected) {
                                  setState(() {
                                    // تسجل الاختيار الجديد في المتغير وتحديث الواجهة
                                    selectedAccount = account;
                                  });

                                  // طباعة المتغير للتأكد من حفظه
                                  colorPrint(
                                    "green",
                                    'تم تسجيل الاختيار: ${selectedAccount!.name}',
                                  );
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }
                  return Center(
                    child: Text("أضف محفظة مالية قبل تسجيل مصروفات أو إيرادات"),
                  );
                },
              ),
              CustomTextFormField(
                title: "المبلغ",
                controller: _amountController,
                keyboard: "number",
              ),

              // select date
              InkWell(
                onTap: () async {
                  final DateTime? pickedDate = await showDatePicker(
                    context: context,
                    initialDate: date ?? DateTime.now(),
                    firstDate: DateTime(2025),
                    lastDate: DateTime(2050),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: AppColors.gold,
                            onPrimary: Colors.black,
                            surface: Colors.white,
                            onSurface: Colors.black87,
                          ),
                          dialogTheme: const DialogThemeData(
                            backgroundColor: Colors.white,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedDate == null) return;

                  if (!context.mounted) return;
                  final TimeOfDay? pickedTime = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(date ?? DateTime.now()),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.light(
                            primary: AppColors.gold,
                            onPrimary: Colors.black,
                            surface: Colors.white,
                            onSurface: Colors.black87,
                          ),
                          dialogTheme: const DialogThemeData(
                            backgroundColor: Colors.white,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedTime == null) return;

                  final DateTime fullDateTime = pickedDate.copyWith(
                    hour: pickedTime.hour,
                    minute: pickedTime.minute,
                  );

                  setState(() {
                    date = fullDateTime;
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 14.h,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_month,
                        color: AppColors.gold,
                        size: 20.r,
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          date == null
                              ? "تاريخ ووقت الحركة: تلقائياً الآن"
                              : date!.formatDate(
                                  "EEEE   dd-MM-yyyy   hh:mm a",
                                  locale: "ar",
                                ),
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 13
                                .sp, // تحسين الحجم ليتناسب مع العرض المتاح للـ Row
                            fontFamily: 'Cairo',
                          ),
                          textAlign: TextAlign.right,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 12.h),

              // choice chip,
              BlocBuilder<CategoryCubit, CategoryState>(
                builder: (context, state) {
                  if (state is CategorysLoaded && state.categorys.isNotEmpty) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Row(
                        // تحويل الـ List إلى ويدجتس
                        children: state.categorys.map((CategoryModel category) {
                          // التحقق هل هذا العنصر هو المحدد حالياً؟
                          final isSelected = selectedCategory == category;

                          return Padding(
                            padding: const EdgeInsets.only(
                              left: 8.0,
                            ), // مسافة بين الـ Chips
                            child: ChoiceChip(
                              label: Text(category.name),
                              selected: isSelected,
                              selectedColor: _isIncome
                                  ? Colors.green
                                  : Colors.red,
                              backgroundColor:
                                  Colors.grey[200], // لون الـ Chip الافتراضي
                              labelStyle: TextStyle(
                                color: isSelected ? Colors.white : Colors.black,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                              ),
                              onSelected: (bool selected) {
                                if (selected) {
                                  setState(() {
                                    // تسجل الاختيار الجديد في المتغير وتحديث الواجهة
                                    selectedCategory = category;
                                  });

                                  // طباعة المتغير للتأكد من حفظه
                                  colorPrint(
                                    "green",
                                    'تم تسجيل الاختيار: ${selectedCategory!.name}',
                                  );
                                }
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }
                  return Center(
                    child: Text("أضف تصنيفات قبل تسجيل مصروفات أو إيرادات"),
                  );
                },
              ),

              CustomTextFormField(
                title: "البيــــــــان",
                controller: _descriptionController,
              ),
              CustomButton(
                title: "حفظ",
                primaryColor: _isIncome ? Colors.green : Colors.red,
                fill: true,
                onPressed: () {
                  String? snackbarMsg;
                  if (selectedAccount == null) {
                    snackbarMsg = "يجب اختيار محفظة مالية أولا";
                  } else if (selectedCategory == null) {
                    snackbarMsg = "يجب اختيار تصنيف أولا";
                  } else if (_amountController.text.isEmpty) {
                    snackbarMsg = "يجب إدخال المبلغ أولا";
                  } else if (_descriptionController.text.isEmpty) {
                    snackbarMsg = "يجب إدخال البيان أولا";
                  }
                  if (snackbarMsg != null) {
                    showSnackbar(context, snackbarMsg, Colors.red);
                    return;
                  }
                  TransactionModel transactionModel = TransactionModel(
                    id: createId(),
                    accountId: selectedAccount!.id,
                    note: _descriptionController.text,
                    category: selectedCategory!.name,
                    amount: double.parse(_amountController.text),
                    date: date!,
                  );
                  context.read<TransactionCubit>().addTransaction(
                    transactionModel,
                  );
                },
              ),

              CustomButton(
                title: "المعاملات السابقة",
                primaryColor: _isIncome ? Colors.green : Colors.red,
                fill: false,
                onPressed: () {},
              ),
              // DropdownButtonFormField<String>(items: , onChanged: onChanged)
            ],
          ),
        ),
      ),
    );
  }
}
