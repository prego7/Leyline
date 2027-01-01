import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:leyline/domain/models/entities.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/persistence/teams_data_service.dart';

class TeamsDataServiceImpl implements TeamsDataService {
  late Box<Team> _teamsBox;

  @override
  Future<void> init() async {
    _teamsBox = await Hive.openBox<Team>('teams');
  }

  @override
  Future<void> deleteThemAll() async {
    await _teamsBox.clear();
  }

  @override
  List<Team> getAllTeams() => _teamsBox.values.toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));

  @override
  Team? getTeam(int key) => _teamsBox.get(key);

  @override
  Future<void> saveTeam({String name = '', List<TeamSlot> slots = const []}) async {
    await _teamsBox.add(
      Team(key: DateTime.now().millisecondsSinceEpoch, name: name, slots: slots, createdAt: DateTime.now()),
    );
  }

  @override
  Future<void> updateTeam(int key, {String name = '', List<TeamSlot> slots = const []}) async {
    final team = _teamsBox.get(key);
    if (team == null) {
      return;
    }
    team.name = name;
    team.slots = slots;
    await team.save();
  }

  @override
  Future<void> deleteTeam(int key) => _teamsBox.delete(key);

  @override
  List<BackupTeamModel> getDataForBackup() {
    return _teamsBox.values
        .map(
          (t) => BackupTeamModel(
            name: t.name,
            slots: t.slots
                .map(
                  (s) => BackupTeamSlotModel(
                    index: s.index,
                    characterKey: s.characterKey,
                    characterLevel: s.characterLevel,
                    constellation: s.constellation,
                    normalAttackLevel: s.normalAttackLevel,
                    elementalSkillLevel: s.elementalSkillLevel,
                    elementalBurstLevel: s.elementalBurstLevel,
                    weaponKey: s.weaponKey,
                    weaponLevel: s.weaponLevel,
                    weaponRefinement: s.weaponRefinement,
                    artifactKeys: s.artifactKeys,
                  ),
                )
                .toList(),
          ),
        )
        .toList();
  }

  @override
  Future<void> restoreFromBackup(List<BackupTeamModel> data) async {
    await deleteThemAll();
    for (final team in data) {
      await saveTeam(
        name: team.name,
        slots: team.slots
            .map(
              (s) => TeamSlot(
                index: s.index,
                characterKey: s.characterKey,
                characterLevel: s.characterLevel,
                constellation: s.constellation,
                normalAttackLevel: s.normalAttackLevel,
                elementalSkillLevel: s.elementalSkillLevel,
                elementalBurstLevel: s.elementalBurstLevel,
                weaponKey: s.weaponKey,
                weaponLevel: s.weaponLevel,
                weaponRefinement: s.weaponRefinement,
                artifactKeys: s.artifactKeys,
              ),
            )
            .toList(),
      );
    }
  }
}
