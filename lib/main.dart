import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'core/constants/app_constants.dart';
import 'data/repository/category_repository.dart';
import 'data/repository/saving_pot_repository.dart';
import 'data/repository/transaction_repository.dart';
import 'data/repository/wallet_repository.dart';
import 'hive_initializer.dart';
import 'logic/cubit/category_cubit.dart';
import 'logic/cubit/saving_pot_cubit.dart';
import 'logic/cubit/transaction_cubit.dart';
import 'logic/cubit/wallet_cubit.dart';
import 'presentation/screens/home_screen.dart';

void main() async {
  // التأكد من تهيئة حزمة فلاتر قبل تشغيل قاعدة البيانات
  WidgetsFlutterBinding.ensureInitialized();

  // تهيئة قاعدة البيانات وفتح الـ Boxes وتثبيت الـ Adapters اليدوية
  await HiveInitializer.init();

  // إنشاء كائنات الـ Repositories لمرة واحدة فقط
  final walletRepo = WalletRepository();
  final categoryRepo = CategoryRepository();
  final txRepo = TransactionRepository();
  final potRepo = SavingPotRepository();

  runApp(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider.value(value: walletRepo),
        RepositoryProvider.value(value: categoryRepo),
        RepositoryProvider.value(value: txRepo),
        RepositoryProvider.value(value: potRepo),
      ],
      child: MultiBlocProvider(
        providers: [
          // حقن الـ Cubits وبدء تحميل البيانات الافتراضية فوراً
          BlocProvider(
            create: (context) => WalletCubit(walletRepo)..loadWallets(),
          ),
          BlocProvider(
            create: (context) => CategoryCubit(categoryRepo)..loadCategories(),
          ),
          BlocProvider(
            create: (context) => TransactionCubit(txRepo, walletRepo),
          ),
          BlocProvider(
            create: (context) =>
                SavingPotCubit(potRepo, walletRepo)..loadSavingPots(),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 690), // أبعاد الشاشة القياسية للتصميم
      minTextAdapt: true,
      splitScreenMode: true,

      child: MaterialApp(
        title: 'ميزان المالي',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.indigo,
            primary: Colors.indigo,
            secondary: AppColors.emerald,
          ),
          scaffoldBackgroundColor: const Color(0xFFF8F9FA),
          cardTheme: const CardThemeData(
            elevation: 2,
            margin: EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          ),
        ),
        home: const HomeScreen(),
        // توجيه التطبيق بالكامل ليدعم اللغة العربية من اليمين إلى اليسار
        locale: const Locale('ar', 'EG'),
        supportedLocales: const [Locale('ar', 'EG')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }
}
