import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/teams/teams_bloc.dart';
import 'package:leyline/domain/models/entities/teams/team.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/domain/services/genshin_service.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/injection.dart';
import 'package:leyline/presentation/shared/styles.dart';
import 'package:leyline/presentation/teams/widgets/team_advisor_dialog.dart';
import 'package:leyline/presentation/teams/widgets/team_slot_editor.dart';

const int _maxSlots = 4;

/// Конструктор отряда: название + до 4 персонажей с прокачкой.
class TeamFormPage extends StatefulWidget {
  final Team? team;

  const TeamFormPage({super.key, this.team});

  @override
  State<TeamFormPage> createState() => _TeamFormPageState();
}

class _TeamFormPageState extends State<TeamFormPage> {
  late final TextEditingController _nameController = TextEditingController(text: widget.team?.name ?? '');
  late List<TeamSlot> _slots = widget.team == null || widget.team!.slots.isEmpty
      ? [TeamSlot(index: 0, characterKey: '')]
      : [...widget.team!.slots];

  late final GenshinService _genshin = getIt<GenshinService>();

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.team == null ? s.add : s.edit),
        actions: [
          IconButton(
            tooltip: s.advisorTitle,
            icon: const Icon(Icons.lightbulb_outline),
            onPressed: () => showTeamAdvisorDialog(context, _slots),
          ),
          IconButton(
            tooltip: s.save,
            icon: const Icon(Icons.save_outlined),
            onPressed: _save,
          ),
        ],
      ),
      body: ListView(
        padding: Styles.edgeInsetAll10,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: s.teamName, border: const OutlineInputBorder()),
          ),
          const SizedBox(height: 10),
          for (final slot in _slots)
            TeamSlotEditor(
              slot: slot,
              characters: _genshin.characters.getCharactersForCard(),
              weapons: _genshin.weapons.getWeaponsForCard(),
              artifacts: _genshin.artifacts.getArtifactsForCard(),
              onRemove: _slots.length > 1 ? () => _removeSlot(slot) : () {},
            ),
          if (_slots.length < _maxSlots)
            Padding(
              padding: Styles.edgeInsetAll5,
              child: OutlinedButton.icon(
                onPressed: _addSlot,
                icon: const Icon(Icons.add),
                label: Text(s.add),
              ),
            ),
        ],
      ),
    );
  }

  void _addSlot() {
    setState(() {
      _slots = [
        ..._slots,
        TeamSlot(index: _slots.length, characterKey: ''),
      ];
    });
  }

  void _removeSlot(TeamSlot slot) {
    setState(() {
      _slots = [..._slots]..remove(slot);
    });
  }

  Future<void> _save() async {
    final s = S.of(context);
    final bloc = context.read<TeamsBloc>();
    final slots = _slots.where((el) => el.characterKey.isNotEmpty).map(_normalizeIndex).toList();
    final name = _nameController.text.trim().isEmpty ? s.teams : _nameController.text.trim();
    if (widget.team == null) {
      bloc.add(TeamsEvent.saveTeam(name: name, slots: slots));
    } else {
      bloc.add(TeamsEvent.updateTeam(key: widget.team!.key, name: name, slots: slots));
    }
    if (mounted) {
      Navigator.pop(context);
    }
  }

  TeamSlot _normalizeIndex(TeamSlot slot) {
    // Переиндексируем слоты, чтобы после удаления индексы шли по порядку.
    final idx = _slots.indexOf(slot);
    if (slot.index == idx) {
      return slot;
    }
    return TeamSlot(
      index: idx,
      characterKey: slot.characterKey,
      characterLevel: slot.characterLevel,
      constellation: slot.constellation,
      normalAttackLevel: slot.normalAttackLevel,
      elementalSkillLevel: slot.elementalSkillLevel,
      elementalBurstLevel: slot.elementalBurstLevel,
      weaponKey: slot.weaponKey,
      weaponLevel: slot.weaponLevel,
      weaponRefinement: slot.weaponRefinement,
      artifactKeys: slot.artifactKeys,
    );
  }
}
