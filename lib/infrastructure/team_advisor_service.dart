import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/genshin_service.dart';
import 'package:leyline/domain/services/team_advisor_service.dart';

/// Детерминированный движок: резонансы, реакции, покрытие ролей, оценка.
class TeamAdvisorServiceImpl implements TeamAdvisorService {
  final GenshinService _genshin;

  TeamAdvisorServiceImpl(this._genshin);

  @override
  TeamSuggestionModel suggest(List<TeamSlot> slots) {
    final filled = slots.where((s) => s.characterKey.isNotEmpty).toList();
    final elements = <ElementType>[];
    var hasDps = false;
    var hasSubDps = false;
    var hasSupport = false;
    for (final slot in filled) {
      final card = _genshin.characters.getCharacterForCard(slot.characterKey);
      elements.add(card.elementType);
      switch (card.roleType) {
        case CharacterRoleType.dps || CharacterRoleType.offFieldDps:
          hasDps = true;
        case CharacterRoleType.subDps || CharacterRoleType.offFieldDps || CharacterRoleType.burstSupport:
          hasSubDps = true;
        case CharacterRoleType.support || CharacterRoleType.burstSupport:
          hasSupport = true;
        case CharacterRoleType.na:
          break;
      }
    }

    final resonances = _computeResonances(elements);
    final reactions = _computeReactions(elements);

    var score = 40;
    score += resonances.length * 10;
    score += (reactions.length > 3 ? 3 : reactions.length) * 8;
    if (hasDps) {
      score += 10;
    }
    if (hasSubDps) {
      score += 5;
    }
    if (hasSupport) {
      score += 10;
    }
    if (filled.length >= 4) {
      score += 5;
    }
    if (filled.length < 3) {
      score -= 10;
    }
    if (score < 0) {
      score = 0;
    }
    if (score > 100) {
      score = 100;
    }

    return TeamSuggestionModel(
      score: score,
      resonances: resonances,
      reactions: reactions,
      hasDps: hasDps,
      hasSubDps: hasSubDps,
      hasSupport: hasSupport,
      characterCount: filled.length,
    );
  }

  List<ElementType> _computeResonances(List<ElementType> elements) {
    final counts = <ElementType, int>{};
    for (final e in elements) {
      counts[e] = (counts[e] ?? 0) + 1;
    }
    return [
      if ((counts[ElementType.pyro] ?? 0) >= 2) ElementType.pyro,
      if ((counts[ElementType.hydro] ?? 0) >= 2) ElementType.hydro,
      if ((counts[ElementType.electro] ?? 0) >= 2) ElementType.electro,
      if ((counts[ElementType.cryo] ?? 0) >= 2) ElementType.cryo,
      if ((counts[ElementType.dendro] ?? 0) >= 2) ElementType.dendro,
      if ((counts[ElementType.anemo] ?? 0) >= 2) ElementType.anemo,
      if ((counts[ElementType.geo] ?? 0) >= 2) ElementType.geo,
    ];
  }

  List<ElementReactionType> _computeReactions(List<ElementType> elements) {
    final present = elements.toSet();
    final reactions = <ElementReactionType>[
      if (present.contains(ElementType.pyro) && present.contains(ElementType.hydro)) ElementReactionType.vaporize,
      if (present.contains(ElementType.pyro) && present.contains(ElementType.cryo)) ElementReactionType.melt,
      if (present.contains(ElementType.pyro) && present.contains(ElementType.electro)) ElementReactionType.overloaded,
      if (present.contains(ElementType.pyro) && present.contains(ElementType.dendro)) ElementReactionType.burning,
      if (present.contains(ElementType.hydro) && present.contains(ElementType.cryo)) ElementReactionType.frozen,
      if (present.contains(ElementType.hydro) && present.contains(ElementType.electro)) ElementReactionType.electroCharged,
      if (present.contains(ElementType.hydro) && present.contains(ElementType.dendro)) ElementReactionType.bloom,
      if (present.contains(ElementType.cryo) && present.contains(ElementType.electro)) ElementReactionType.superconduct,
      if (present.contains(ElementType.dendro) && present.contains(ElementType.electro)) ElementReactionType.aggravate,
      if (present.contains(ElementType.anemo) && present.length > 1) ElementReactionType.swirl,
      if (present.contains(ElementType.geo) && present.length > 1) ElementReactionType.crystallize,
    ];
    return reactions;
  }
}
