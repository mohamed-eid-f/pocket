import 'package:flutter/material.dart';
import 'package:pocket/presentation/screens/available_purchases_view.dart';

import 'financial_reports_view.dart';
import 'saving_pots_view.dart';
import 'transactions_view.dart';
import 'wallets_mirror_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  // القائمة الكاملة للشاشات الأربعة لضمان عدم اختصار أي ميزة من فكرتك
  final List<Widget> _views = [
    const WalletsMirrorView(), // 1. مرآة الأرصدة اللحظية
    const TransactionsView(), // 2. تسجيل وتتبع القيود اليومية
    const SavingPotsView(), // 3. صناديق التوفير والالتزامات الدورية
    const AvailablePurchasesView(), // 3. صناديق التوفير والالتزامات الدورية
    const FinancialReportsView(), // 4. التقارير والفلترة الحرة بالتواريخ
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _views[_currentIndex]),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType
            .fixed, // لضمان ثبات وظهور الأيقونات الأربعة معاً
        selectedItemColor: Colors.indigo,
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: 'الأرصدة حية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long),
            label: 'القيود اليومية',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.savings),
            label: 'الصناديق ⏳',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.card_giftcard),
            label: 'مكتمل',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pie_chart),
            label: 'التقارير',
          ),
        ],
      ),
    );
  }
}
