import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/bloc.dart';
import 'package:leyline/domain/app_constants.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_circle_item.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_dropdown_type.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_note.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_switch.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_title_body.dart';
import 'package:leyline/presentation/shared/common_dropdown_button.dart';
import 'package:leyline/presentation/shared/dialogs/number_picker_dialog.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';
import 'package:leyline/presentation/shared/utils/enum_utils.dart';

const _type = AppNotificationType.realmCurrency;

class NotificationRealmCurrency extends StatelessWidget {
  final String title;
  final String body;
  final int currentRealmCurrency;
  final String note;
  final bool showNotification;
  final bool isInEditMode;
  final List<NotificationItemImage> images;
  final bool showOtherImages;
  final RealmRankType currentRankType;
  final int currentTrustRank;

  const NotificationRealmCurrency({
    super.key,
    required this.title,
    required this.body,
    required this.currentRealmCurrency,
    required this.note,
    required this.showNotification,
    required this.isInEditMode,
    required this.images,
    required this.showOtherImages,
    required this.currentRankType,
    required this.currentTrustRank,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        NotificationCircleItem(type: _type, images: images, showOtherImages: showOtherImages),
        Row(
          children: [
            Flexible(
              fit: FlexFit.tight,
              flex: 40,
              child: NotificationDropdownType(selectedValue: _type, isInEditMode: isInEditMode),
            ),
            const Spacer(flex: 10),
            Flexible(
              fit: FlexFit.tight,
              flex: 40,
              child: OutlinedButton(
                onPressed: () => _showRealmRankLevelPickerDialog(context),
                child: Text(s.currentX(currentRealmCurrency)),
              ),
            ),
          ],
        ),
        Row(
          children: [
            Expanded(
              flex: 40,
              child: CommonDropdownButton<RealmRankType>(
                title: s.realmRank,
                hint: s.realmRank,
                withoutUnderLine: false,
                currentValue: currentRankType,
                values: EnumUtils.getTranslatedAndSortedEnum(
                  RealmRankType.values,
                  (val, index) => '# ${index + 1} - ${s.translateRealRankType(val)}',
                  sort: false,
                ),
                onChanged: (v, _) => context.read<NotificationBloc>().add(NotificationEvent.realmRankTypeChanged(newValue: v)),
              ),
            ),
            const Spacer(flex: 10),
            Expanded(
              flex: 40,
              child: CommonDropdownButton<int>(
                title: s.trustRank,
                hint: s.trustRank,
                withoutUnderLine: false,
                currentValue: currentTrustRank,
                values: realmTrustRank.keys.map((level) => TranslatedEnum<int>(level, '$level')).toList(),
                onChanged: (v, _) => context.read<NotificationBloc>().add(NotificationEvent.realmTrustRankLevelChanged(newValue: v)),
              ),
            ),
          ],
        ),
        NotificationTitleBody(title: title, body: body),
        NotificationNote(note: note),
        NotificationSwitch(showNotification: showNotification),
      ],
    );
  }

  Future<void> _showRealmRankLevelPickerDialog(BuildContext context) async {
    final s = S.of(context);
    final max = getRealmMaxCurrency(currentTrustRank);
    await showDialog<int>(
      context: context,
      builder: (_) => NumberPickerDialog(
        maxItemLevel: max - 1,
        minItemLevel: 0,
        value: currentRealmCurrency,
        title: s.realmCurrency,
      ),
    ).then((newValue) {
      if (newValue == null || !context.mounted) {
        return;
      }

      context.read<NotificationBloc>().add(NotificationEvent.realmCurrencyChanged(newValue: newValue));
    });
  }
}
