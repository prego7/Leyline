import 'package:leyline/domain/models/models.dart';

abstract class GameCodeService {
  Future<List<GameCodeModel>> getAllGameCodes();
}
