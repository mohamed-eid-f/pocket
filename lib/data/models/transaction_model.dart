import 'package:hive_flutter/hive_flutter.dart';

class TransactionModel extends HiveObject {
  final String id;
  final String accountId;
  final String note;
  final String category;
  final double amount;
  final DateTime date;

  TransactionModel({
    required this.id,
    required this.accountId,
    required this.note,
    required this.category,
    required this.amount,
    required this.date,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'],
      accountId: json['accountId'],
      note: json['note'],
      category: json['category'],
      amount: json['amount'],
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "note": note,
      "category": category,
      "accountId": accountId,
      "amount": amount,
      "date": date.toIso8601String(),
    };
  }

  TransactionModel copyWith({
    String? id,
    String? accountId,
    String? note,
    String? category,
    DateTime? date,
    double? amount,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      note: note ?? this.note,
      category: category ?? this.category,
      amount: amount ?? this.amount,
      date: date ?? this.date,
    );
  }
}

class TransactionAdapter extends TypeAdapter<TransactionModel> {
  @override
  final int typeId = 1;
  @override
  TransactionModel read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    TransactionModel transactionModel = TransactionModel(
      id: map['id'],
      accountId: map['accountId'],
      note: map['note'],
      category: map['category'],
      date: DateTime.parse(map['date']),
      amount: map['amount'],
    );

    return transactionModel;
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    Map map = {
      'id': obj.id,
      'accountId': obj.accountId,
      'note': obj.note,
      'category': obj.category,
      'date': obj.date.toIso8601String(),
      'amount': obj.amount,
    };

    writer.writeMap(map);
  }
}
