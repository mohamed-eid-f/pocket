import 'package:hive_flutter/hive_flutter.dart';

class AccountModel extends HiveObject {
  final String id;
  final String name;
  final double balance;
  final int priority;

  AccountModel({
    required this.id,
    required this.name,
    required this.balance,
    required this.priority,
  });

  factory AccountModel.fromJson(Map<String, dynamic> json) {
    return AccountModel(
      id: json['id'],
      name: json['name'],
      balance: json['balance'],
      priority: json['priority'],
    );
  }

  Map<String, dynamic> toJson() {
    return {"id": id, "name": name, "balance": balance, "priority": priority};
  }

  AccountModel copyWith({
    String? id,
    String? name,
    int? priority,
    double? balance,
  }) {
    return AccountModel(
      id: id ?? this.id,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      priority: priority ?? this.priority,
    );
  }
}

class AccountAdapter extends TypeAdapter<AccountModel> {
  @override
  final int typeId = 0;
  @override
  AccountModel read(BinaryReader reader) {
    final map = Map<String, dynamic>.from(reader.readMap());
    AccountModel accountModel = AccountModel(
      id: map['id'],
      name: map['name'],
      priority: map['priority'],
      balance: map['balance'],
    );

    return accountModel;
  }

  @override
  void write(BinaryWriter writer, AccountModel obj) {
    Map map = {
      'id': obj.id,
      'name': obj.name,
      'priority': obj.priority,
      'balance': obj.balance,
    };

    writer.writeMap(map);
  }
}
