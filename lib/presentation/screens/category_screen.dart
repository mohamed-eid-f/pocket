import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pocket/data/models/category_model.dart';

import '../../logic/cubits/category_cubit.dart';
import '../widgets/add_category_bottom_sheet.dart';

class CategoryScreen extends StatelessWidget {
  const CategoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("التصنيفات")),
      body: BlocBuilder<CategoryCubit, CategoryState>(
        builder: (context, state) {
          if (state is CategorysError) {
            return Center(child: Text("حدث خطأ"));
          }
          if (state is CategorysLoading) {
            return Center(child: CircularProgressIndicator());
          }
          if (state is CategorysLoaded) {
            List<CategoryModel> categorys = state.categorys;
            return ListView.builder(
              itemCount: categorys.length,
              itemBuilder: (context, index) => ListTile(
                title: Text(categorys[index].name),
                // subtitle: Text(categorys[index].balance.toString()),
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
          builder: (_) => const AddCategoryBottomSheet(),
        ),
        child: const Icon(Icons.category),
      ),
    );
  }
}
