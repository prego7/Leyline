import 'package:hive_ce/hive.dart';
import 'package:leyline/domain/models/entities/base_entity.dart';

part 'team.g.dart';

/// A team slot: a character plus their progression (weapon/artifacts/levels).
/// Nested object (stored inside [Team]).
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

  /// Weapon key (empty string = none).
  @HiveField(7)
  String weaponKey;

  /// Weapon level (0 = 1/20).
  @HiveField(8)
  int weaponLevel;

  /// Weapon refinement (0..5).
  @HiveField(9)
  int weaponRefinement;

  /// Artifact keys (5; empty string = empty slot).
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

/// A team: a name plus up to 4 character slots with progression.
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
