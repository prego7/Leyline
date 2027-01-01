import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:leyline/domain/enums/enums.dart';

part 'team_suggestion_model.freezed.dart';

/// Результат детерминированного анализа отряда (без LLM).
@freezed
abstract class TeamSuggestionModel with _$TeamSuggestionModel {
  const factory TeamSuggestionModel({
    /// Оценка от 0 до 100.
    required int score,

    /// Активные элементальные резонансы (стихии, которых >= 2).
    required List<ElementType> resonances,

    /// Доступные элементальные реакции.
    required List<ElementReactionType> reactions,

    required bool hasDps,
    required bool hasSubDps,
    required bool hasSupport,
    required int characterCount,
  }) = _TeamSuggestionModel;
}
