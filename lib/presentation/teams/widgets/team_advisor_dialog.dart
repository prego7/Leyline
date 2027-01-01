import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/team_advisor_service.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/injection.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';

/// Показывает детерминированный анализ отряда (резонансы, реакции, роли).
Future<void> showTeamAdvisorDialog(BuildContext context, List<TeamSlot> slots) {
  final s = S.of(context);
  final suggestion = getIt<TeamAdvisorService>().suggest(slots);
  final scoreColor = switch (suggestion.score) {
    >= 80 => Colors.green,
    >= 60 => Colors.lightGreen,
    >= 40 => Colors.orange,
    _ => Colors.red,
  };
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Row(
        children: [
          const Icon(Icons.lightbulb_outline),
          const SizedBox(width: 8),
          Expanded(child: Text(s.advisorTitle)),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${suggestion.score}',
                  style: TextStyle(fontSize: 44, fontWeight: FontWeight.bold, color: scoreColor),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('/ 100', style: Theme.of(ctx).textTheme.titleMedium),
                ),
                const SizedBox(width: 12),
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(_grade(s, suggestion.score), style: Theme.of(ctx).textTheme.titleMedium),
                ),
              ],
            ),
            if (suggestion.resonances.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(s.advisorResonancesTitle, style: Theme.of(ctx).textTheme.titleSmall),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final r in suggestion.resonances)
                    Chip(label: Text('${s.translateElementType(r)} ×2')),
                ],
              ),
            ],
            if (suggestion.reactions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(s.advisorReactions, style: Theme.of(ctx).textTheme.titleSmall),
              const SizedBox(height: 4),
              Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [
                  for (final r in suggestion.reactions)
                    Chip(label: Text(s.translateElementReactionType(r))),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text(s.advisorMissing, style: Theme.of(ctx).textTheme.titleSmall),
            const SizedBox(height: 4),
            for (final missing in _missing(s, suggestion)) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_outlined, size: 16),
                  const SizedBox(width: 6),
                  Expanded(child: Text(missing)),
                ],
              ),
              const SizedBox(height: 2),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: Text(s.close),
        ),
      ],
    ),
  );
}

String _grade(S s, int score) {
  if (score >= 80) {
    return s.advisorGradeGreat;
  }
  if (score >= 60) {
    return s.advisorGradeGood;
  }
  if (score >= 40) {
    return s.advisorGradeAverage;
  }
  return s.advisorGradeWeak;
}

List<String> _missing(S s, TeamSuggestionModel suggestion) {
  final missing = <String>[];
  if (!suggestion.hasDps) {
    missing.add(s.advisorNeedDps);
  }
  if (!suggestion.hasSubDps) {
    missing.add(s.advisorNeedSubDps);
  }
  if (!suggestion.hasSupport) {
    missing.add(s.advisorNeedSupport);
  }
  if (suggestion.characterCount < 4) {
    missing.add(s.advisorNeedMoreMembers);
  }
  return missing;
}
