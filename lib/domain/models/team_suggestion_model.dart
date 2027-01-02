import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:leyline/domain/enums/enums.dart';

part 'team_suggestion_model.freezed.dart';

/// Result of the deterministic team analysis (no LLM).
@freezed
abstract class TeamSuggestionModel with _$TeamSuggestionModel {
  const factory TeamSuggestionModel({
    /// Score from 0 to 100.
    required int score,

    /// Active elemental resonances (elements with count >= 2).
    required List<ElementType> resonances,

    /// Available elemental reactions.
    required List<ElementReactionType> reactions,

    required bool hasDps,
    required bool hasSubDps,
    required bool hasSupport,
    required int characterCount,
  }) = _TeamSuggestionModel;
}
