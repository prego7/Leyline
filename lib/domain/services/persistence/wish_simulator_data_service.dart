import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/entities.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/persistence/base_data_service.dart';

abstract class WishSimulatorDataService implements BaseDataService {
  Future<WishSimulatorBannerPullHistory> getBannerPullHistory(BannerItemType type, {Map<int, int>? defaultXStarCount});

  Future<void> saveBannerItemPullHistory(BannerItemType bannerType, String itemKey, ItemType itemType);

  Future<void> clearBannerItemPullHistory(BannerItemType bannerType);

  Future<void> clearAllBannerItemPullHistory();

  List<WishSimulatorBannerItemPullHistory> getBannerItemsPullHistoryPerType(BannerItemType bannerType);

  Future<BackupWishSimulatorModel> getDataForBackup();

  Future<void> restoreFromBackup(BackupWishSimulatorModel data);
}
