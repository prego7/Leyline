import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/models.dart';

abstract class BackupRestoreService {
  Future<BackupOperationResultModel> createBackup(List<AppBackupDataType> dataTypes);

  /// Exports data as human-readable JSON (for transfer between instances).
  Future<String> exportToJson(List<AppBackupDataType> dataTypes);

  /// Imports data from JSON (version validation + restore).
  Future<bool> importJson(String jsonString, List<AppBackupDataType> dataTypes);

  Future<List<BackupFileItemModel>> readBackups();

  Future<BackupModel?> readBackup(String filePath);

  bool canBackupBeRestored(String bkAppVersion);

  Future<bool> restoreBackup(BackupModel bk, List<AppBackupDataType> dataTypes);

  Future<bool> deleteBackup(String filePath);

  Future<bool> copyImportedFile(String filePath);
}
