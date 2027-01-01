import 'package:freezed_annotation/freezed_annotation.dart';

part 'backup_team_model.freezed.dart';
part 'backup_team_model.g.dart';

@freezed
abstract class BackupTeamSlotModel with _$BackupTeamSlotModel {
  const factory BackupTeamSlotModel({
    required int index,
    required String characterKey,
    required int characterLevel,
    required int constellation,
    required int normalAttackLevel,
    required int elementalSkillLevel,
    required int elementalBurstLevel,
    required String weaponKey,
    required int weaponLevel,
    required int weaponRefinement,
    required List<String> artifactKeys,
  }) = _BackupTeamSlotModel;

  factory BackupTeamSlotModel.fromJson(Map<String, dynamic> json) => _$BackupTeamSlotModelFromJson(json);
}

@freezed
abstract class BackupTeamModel with _$BackupTeamModel {
  const factory BackupTeamModel({
    required String name,
    required List<BackupTeamSlotModel> slots,
  }) = _BackupTeamModel;

  factory BackupTeamModel.fromJson(Map<String, dynamic> json) => _$BackupTeamModelFromJson(json);
}
