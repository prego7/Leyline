import 'package:leyline/domain/models/entities.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/persistence/base_data_service.dart';

abstract class TeamsDataService implements BaseDataService {
  List<Team> getAllTeams();

  Team? getTeam(int key);

  Future<void> saveTeam({String name, List<TeamSlot> slots});

  Future<void> updateTeam(int key, {String name, List<TeamSlot> slots});

  Future<void> deleteTeam(int key);

  List<BackupTeamModel> getDataForBackup();

  Future<void> restoreFromBackup(List<BackupTeamModel> data);
}
