import 'package:flutter/material.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';
import 'package:leyline/presentation/shared/item_popupmenu_filter.dart';

class SortDirectionPopupMenuFilter extends StatelessWidget {
  final SortDirectionType selectedSortDirection;
  final Function(SortDirectionType) onSelected;
  final Icon icon;
  final double? splashRadius;

  const SortDirectionPopupMenuFilter({
    super.key,
    required this.selectedSortDirection,
    required this.onSelected,
    this.icon = const Icon(Icons.sort),
    this.splashRadius,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return ItemPopupMenuFilter<SortDirectionType>(
      tooltipText: s.sortDirection,
      selectedValue: selectedSortDirection,
      values: SortDirectionType.values,
      onSelected: onSelected,
      icon: icon,
      splashRadius: splashRadius,
      itemText: (val, _) => s.translateSortDirectionType(val),
    );
  }
}
