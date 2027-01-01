import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';

/// Детерминированный советник отряда: оценивает состав по стихиям и ролям.
abstract class TeamAdvisorService {
  TeamSuggestionModel suggest(List<TeamSlot> slots);
}
