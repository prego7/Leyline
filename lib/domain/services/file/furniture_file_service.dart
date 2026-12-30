import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/file/base_file_service.dart';

abstract class FurnitureFileService extends BaseFileService {
  FurnitureFileModel getDefaultFurnitureForNotifications();

  FurnitureFileModel getFurniture(String key);
}
