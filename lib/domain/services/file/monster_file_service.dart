import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/file/base_file_service.dart';

abstract class MonsterFileService extends BaseFileService {
  MonsterFileModel getMonster(String key);

  List<MonsterCardModel> getAllMonstersForCard();

  MonsterCardModel getMonsterForCard(String key);

  List<MonsterFileModel> getMonsters(MonsterType type);

  List<ItemCommonWithName> getRelatedMonsterToMaterialForItems(String key);

  List<ItemCommonWithName> getRelatedMonsterToArtifactForItems(String key);
}
