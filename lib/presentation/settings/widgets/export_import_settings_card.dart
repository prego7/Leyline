import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/services/backup_restore_service.dart';
import 'package:leyline/injection.dart';
import 'package:leyline/presentation/settings/widgets/settings_card.dart';
import 'package:leyline/presentation/shared/dialogs/confirm_dialog.dart';
import 'package:leyline/presentation/shared/utils/toast_utils.dart';

/// Export/import of settings and data (JSON).
/// Transfer between app instances: "settings" and "data" — together or
/// separately. (Full localization lives in the l10n layer; this card keeps
/// simple English labels for now.)
class ExportImportSettingsCard extends StatelessWidget {
  static const List<AppBackupDataType> _allDataTypes = [
    AppBackupDataType.inventory,
    AppBackupDataType.calculatorAscMaterials,
    AppBackupDataType.tierList,
    AppBackupDataType.customBuilds,
    AppBackupDataType.gameCodes,
    AppBackupDataType.notifications,
    AppBackupDataType.wishSimulator,
    AppBackupDataType.teams,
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
        dialogTitle: 'Export Leyline',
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
        ToastUtils.showSucceedToast(toast, 'Export finished: $path');
      }
    } catch (e) {
      if (context.mounted) {
        ToastUtils.showErrorToast(toast, 'Export error: $e');
      }
    }
  }

  Future<void> _import(BuildContext context) async {
    final toast = ToastUtils.of(context);
    final result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Import Leyline',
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
          title: 'Import',
          content: 'Restore settings and data from the selected file?',
          onOk: () async {
            final ok = await getIt<BackupRestoreService>().importJson(json, [...AppBackupDataType.values]);
            if (ctx.mounted) {
              ToastUtils.showSucceedToast(toast, ok ? 'Import finished' : 'Import error');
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
              Text('Export / Import', style: TextStyle(fontSize: 18)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text(
              'Transfer between devices: settings and data — together or separately.',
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
                child: const Text('Export settings'),
              ),
              FilledButton.tonal(
                onPressed: () => _export(context, withSettings: false, withData: true),
                child: const Text('Export data'),
              ),
              FilledButton.tonal(
                onPressed: () => _export(context, withSettings: true, withData: true),
                child: const Text('Export all'),
              ),
              FilledButton(
                onPressed: () => _import(context),
                child: const Text('Import from file'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
