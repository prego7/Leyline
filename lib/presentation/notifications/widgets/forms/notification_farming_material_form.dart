import 'package:flutter/material.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/models/models.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_circle_item.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_dropdown_type.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_note.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_switch.dart';
import 'package:leyline/presentation/notifications/widgets/forms/notification_title_body.dart';

const _type = AppNotificationType.farmingMaterials;

class NotificationFarmingMaterialForm extends StatelessWidget {
  final String title;
  final String body;
  final String? note;
  final bool showNotification;
  final bool isInEditMode;
  final List<NotificationItemImage> images;
  final bool showOtherImages;

  const NotificationFarmingMaterialForm({
    super.key,
    required this.title,
    required this.body,
    this.note,
    required this.showNotification,
    required this.isInEditMode,
    required this.images,
    required this.showOtherImages,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        NotificationCircleItem(type: _type, images: images, showOtherImages: showOtherImages),
        NotificationDropdownType(selectedValue: _type, isInEditMode: isInEditMode),
        Container(
          margin: const EdgeInsets.only(top: 15),
          child: NotificationTitleBody(title: title, body: body),
        ),
        NotificationNote(note: note),
        NotificationSwitch(showNotification: showNotification),
      ],
    );
  }
}
