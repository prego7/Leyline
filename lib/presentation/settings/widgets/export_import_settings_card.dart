import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/services/backup_restore_service.dart';
import 'package:leyline/injection.dart';
import 'package:leyline/presentation/settings/widgets/settings_card.dart';
import 'package:leyline/presentation/shared/dialogs/confirm_dialog.dart';
import 'package:leyline/presentation/shared/utils/toast_utils.dart';

/// Экспорт/импорт настроек и данных (JSON).
/// Перенос между инстансами приложения: «настройки» и «данные» — отдельно
/// или вместе. Временные подписи на русском (локализация — позже).
class ExportImportSettingsCard extends StatelessWidget {
  static const List<AppBackupDataType> _allDataTypes = [
    AppBackupDataType.inventory,
    AppBackupDataType.calculatorAscMaterials,
    AppBackupDataType.tierList,
    AppBackupDataType.customBuilds,
    AppBackupDataType.gameCodes,
    AppBackupDataType.notifications,
    AppBackupDataType.wishSimulator,
  ];

  const ExportImportSettingsCard({super.key});

  Future<void> _export(BuildContext context, {required bool withSettings, required bool withData}) async {
    final toast = ToastUtils.of(context);
    final dataTypes = <AppBackupDataType>[
      if (withSettings) AppBackupDataType.settings,
      if (withData) ..._allDataTypes,
    ];
    try {
      final json = await getIt<BackupRestoreService>().exportToJson(dataTypes);
      final path = await FilePicker.platform.saveFile(
        dialogTitle: 'Экспорт «Leyline»',
        fileName: 'leyline_export.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
        lockParentWindow: true,
      );
      if (path == null || !context.mounted) {
        return;
      }
      await File(path).writeAsString(json);
      if (context.mounted) {
        ToastUtils.showSucceedToast(toast, 'Экспорт завершён: $path');
      }
    } catch (e) {
      if (context.mounted) {
        ToastUtils.showErrorToast(toast, 'Ошибка экспорта: $e');
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final toast = ToastUtils.of(context);
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Импорт «Leyline»',
      type: FileType.custom,
      allowedExtensions: ['json'],
      lockParentWindow: true,
    );
    if (result == null) {
      return;
    }
    final path = result.files.single.path;
    if (path == null || path.isEmpty) {
      return;
    }
    if (context.mounted) {
      final json = await File(path).readAsString();
      showDialog<void>(
        context: context,
        builder: (ctx) => ConfirmDialog(
          title: 'Импорт',
          content: 'Восстановить настройки и данные из выбранного файла?',
          onOk: () async {
            final ok = await getIt<BackupRestoreService>().importJson(json, [...AppBackupDataType.values]);
            if (ctx.mounted) {
              ToastUtils.showSucceedToast(toast, ok ? 'Импорт завершён' : 'Ошибка импорта');
            }
          },
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.import_export),
              SizedBox(width: 5),
              Text('Экспорт / Импорт', style: TextStyle(fontSize: 18)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Перенос между устройствами: настройки и данные — вместе или по отдельности.',
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton.tonal(
                onPressed: () => _export(context, withSettings: true, withData: false),
                child: const Text('Экспорт настроек'),
              ),
              FilledButton.tonal(
                onPressed: () => _export(context, withSettings: false, withData: true),
                child: const Text('Экспорт данных'),
              ),
              FilledButton.tonal(
                onPressed: () => _export(context, withSettings: true, withData: true),
                child: const Text('Экспорт всего'),
              ),
              FilledButton(
                onPressed: () => _import(context),
                child: const Text('Импорт из файла'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
