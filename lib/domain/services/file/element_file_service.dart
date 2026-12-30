import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/file/base_file_service.dart';

abstract class ElementFileService extends BaseFileService {
  List<ElementCardModel> getElementDebuffs();

  List<ElementReactionCardModel> getElementReactions();

  List<ElementReactionCardModel> getElementResonances();
}
