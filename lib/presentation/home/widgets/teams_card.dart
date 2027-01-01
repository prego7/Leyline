import 'package:flutter/material.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/home/widgets/card_description.dart';
import 'package:leyline/presentation/home/widgets/card_item.dart';
import 'package:leyline/presentation/shared/requires_resources_widget.dart';
import 'package:leyline/presentation/teams/teams_page.dart';

class TeamsCard extends StatelessWidget {
  final bool iconToTheLeft;

  const TeamsCard({
    super.key,
    required this.iconToTheLeft,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final s = S.of(context);
    return RequiresDownloadedResourcesWidget(
      child: CardItem(
        title: s.teams,
        iconToTheLeft: iconToTheLeft,
        onClick: _gotoTeamsPage,
        icon: Icon(Icons.groups, size: 60, color: theme.colorScheme.primary),
        children: [
          CardDescription(text: s.teamsDescription),
        ],
      ),
    );
  }

  Future<void> _gotoTeamsPage(BuildContext context) async {
    final route = MaterialPageRoute(builder: (_) => const TeamsPage());
    await Navigator.push(context, route);
    await route.completed;
  }
}
