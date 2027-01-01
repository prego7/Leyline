import 'package:hive_ce/hive.dart';
import 'package:leyline/domain/models/entities/base_entity.dart';

part 'team.g.dart';

/// Слот отряда: персонаж + его прогрессия (оружие/артефакты/уровни).
/// Вложенный объект (хранится внутри [Team]).
@HiveType(typeId: 26)
class TeamSlot extends HiveObject {
  @HiveField(0)
  final int index;

  @HiveField(1)
  String characterKey;

  @HiveField(2)
  int characterLevel;

  @HiveField(3)
  int constellation;

  @HiveField(4)
  int normalAttackLevel;

  @HiveField(5)
  int elementalSkillLevel;

  @HiveField(6)
  int elementalBurstLevel;

  /// ключ оружия (пустая строка = нет)
  @HiveField(7)
  String weaponKey;

  /// уровень оружия (0 = 1/20)
  @HiveField(8)
  int weaponLevel;

  /// refinement оружия (0..5)
  @HiveField(9)
  int weaponRefinement;

  /// keys артефактов (5, пустая строка = слот пустой)
  @HiveField(10)
  List<String> artifactKeys;

  TeamSlot({
    required this.index,
    required this.characterKey,
    this.characterLevel = 1,
    this.constellation = 0,
    this.normalAttackLevel = 1,
    this.elementalSkillLevel = 1,
    this.elementalBurstLevel = 1,
    this.weaponKey = '',
    this.weaponLevel = 0,
    this.weaponRefinement = 0,
    this.artifactKeys = const ['', '', '', '', ''],
  });
}

/// Отряд: название + до 4 слотов персонажей с прогрессией.
@HiveType(typeId: 27)
class Team extends BaseEntity {
  @HiveField(0)
  int key;

  @HiveField(1)
  String name;

  @HiveField(2)
  List<TeamSlot> slots;

  @HiveField(3)
  DateTime createdAt;

  Team({
    required this.key,
    required this.name,
    required this.slots,
    required this.createdAt,
  });
}
