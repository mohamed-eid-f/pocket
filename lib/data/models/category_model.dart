import 'package:hive_flutter/hive_flutter.dart';

class CategoryModel extends HiveObject {
  final String id;
  final String name;

  CategoryModel({required this.id, required this.name});

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(id: json['id'], name: json['name']);
  }

  Map<String, dynamic> toJson() {
    return {"id": id, "name": name};
  }

  CategoryModel copyWith({String? id, String? name}) {
    return CategoryModel(id: id ?? this.id, name: name ?? this.name);
  }
}

class CategoryAdapter extends TypeAdapter<CategoryModel> {
  @override
  final int typeId = 3;
  @override
  CategoryModel read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    CategoryModel categoryModel = CategoryModel(
      id: map['id'],
      name: map['name'],
    );

    return categoryModel;
  }

  @override
  void write(BinaryWriter writer, CategoryModel obj) {
    Map map = {'id': obj.id, 'name': obj.name};

    writer.writeMap(map);
  }
}
