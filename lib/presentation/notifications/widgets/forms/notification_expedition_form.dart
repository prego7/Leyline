import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/bloc.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_circle_item.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_dropdown_type.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_note.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_switch.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_title_body.dart';
import 'package:leyline/presentation/shared/common_dropdown_button.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';
import 'package:leyline/presentation/shared/utils/enum_utils.dart';

class NotificationExpeditionForm extends StatelessWidget {
  final String title;
  final String body;
  final String note;
  final ExpeditionTimeType timeType;
  final bool showNotification;
  final bool withTimeReduction;
  final bool isInEditMode;
  final List<NotificationItemImage> images;
  final bool showOtherImages;

  const NotificationExpeditionForm({
    super.key,
    required this.title,
    required this.body,
    required this.note,
    required this.timeType,
    required this.showNotification,
    required this.withTimeReduction,
    required this.isInEditMode,
    required this.images,
    required this.showOtherImages,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        NotificationCircleItem(type: AppNotificationType.expedition, images: images, showOtherImages: showOtherImages),
        NotificationDropdownType(selectedValue: AppNotificationType.expedition, isInEditMode: isInEditMode),
        CommonDropdownButton<ExpeditionTimeType>(
          title: s.expeditionTime,
          hint: s.expeditionTime,
          withoutUnderLine: false,
          values: EnumUtils.getTranslatedAndSortedEnum(ExpeditionTimeType.values, (val, _) => s.translateExpeditionTimeType(val)),
          currentValue: timeType,
          onChanged: (v, _) => context.read<NotificationBloc>().add(NotificationEvent.expeditionTimeTypeChanged(newValue: v)),
        ),
        NotificationTitleBody(title: title, body: body),
        NotificationNote(note: note),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(s.twentyFivePercentTimeReduction),
                value: withTimeReduction,
                onChanged: (v) => context.read<NotificationBloc>().add(NotificationEvent.timeReductionChanged(withTimeReduction: v)),
                controlAffinity: ListTileControlAffinity.leading,
              ),
            ),
            Expanded(child: NotificationSwitch(showNotification: showNotification)),
          ],
        ),
      ],
    );
  }
}
