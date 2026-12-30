import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/file/base_file_service.dart';

abstract class GadgetFileService extends BaseFileService {
  List<GadgetFileModel> getAllGadgetsForNotifications();

  GadgetFileModel getGadget(String key);
}
