import 'package:hive/hive.dart';
import 'package:pocket/core/constants/app_constants.dart';

import '../models/saving_pot_model.dart';

class SavingPotRepository {
  final Box<SavingPotModel> _box = Hive.box<SavingPotModel>(HiveBoxes.savingBox);

  List<SavingPotModel> getSavingPots() {
    return _box.values.toList();
  }

  Future<void> addSavingPot(SavingPotModel pot) async {
    await _box.put(pot.id, pot);
  }

  Future<void> updateSavingPot(SavingPotModel pot) async {
    await pot.save();
  }

  Future<void> deleteSavingPot(String id) async {
    await _box.delete(id);
  }
}
