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

const _type = AppNotificationType.furniture;

class NotificationFurnitureForm extends StatelessWidget {
  final FurnitureCraftingTimeType timeType;
  final String title;
  final String body;
  final String note;
  final bool showNotification;
  final bool isInEditMode;
  final List<NotificationItemImage> images;
  final bool showOtherImages;

  const NotificationFurnitureForm({
    super.key,
    required this.timeType,
    required this.title,
    required this.body,
    required this.note,
    required this.showNotification,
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
        NotificationCircleItem(type: _type, images: images, showOtherImages: showOtherImages),
        NotificationDropdownType(selectedValue: _type, isInEditMode: isInEditMode),
        CommonDropdownButton<FurnitureCraftingTimeType>(
          title: s.time,
          hint: s.time,
          withoutUnderLine: false,
          currentValue: timeType,
          values: EnumUtils.getTranslatedAndSortedEnum(FurnitureCraftingTimeType.values, (val, _) => s.translateFurnitureCraftingTimeType(val)),
          onChanged: (v, _) => context.read<NotificationBloc>().add(NotificationEvent.furnitureCraftingTimeTypeChanged(newValue: v)),
        ),
        NotificationTitleBody(title: title, body: body),
        NotificationNote(note: note),
        NotificationSwitch(showNotification: showNotification),
      ],
    );
  }
}
