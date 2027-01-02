import 'package:flutter/material.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/shared/styles.dart';

/// Editor for a single team slot: character, progression, weapon, 5 artifacts.
/// Mutates [TeamSlot] in place (setState handled internally).
class TeamSlotEditor extends StatefulWidget {
  final TeamSlot slot;
  final List<CharacterCardModel> characters;
  final List<WeaponCardModel> weapons;
  final List<ArtifactCardModel> artifacts;
  final VoidCallback onRemove;

  const TeamSlotEditor({
    super.key,
    required this.slot,
    required this.characters,
    required this.weapons,
    required this.artifacts,
    required this.onRemove,
  });

  @override
  State<TeamSlotEditor> createState() => _TeamSlotEditorState();
}

class _TeamSlotEditorState extends State<TeamSlotEditor> {
  static final List<int> _levels = List.generate(90, (i) => i + 1);
  static final List<int> _talents = List.generate(15, (i) => i + 1);
  static final List<int> _constellations = [0, 1, 2, 3, 4, 5, 6];
  static final List<int> _refinements = [1, 2, 3, 4, 5];

  bool get _hasCharacter => widget.slot.characterKey.isNotEmpty;

  int _clamp(int value, int min, int max) => (value < min || value > max) ? min : value;

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final slot = widget.slot;
    return Card(
      margin: Styles.edgeInsetAll5,
      child: Padding(
        padding: Styles.edgeInsetAll10,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: slot.characterKey.isEmpty ? null : slot.characterKey,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: s.character, border: const OutlineInputBorder()),
                    hint: Text(s.character),
                    items: widget.characters
                        .map((c) => DropdownMenuItem<String>(value: c.key, child: Text(c.name, overflow: TextOverflow.ellipsis)))
                        .toList(),
                    onChanged: (v) => setState(() => slot.characterKey = v ?? ''),
                  ),
                ),
                IconButton(
                  tooltip: s.delete,
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
            if (_hasCharacter) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _NumericField(
                    label: s.level,
                    values: _levels,
                    value: _clamp(slot.characterLevel, 1, 90),
                    onChanged: (v) => setState(() => slot.characterLevel = v),
                  ),
                  _NumericField(
                    label: s.constellation,
                    values: _constellations,
                    value: _clamp(slot.constellation, 0, 6),
                    onChanged: (v) => setState(() => slot.constellation = v),
                  ),
                  _NumericField(
                    label: s.normalAttack,
                    values: _talents,
                    value: _clamp(slot.normalAttackLevel, 1, 15),
                    onChanged: (v) => setState(() => slot.normalAttackLevel = v),
                  ),
                  _NumericField(
                    label: s.elementalSkill,
                    values: _talents,
                    value: _clamp(slot.elementalSkillLevel, 1, 15),
                    onChanged: (v) => setState(() => slot.elementalSkillLevel = v),
                  ),
                  _NumericField(
                    label: s.elementalBurst,
                    values: _talents,
                    value: _clamp(slot.elementalBurstLevel, 1, 15),
                    onChanged: (v) => setState(() => slot.elementalBurstLevel = v),
                  ),
                ],
              ),
              const Divider(height: 16),
              DropdownButtonFormField<String>(
                value: slot.weaponKey.isEmpty ? null : slot.weaponKey,
                isExpanded: true,
                decoration: InputDecoration(labelText: s.weapon, border: const OutlineInputBorder()),
                hint: Text(s.weapon),
                items: widget.weapons
                    .map((w) => DropdownMenuItem<String>(value: w.key, child: Text(w.name, overflow: TextOverflow.ellipsis)))
                    .toList(),
                onChanged: (v) => setState(() => slot.weaponKey = v ?? ''),
              ),
              if (slot.weaponKey.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _NumericField(
                      label: s.level,
                      values: _levels,
                      value: _clamp(slot.weaponLevel, 1, 90),
                      onChanged: (v) => setState(() => slot.weaponLevel = v),
                    ),
                    _NumericField(
                      label: s.refinement,
                      values: _refinements,
                      value: _clamp(slot.weaponRefinement, 1, 5),
                      onChanged: (v) => setState(() => slot.weaponRefinement = v),
                    ),
                  ],
                ),
              ],
              const Divider(height: 16),
              Text(s.artifacts, style: Theme.of(context).textTheme.titleSmall),
              for (var i = 0; i < slot.artifactKeys.length; i++) ...[
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: slot.artifactKeys[i].isEmpty ? null : slot.artifactKeys[i],
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: '${s.artifact} ${i + 1}',
                    border: const OutlineInputBorder(),
                  ),
                  hint: Text('${s.artifact} ${i + 1}'),
                  items: widget.artifacts
                      .map((a) => DropdownMenuItem<String>(value: a.key, child: Text(a.name, overflow: TextOverflow.ellipsis)))
                      .toList(),
                  onChanged: (v) => setState(() => slot.artifactKeys[i] = v ?? ''),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _NumericField extends StatelessWidget {
  final String label;
  final List<int> values;
  final int value;
  final ValueChanged<int> onChanged;

  const _NumericField({required this.label, required this.values, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      child: DropdownButtonFormField<int>(
        value: value,
        isExpanded: true,
        decoration: InputDecoration(labelText: label, border: const OutlineInputBorder(), isDense: true),
        items: values.map((v) => DropdownMenuItem<int>(value: v, child: Text('$v'))).toList(),
        onChanged: (v) {
          if (v != null) {
            onChanged(v);
          }
        },
      ),
    );
  }
}
