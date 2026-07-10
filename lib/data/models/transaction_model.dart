import 'package:hive/hive.dart';

class TransactionModel extends HiveObject {
  final String id;
  final String walletId;
  final String categoryId;
  final double amount;
  final bool isExpense;
  final DateTime dateTime;
  final String? note;

  TransactionModel({
    required this.id,
    required this.walletId,
    required this.categoryId,
    required this.amount,
    required this.isExpense,
    required this.dateTime,
    this.note,
  });

  TransactionModel copyWith({
    String? id,
    String? walletId,
    String? categoryId,
    double? amount,
    bool? isExpense,
    DateTime? dateTime,
    String? note,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      walletId: walletId ?? this.walletId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      isExpense: isExpense ?? this.isExpense,
      dateTime: dateTime ?? this.dateTime,
      note: note ?? this.note,
    );
  }
}

class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 2;

  @override
  TransactionModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TransactionModel(
      id: fields[0] as String,
      walletId: fields[1] as String,
      categoryId: fields[2] as String,
      amount: fields[3] as double,
      isExpense: fields[4] as bool,
      dateTime: DateTime.fromMillisecondsSinceEpoch(fields[5] as int),
      note: fields[6] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.walletId)
      ..writeByte(2)
      ..write(obj.categoryId)
      ..writeByte(3)
      ..write(obj.amount)
      ..writeByte(4)
      ..write(obj.isExpense)
      ..writeByte(5)
      ..write(obj.dateTime.millisecondsSinceEpoch)
      ..writeByte(6)
      ..write(obj.note);
  }
}
