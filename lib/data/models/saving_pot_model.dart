import 'package:hive/hive.dart';

class SavingPotModel extends HiveObject {
  final String id;
  final String name;
  final double targetAmount;
  double currentAmount;
  String sourceWalletId;
  DateTime startDate;
  DateTime endDate;
  bool isPeriodic;
  bool isCompleted;

  SavingPotModel({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.currentAmount,
    required this.sourceWalletId,
    required this.startDate,
    required this.endDate,
    required this.isPeriodic,
    this.isCompleted = false,
  });

  SavingPotModel copyWith({
    String? id,
    String? name,
    double? targetAmount,
    double? currentAmount,
    String? sourceWalletId,
    bool? isPeriodic,
    bool? isCompleted,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    return SavingPotModel(
      id: id ?? this.id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      currentAmount: currentAmount ?? this.currentAmount,
      sourceWalletId: sourceWalletId ?? this.sourceWalletId,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      isPeriodic: isPeriodic ?? this.isPeriodic,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class SavingPotModelAdapter extends TypeAdapter<SavingPotModel> {
  @override
  final int typeId = 3;

  @override
  SavingPotModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SavingPotModel(
      id: fields[0] as String,
      name: fields[1] as String,
      targetAmount: fields[2] as double,
      currentAmount: fields[3] as double,
      sourceWalletId: fields[4] as String,
      startDate: DateTime.fromMillisecondsSinceEpoch(fields[5] as int),
      endDate: DateTime.fromMillisecondsSinceEpoch(fields[6] as int),
      isPeriodic: fields[7] as bool,
      isCompleted: fields[8] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, SavingPotModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.targetAmount)
      ..writeByte(3)
      ..write(obj.currentAmount)
      ..writeByte(4)
      ..write(obj.sourceWalletId)
      ..writeByte(5)
      ..write(obj.startDate.millisecondsSinceEpoch)
      ..writeByte(6)
      ..write(obj.endDate.millisecondsSinceEpoch)
      ..writeByte(7)
      ..write(obj.isPeriodic)
      ..writeByte(8)
      ..write(obj.isCompleted);
  }
}
