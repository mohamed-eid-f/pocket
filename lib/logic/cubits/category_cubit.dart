import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/category_model.dart';
import '../../data/repository/category_repository.dart';

abstract class CategoryState {}

class CategorysInitial extends CategoryState {}

class CategorysLoading extends CategoryState {}

class CategorysLoaded extends CategoryState {
  final List<CategoryModel> categorys;
  CategorysLoaded(this.categorys);
}

class CategorysError extends CategoryState {
  final String error;
  CategorysError(this.error);
}

class CategoryCubit extends Cubit<CategoryState> {
  final CategoryRepository repository;
  CategoryCubit(this.repository) : super(CategorysInitial());

  // فتح صندوق الحسابات وجلب البيانات
  Future<void> loadCategorys() async {
    emit(CategorysLoading());
    try {
      List<CategoryModel> allCategorys = await repository.getAllCategorys();
      emit(CategorysLoaded(allCategorys));
    } catch (e) {
      emit(CategorysError("خطأ في جلب بيانات الأحداث: $e"));
    }
  }

  // إضافة حساب جديد
  Future<void> addCategory(CategoryModel category) async {
    try {
      repository.addOrUpdateCategory(category);
      loadCategorys(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(CategorysError("فشل حفظ بيانات الحساب: $e"));
    }
  }

  // تحديث حساب
  Future<void> updateCategory(CategoryModel category) async {
    try {
      repository.addOrUpdateCategory(category);
      loadCategorys(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(CategorysError("فشل تحديث بيانات الحساب: $e"));
    }
  }

  // حذف حساب
  Future<void> deleteCategory(String id) async {
    try {
      repository.deleteCategory(id);
      loadCategorys(); // إعادة تحميل القائمة لتحديث الواجهة فوراً
    } catch (e) {
      emit(CategorysError("فشل حذف بيانات الحساب: $e"));
    }
  }
}
