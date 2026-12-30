import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/bloc.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/injection.dart';
import 'package:leyline/presentation/elements/widgets/sliver_element_debuffs.dart';
import 'package:leyline/presentation/elements/widgets/sliver_element_reactions.dart';
import 'package:leyline/presentation/elements/widgets/sliver_element_resonances.dart';
import 'package:leyline/presentation/shared/loading.dart';

class ElementsPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.elements)),
      body: SafeArea(
        child: BlocProvider<ElementsBloc>(
          create: (ctx) => Injection.elementsBloc..add(const ElementsEvent.init()),
          child: BlocBuilder<ElementsBloc, ElementsState>(
            builder: (context, state) => switch (state) {
              ElementsStateLoading() => const Loading(useScaffold: false),
              ElementsStateLoaded() => CustomScrollView(
                slivers: [
                  SliverElementDebuffs(debuffs: state.debuffs),
                  SliverElementReactions(reactions: state.reactions),
                  SliverElementResonances(resonances: state.resonances),
                ],
              ),
            },
          ),
        ),
      ),
    );
  }
}
