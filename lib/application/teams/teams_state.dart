part of 'teams_bloc.dart';

@freezed
sealed class TeamsState with _$TeamsState {
  const factory TeamsState.loading() = TeamsStateLoading;

  const factory TeamsState.loaded({@Default(<Team>[]) List<Team> teams}) = TeamsStateLoaded;
}
