import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/services/data_service.dart';

part 'teams_bloc.freezed.dart';
part 'teams_event.dart';
part 'teams_state.dart';

class TeamsBloc extends Bloc<TeamsEvent, TeamsState> {
  final DataService _dataService;

  TeamsBloc(this._dataService) : super(const TeamsState.loading()) {
    on<TeamsEvent>((event, emit) => _mapEventToState(event, emit), transformer: sequential());
  }

  Future<void> _mapEventToState(TeamsEvent event, Emitter<TeamsState> emit) async {
    switch (event) {
      case TeamsEventLoad():
        emit(TeamsState.loaded(teams: _dataService.teams.getAllTeams()));
      case TeamsEventSaveTeam():
        await _dataService.teams.saveTeam(name: event.name, slots: event.slots);
        emit(TeamsState.loaded(teams: _dataService.teams.getAllTeams()));
      case TeamsEventUpdateTeam():
        await _dataService.teams.updateTeam(event.key, name: event.name, slots: event.slots);
        emit(TeamsState.loaded(teams: _dataService.teams.getAllTeams()));
      case TeamsEventDeleteTeam():
        await _dataService.teams.deleteTeam(event.key);
        emit(TeamsState.loaded(teams: _dataService.teams.getAllTeams()));
    }
  }
}
