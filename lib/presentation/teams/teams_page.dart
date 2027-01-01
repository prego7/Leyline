import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:leyline/application/teams/teams_bloc.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/genshin_service.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/injection.dart';
import 'package:leyline/presentation/shared/app_fab.dart';
import 'package:leyline/presentation/shared/mixins/app_fab_mixin.dart';
import 'package:leyline/presentation/shared/nothing_found_column.dart';
import 'package:leyline/presentation/shared/styles.dart';
import 'package:leyline/presentation/teams/team_form_page.dart';
import 'package:leyline/presentation/teams/widgets/team_card.dart';

/// Экран «Отряды»: список команд персонажей.
class TeamsPage extends StatelessWidget {
  const TeamsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<TeamsBloc>(
      create: (context) => Injection.teamsBloc..add(const TeamsEvent.load()),
      child: const _TeamsPageView(),
    );
  }
}

class _TeamsPageView extends StatefulWidget {
  const _TeamsPageView();

  @override
  State<_TeamsPageView> createState() => _TeamsPageViewState();
}

class _TeamsPageViewState extends State<_TeamsPageView> with SingleTickerProviderStateMixin, AppFabMixin {
  @override
  bool get isInitiallyVisible => true;

  @override
  bool get hideOnTop => false;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.teams)),
      floatingActionButton: AppFab(
        onPressed: _goToCreate,
        icon: const Icon(Icons.add),
        hideFabAnimController: hideFabAnimController,
        scrollController: scrollController,
        mini: false,
      ),
      body: BlocBuilder<TeamsBloc, TeamsState>(
        builder: (context, state) {
          final TeamsStateLoaded? loaded = state is TeamsStateLoaded ? state : null;
          if (loaded == null) {
            return const SizedBox.shrink();
          }
          final teams = loaded.teams;
          if (teams.isEmpty) {
            return NothingFoundColumn(msg: s.noTeams);
          }
          // Резолвим имена/иконки персонажей один раз для всех карточек.
          final genshin = getIt<GenshinService>();
          final charactersByKey = <String, CharacterCardModel>{
            for (final c in genshin.characters.getCharactersForCard()) c.key: c,
          };
          return SafeArea(
            child: GridView.builder(
              itemCount: teams.length,
              padding: Styles.edgeInsetAll5,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: TeamCard.itemWidth,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                mainAxisExtent: TeamCard.itemHeight,
              ),
              itemBuilder: (context, index) => TeamCard(team: teams[index], charactersByKey: charactersByKey),
            ),
          );
        },
      ),
    );
  }

  Future<void> _goToCreate() async {
    final route = MaterialPageRoute(builder: (_) => const TeamFormPage());
    await Navigator.push(context, route);
  }
}
