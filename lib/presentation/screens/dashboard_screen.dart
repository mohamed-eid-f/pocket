import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/data/models/account_model.dart';

import '../../logic/cubits/account_cubit.dart';
import '../widgets/add_account_bottom_sheet.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("الحسابات")),
      body: BlocBuilder<AccountCubit, AccountState>(
        builder: (context, state) {
          if (state is AccountsError) {
            return Center(child: Text("حدث خطأ"));
          }
          if (state is AccountsLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is AccountsLoaded) {
            List<AccountModel> accounts = state.accounts;
            return ListView.builder(
              itemCount: accounts.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(accounts[index].name),
                subtitle: Text(accounts[index].balance.toString()),
              ),
            );
          }
          return SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: "add_acc",
        onPressed: () => showModalBottomSheet(
          context: context,
          builder: (_) => const AddAccountBottomSheet(),
        ),
        child: const Icon(Icons.account_balance_wallet_outlined),
      ),
    );
  }
}
