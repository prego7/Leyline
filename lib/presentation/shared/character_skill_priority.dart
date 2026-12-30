import 'package:flutter/material.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';
import 'package:leyline/presentation/shared/item_priority.dart';
import 'package:leyline/presentation/shared/styles.dart';

class CharacterSkillPriority extends StatelessWidget {
  final List<CharacterSkillType> skillPriorities;
  final Color color;
  final EdgeInsetsGeometry margin;
  final double fontSize;

  const CharacterSkillPriority({
    super.key,
    required this.skillPriorities,
    required this.color,
    this.margin = Styles.edgeInsetHorizontal5,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ItemPriority<CharacterSkillType>(
      title: s.talentsAscension,
      items: skillPriorities,
      color: color,
      textResolver: (e) => s.translateCharacterSkillType(e),
      margin: margin,
      fontSize: fontSize,
    );
  }
}
