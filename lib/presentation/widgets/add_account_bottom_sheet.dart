// lib/presentation/widgets/add_account_bottom_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/core/constants/app_constants.dart';

import '../../data/models/account_model.dart';
import '../../logic/cubits/account_cubit.dart';

class AddAccountBottomSheet extends StatefulWidget {
  const AddAccountBottomSheet({super.key});

  @override
  State<AddAccountBottomSheet> createState() => _AddAccountBottomSheetState();
}

class _AddAccountBottomSheetState extends State<AddAccountBottomSheet> {
  final _nameController = TextEditingController();
  final _balanceController = TextEditingController();
  final _priorityController = TextEditingController();

  void _saveAccount() async {
    final name = _nameController.text.trim();
    final balance = double.tryParse(_balanceController.text) ?? 0.0;
    final priority = int.tryParse(_priorityController.text) ?? 100;

    if (name.isNotEmpty) {
      context.read<AccountCubit>().addAccount(
        AccountModel(
          id: createId(),
          name: name,
          balance: balance,
          priority: priority,
        ),
      );
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        left: 16,
        right: 16,
        top: 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'إضافة وعاء مالي جديد 💰',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'اسم الحساب (مثال: بنك مصر)',
              ),
            ),
            TextField(
              controller: _balanceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'الرصيد الفعلي الحالي',
              ),
            ),
            TextField(
              controller: _priorityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'أولوية الخصم التتابعي (1، 2، 3...)',
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saveAccount,
              child: const Text('حفظ الوعاء المالي'),
            ),
          ],
        ),
      ),
    );
  }
}
