import 'package:hive/hive.dart';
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
    await _box.put(category.id, category);
  }

  Future<void> deleteCategory(String id) async {
    await _box.delete(id);
  }
}
