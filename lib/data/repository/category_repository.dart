import 'package:hive_flutter/hive_flutter.dart';

import '../../core/constants/app_constants.dart';
import '../models/category_model.dart';

class CategoryRepository {
  late Box<CategoryModel> _categoryBox;
  Future<void> _ensureBoxIsOpen() async {
    if (Hive.isBoxOpen(HiveBoxes.categoryBox)) {
      _categoryBox = Hive.box<CategoryModel>(HiveBoxes.categoryBox);
    } else {
      _categoryBox = await Hive.openBox<CategoryModel>(HiveBoxes.categoryBox);
    }
  }

  Future<List<CategoryModel>> getAllCategorys() async {
    await _ensureBoxIsOpen();
    List<CategoryModel> allCategorys = _categoryBox.values.toList();
    return allCategorys;
  }

  Future<void> addOrUpdateCategory(CategoryModel cost) async {
    await _ensureBoxIsOpen();
    await _categoryBox.put(cost.id, cost);
  }

  Future<void> deleteCategory(String id) async {
    await _ensureBoxIsOpen();
    await _categoryBox.delete(id);
  }
}
