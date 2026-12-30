import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/file/base_file_service.dart';
import 'package:leyline/domain/services/file/file_infrastructure.dart';

abstract class WeaponFileService extends BaseFileService {
  MaterialFileService get materials;

  List<WeaponCardModel> getWeaponsForCard();

  WeaponCardModel getWeaponForCard(String key);

  WeaponFileModel getWeapon(String key);

  List<String> getUpcomingWeaponsKeys();

  List<ItemCommonWithName> getWeaponForItemsUsingMaterial(String key);

  List<TodayWeaponAscensionMaterialModel> getWeaponAscensionMaterials(int day);

  int countByStatType(StatType statType);

  List<ItemCommonWithName> getItemCommonWithNameByRarity(int rarity);

  List<ItemCommonWithName> getItemCommonWithNameByStatType(StatType statType);

  List<ItemCommonWithName> getItemCommonWithName();
}
