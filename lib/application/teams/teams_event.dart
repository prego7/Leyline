part of 'teams_bloc.dart';

@freezed
sealed class TeamsEvent with _$TeamsEvent {
  const factory TeamsEvent.load() = TeamsEventLoad;

  const factory TeamsEvent.saveTeam({required String name, required List<TeamSlot> slots}) = TeamsEventSaveTeam;

  const factory TeamsEvent.updateTeam({required int key, required String name, required List<TeamSlot> slots}) = TeamsEventUpdateTeam;

  const factory TeamsEvent.deleteTeam({required int key}) = TeamsEventDeleteTeam;
}
