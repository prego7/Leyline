import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';

/// Deterministic team advisor: scores a composition by elements and roles.
abstract class TeamAdvisorService {
  TeamSuggestionModel suggest(List<TeamSlot> slots);
}
