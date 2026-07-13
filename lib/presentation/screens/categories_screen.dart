import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/data/models/category_model.dart';
import 'package:pocket/data/repository/transaction_repository.dart';
import 'package:pocket/logic/cubit/category_cubit.dart';

class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          if (state is CategoryLoaded) {
            return ListView.builder(
              itemCount: state.categories.length,
              itemBuilder: (context, index) {
                CategoryModel c = state.categories[index];
                double costPercentage = TransactionRepository().getCostPercent(
                  categoryId: state.categories[index].id,
                );
                return ListTile(
                  title: Text(c.name),
                  isThreeLine: true,
                  subtitle: Text("${costPercentage * 100} %"),
                );
              },
            );
          } else {
            return SizedBox();
          }
        },
      ),
    );
  }
}
