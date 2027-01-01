import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/teams/teams_bloc.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/shared/dialogs/confirm_dialog.dart';
import 'package:leyline/presentation/shared/styles.dart';
import 'package:leyline/presentation/teams/team_form_page.dart';

/// Карточка отряда на экране списка.
class TeamCard extends StatelessWidget {
  final Team team;
  final Map<String, CharacterCardModel> charactersByKey;

  static const double itemWidth = 280;
  static const double itemHeight = 190;

  const TeamCard({super.key, required this.team, required this.charactersByKey});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final filledSlots = team.slots.where((el) => el.characterKey.isNotEmpty).toList();
    return Padding(
      padding: Styles.edgeInsetAll5,
      child: InkWell(
        borderRadius: Styles.mainCardBorderRadius,
        onTap: () => _goToForm(context),
        child: Card(
          clipBehavior: Clip.hardEdge,
          shape: Styles.mainCardShape,
          elevation: Styles.cardTenElevation,
          child: Padding(
            padding: Styles.edgeInsetAll10,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        team.name.isEmpty ? s.teams : team.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium!.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Tooltip(
                      message: s.delete,
                      child: IconButton(
                        splashRadius: Styles.smallButtonSplashRadius,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _showDeleteDialog(context),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  children: [
                    for (final slot in filledSlots.take(4))
                      _MemberAvatar(character: charactersByKey[slot.characterKey]),
                    if (filledSlots.isEmpty)
                      Expanded(
                        child: Text(s.noTeams, style: theme.textTheme.bodyMedium),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context) {
    final s = S.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => ConfirmDialog(
        title: s.delete,
        content: '${s.delete} ${team.name}?',
        onOk: () => context.read<TeamsBloc>().add(TeamsEvent.deleteTeam(key: team.key)),
      ),
    );
  }

  Future<void> _goToForm(BuildContext context) async {
    final route = MaterialPageRoute(builder: (_) => TeamFormPage(team: team));
    await Navigator.push(context, route);
  }
}

class _MemberAvatar extends StatelessWidget {
  final CharacterCardModel? character;

  const _MemberAvatar({this.character});

  @override
  Widget build(BuildContext context) {
    final radius = Radius.circular(32);
    if (character == null) {
      return Padding(
        padding: const EdgeInsets.only(right: 6),
        child: CircleAvatar(
          radius: 22,
          backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
          child: const Icon(Icons.person_outline),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ClipOval(
        child: Image(
          width: 44,
          height: 44,
          fit: BoxFit.cover,
          image: FileImage(File(character!.iconImage)),
          errorBuilder: (context, error, stack) => CircleAvatar(
            radius: 22,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            child: const Icon(Icons.person_outline),
          ),
        ),
      ),
    );
  }
}
