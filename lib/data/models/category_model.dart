import 'package:hive/hive.dart';

class CategoryModel extends HiveObject {
  final String id;
  final String name;
  final String iconPath;
  final bool isExpense;

  CategoryModel({
    required this.id,
    required this.name,
    required this.iconPath,
    required this.isExpense,
  });

  
}

class CategoryModelAdapter extends TypeAdapter<CategoryModel> {
  @override
  final int typeId = 1;

  @override
  CategoryModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return CategoryModel(
      id: fields[0] as String,
      name: fields[1] as String,
      iconPath: fields[2] as String,
      isExpense: fields[3] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, CategoryModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.iconPath)
      ..writeByte(3)
      ..write(obj.isExpense);
  }
}
