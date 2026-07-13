import 'package:hive_flutter/hive_flutter.dart';
import 'package:pocket/core/constants/app_constants.dart';

import '../models/category_model.dart';

class CategoryRepository {
  final Box<CategoryModel> _box = Hive.box<CategoryModel>(
    HiveBoxes.categoryBox,
  );

  List<CategoryModel> getCategories() {
    return _box.values.toList();
  }

 
  Future<void> addCategory(CategoryModel category) async {
    List<CategoryModel> categories = _box.values.toList();
    for (int i = 0; i < categories.length; i++) {
      if (categories[i].name == category.name) {
        return;
      }
    }
    await _box.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    await _box.delete(id);
  }
}
