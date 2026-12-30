import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/persistence/base_data_service.dart';

abstract class TierListDataService implements BaseDataService {
  List<TierListRowModel> getTierList();

  Future<void> saveTierList(List<TierListRowModel> tierList);

  Future<void> deleteTierList();

  List<BackupTierListModel> getDataForBackup();

  Future<void> restoreFromBackup(List<BackupTierListModel> data);
}
