import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:pocket/core/constants/app_constants.dart';
import 'package:pocket/data/models/account_model.dart';
import 'package:pocket/data/models/transaction_model.dart';
import 'package:pocket/presentation/screens/home_navigation_screen.dart';

import 'data/models/category_model.dart';
import 'data/repository/account_repository.dart';
import 'data/repository/category_repository.dart';
import 'data/repository/transaction_repository.dart';
import 'logic/cubits/account_cubit.dart';
import 'logic/cubits/category_cubit.dart';
import 'logic/cubits/transaction_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();

  Hive.registerAdapter(AccountAdapter()); // typeId : 0
  Hive.registerAdapter(TransactionAdapter()); // typeId : 1
  // Hive.registerAdapter(SavingsGoalAdapter()); // typeId : 2
  Hive.registerAdapter(CategoryAdapter()); // typeId : 3

  await Hive.openBox<AccountModel>(HiveBoxes.accountBox);
  await Hive.openBox<TransactionModel>(HiveBoxes.transactionBox);
  // await Hive.openBox<SavingsGoalModel>(HiveBoxes.savingBox);
  await Hive.openBox<CategoryModel>(HiveBoxes.categoryBox);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AccountCubit>(
          create: (context) =>
              AccountCubit(AccountRepository())..loadAccounts(),
        ),
        BlocProvider<TransactionCubit>(
          create: (context) =>
              TransactionCubit(TransactionRepository())..loadTransactions(),
        ),
        BlocProvider<CategoryCubit>(
          create: (context) =>
              CategoryCubit(CategoryRepository())..loadCategorys(),
        ),
      ],

      child: ScreenUtilInit(
        designSize: const Size(360, 690),
        minTextAdapt: true,
        splitScreenMode: true,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          localizationsDelegates: const [
            GlobalCupertinoLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale("ar", "EG"), // OR Locale('ar', 'AE') OR Other RTL locales
          ],
          locale: const Locale("ar", "EG"),

          title: 'Pocket',
          theme: ThemeData(
            colorScheme: .fromSeed(seedColor: Colors.deepPurple),
          ),
          home: const HomeNavigationScreen(),
        ),
      ),
    );
  }
}
