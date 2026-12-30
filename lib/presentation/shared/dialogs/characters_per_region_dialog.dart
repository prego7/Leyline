import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/bloc.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/injection.dart';
import 'package:leyline/presentation/shared/dialogs/dialog_list_item_row.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';
import 'package:leyline/presentation/shared/extensions/media_query_extensions.dart';
import 'package:leyline/presentation/shared/loading.dart';
import 'package:leyline/presentation/shared/nothing_found_column.dart';

class CharactersPerRegionDialog extends StatelessWidget {
  final RegionType regionType;

  const CharactersPerRegionDialog({
    super.key,
    required this.regionType,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    final mq = MediaQuery.of(context);
    return BlocProvider<CharactersPerRegionBloc>(
      create: (context) => Injection.charactersPerRegionBloc..add(CharactersPerRegionEvent.init(type: regionType)),
      child: AlertDialog(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.translateRegionType(regionType),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              s.characters,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: Text(s.ok),
          ),
        ],
        content: BlocBuilder<CharactersPerRegionBloc, CharactersPerRegionState>(
          builder: (context, state) => switch (state) {
            CharactersPerRegionStateLoading() => const Loading(useScaffold: false, mainAxisSize: MainAxisSize.min),
            final CharactersPerRegionStateLoaded state when state.items.isEmpty => const NothingFoundColumn(
              mainAxisSize: MainAxisSize.min,
            ),
            CharactersPerRegionStateLoaded() => SizedBox(
              height: mq.getHeightForDialogs(state.items.length + 1),
              width: mq.getWidthForDialogs(),
              child: ListView.builder(
                itemCount: state.items.length,
                itemBuilder: (context, index) => DialogListItemRow.fromItem(
                  itemType: ItemType.character,
                  item: state.items[index],
                ),
              ),
            ),
          },
        ),
      ),
    );
  }
}
