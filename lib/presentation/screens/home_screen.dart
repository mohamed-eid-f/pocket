import 'package:flutter/material.dart';
import 'package:pocket/presentation/screens/available_purchases_view.dart';
import 'package:pocket/presentation/widgets/pocket_money_logo.dart';

import 'advanced_reports_view.dart';
import 'categories_screen.dart';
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
  late Widget _currentView;
  late String _currentTitle;

  // مفتاح التحكم في حالة الـ Scaffold للتحقق من فتح/إغلاق الـ Drawer
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _currentView = const TransactionsView();
    _currentTitle = 'القيود اليومية';
  }

  void _changeView(Widget view, String title) {
    setState(() {
      _currentView = view;
      _currentTitle = title;
    });
    if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
      Navigator.pop(context);
    }
  }

  // نافذة تأكيد الخروج النهائي من التطبيق
  Future<bool> _showExitConfirmationDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تنبيه الخروج 🚪', textAlign: TextAlign.right),
        content: const Text(
          'هل تريد إغلاق تطبيق Pocket Money بالكامل؟',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // لا تخرج
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true), // تأكيد الخروج
            child: const Text('خروج', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope(
        canPop: false, // تعطيل الخروج التلقائي والعشوائي تماماً
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;

          // 1. إذا كان الـ Drawer مفتوحاً، قم بإغلاقه فقط
          if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
            Navigator.pop(context);
            return;
          }

          // 2. إذا كان المستخدم في صفحة أخرى، أعده إلى صفحة القيود اليومية (الرئيسية)
          if (_currentTitle != 'القيود اليومية') {
            setState(() {
              _currentView = const TransactionsView();
              _currentTitle = 'القيود اليومية';
            });
            return;
          }

          // 3. إذا كان بالفعل في صفحة القيود وضغط رجوع، اطلب تأكيد الخروج
          final shouldPop = await _showExitConfirmationDialog();
          if (shouldPop && context.mounted) {
            // الخروج الآمن والنهائي من نظام التشغيل
            Navigator.of(context).pop();
          }
        },
        child: Scaffold(
          key: _scaffoldKey, // ربط المفتاح للتحكم بالـ Drawer
          appBar: AppBar(
            title: Text(
              _currentTitle,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            centerTitle: true,
            elevation: 1,
          ),
          body: SafeArea(child: _currentView),
          drawer: Drawer(
            child: Column(
              children: [
                UserAccountsDrawerHeader(
                  accountName: const Text(
                    'بوكيت موني | Pocket Money',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  accountEmail: const Text(
                    'نظام الإدارة المالية الشخصية اللحظية',
                  ),

                  // 🎯 التعديل هنا: استدعاء اللوجو البرمج,ي مباشرة
                  currentAccountPicture: const PocketMoneyAppLogo(size: 70),

                  decoration: BoxDecoration(color: Colors.indigo.shade700),
                ),
                Expanded(
                  child: ListView(
                    padding: EdgeInsets.zero,
                    children: [
                      _buildDrawerItem(
                        icon: Icons.receipt_long,
                        title: 'القيود اليومية (الرئيسية)',
                        onTap: () => _changeView(
                          const TransactionsView(),
                          'القيود اليومية',
                        ),
                      ),
                      _buildDrawerItem(
                        icon: Icons.account_balance_wallet,
                        title: 'الأرصدة الحية ومرآة المحافظ',
                        onTap: () => _changeView(
                          const WalletsMirrorView(),
                          'الأرصدة الحية',
                        ),
                      ),
                      _buildDrawerItem(
                        icon: Icons.savings,
                        title: 'صناديق التوفير والالتزامات',
                        onTap: () =>
                            _changeView(const SavingPotsView(), 'الصناديق ⏳'),
                      ),
                      _buildDrawerItem(
                        icon: Icons.card_giftcard,
                        title: 'المشتريات الجاهزة والمكتملة',
                        onTap: () => _changeView(
                          const AvailablePurchasesView(),
                          'المشتريات المتاحة 🛒',
                        ),
                      ),
                      _buildDrawerItem(
                        icon: Icons.pie_chart,
                        title: 'التقارير والفلترة الحرة',
                        onTap: () => _changeView(
                          const FinancialReportsView(),
                          'التقارير المالية',
                        ),
                      ),
                      _buildDrawerItem(
                        icon: Icons.analytics,
                        title: 'التقارير والتحليلات المتقدمة',
                        onTap: () => _changeView(
                          const AdvancedReportsView(),
                          'التقارير المتقدمة',
                        ),
                      ),
                      _buildDrawerItem(
                        icon: Icons.analytics,
                        title: 'التصنيفات',
                        onTap: () =>
                            _changeView(const CategoriesScreen(), 'التصنيفات'),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12.0),
                  child: Text(
                    'Pocket Money v1.0.0',
                    style: TextStyle(color: Colors.grey, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.indigo.shade600),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      onTap: onTap,
    );
  }
}
