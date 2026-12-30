import 'package:flutter/material.dart';
import 'package:responsive_builder/responsive_builder.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/presentation/artifacts/widgets/artifact_bottom_sheet.dart' as artifacts;
import 'package:leyline/presentation/calculator_asc_materials/widgets/add_edit_item_bottom_sheet.dart' as calc_asc_mat;
import 'package:leyline/presentation/characters/widgets/character_bottom_sheet.dart' as characters;
import 'package:leyline/presentation/materials/widgets/material_bottom_sheet.dart' as materials;
import 'package:leyline/presentation/monsters/widgets/monster_bottom_sheet.dart' as monsters;
import 'package:leyline/presentation/notifications/widgets/add_edit_notification_bottom_sheet.dart' as notifications;
import 'package:leyline/presentation/shared/bottom_sheets/custom_bottom_sheet.dart';
import 'package:leyline/presentation/shared/styles.dart';
import 'package:leyline/presentation/weapons/widgets/weapon_bottom_sheet.dart' as weapons;

class ModalBottomSheetUtils {
  static Widget getBottomSheetFromEndDrawerItemType(BuildContext context, EndDrawerItemType? type, {Map<String, dynamic>? args}) {
    switch (type) {
      case EndDrawerItemType.characters:
        return const characters.CharacterBottomSheet();
      case EndDrawerItemType.weapons:
        assert(args != null);
        return weapons.WeaponBottomSheet.getWidgetFromArgs(context, args!);
      case EndDrawerItemType.artifacts:
        return const artifacts.ArtifactBottomSheet();
      case EndDrawerItemType.materials:
        return materials.MaterialBottomSheet.route(context);
      case EndDrawerItemType.monsters:
        return monsters.MonsterBottomSheet.route(context);
      case EndDrawerItemType.calculatorAscMaterialsAdd:
      case EndDrawerItemType.calculatorAscMaterialsEdit:
        assert(args != null);
        return calc_asc_mat.AddEditItemBottomSheet.getWidgetFromArgs(context, args!);
      case EndDrawerItemType.notifications:
        assert(args != null);
        return notifications.AddEditNotificationBottomSheet.getWidgetFromArgs(context, args!);
      default:
        throw Exception('Type = $type is not mapped');
    }
  }

  static Future<void> showAppModalBottomSheet(BuildContext context, EndDrawerItemType type, {Map<String, dynamic>? args}) async {
    final size = MediaQuery.of(context).size;
    final device = getDeviceType(size);

    if (device == DeviceScreenType.mobile) {
      await showModalBottomSheet(
        context: context,
        shape: Styles.modalBottomSheetShape,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (ctx) => SafeArea(child: getBottomSheetFromEndDrawerItemType(context, type, args: args)),
      );
      return;
    }

    await showCustomModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(child: getBottomSheetFromEndDrawerItemType(context, type, args: args)),
    );
  }
}
