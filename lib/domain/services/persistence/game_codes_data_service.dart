import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/persistence/base_data_service.dart';

abstract class GameCodesDataService implements BaseDataService {
  List<GameCodeModel> getAllGameCodes();

  Future<void> saveGameCodes(List<GameCodeModel> items);

  Future<void> markCodeAsUsed(String code, {bool wasUsed = true});

  List<BackupGameCodeModel> getDataForBackup();

  Future<void> restoreFromBackup(List<BackupGameCodeModel> data);
}
