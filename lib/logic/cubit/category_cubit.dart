import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/category_model.dart';
import '../../data/repository/category_repository.dart';

// --- الحالات (States) ---
abstract class CategoryState {}

class CategoryInitial extends CategoryState {}

class CategoryLoading extends CategoryState {}

class CategoryLoaded extends CategoryState {
  final List<CategoryModel> categories;
  CategoryLoaded(this.categories);
}

class CategoryError extends CategoryState {
  final String message;
  CategoryError(this.message);
}

// --- الكيوبرت (Cubit) ---
class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRepository repository;

  CategoryCubit(this.repository) : super(CategoryInitial());

  // جلب كافة التصنيفات المخزنة في Hive
  void loadCategories() {
    emit(CategoryLoading());
    try {
      final categories = repository.getCategories();
      emit(CategoryLoaded(categories));
    } catch (e) {
      emit(CategoryError("حدث خطأ أثناء تحميل التصنيفات"));
    }
  }

  // إضافة تصنيف مالي جديد (مع تحديد هل هو للمصروفات أم الإيرادات)
  Future<void> createCategory({
    required String name,
    required String iconPath,
    required bool isExpense,
  }) async {
    try {
      final newCategory = CategoryModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        iconPath: iconPath,
        isExpense: isExpense,
      );
      await repository.addCategory(newCategory);
      loadCategories(); // تحديث الواجهة فوراً بالتصنيف الجديد
    } catch (e) {
      emit(CategoryError("فشل إنشاء التصنيف الجديد"));
    }
  }

  // حذف تصنيف مالي
  Future<void> removeCategory(String id) async {
    try {
      await repository.deleteCategory(id);
      loadCategories();
    } catch (e) {
      emit(CategoryError("فشل حذف التصنيف"));
    }
  }
}
