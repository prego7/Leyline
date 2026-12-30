import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/bloc.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/settings/widgets/settings_card.dart';
import 'package:leyline/presentation/shared/common_dropdown_button.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';
import 'package:leyline/presentation/shared/loading.dart';
import 'package:leyline/presentation/shared/styles.dart';
import 'package:leyline/presentation/shared/utils/enum_utils.dart';
import 'package:leyline/presentation/shared/utils/toast_utils.dart';

class LanguageSettingsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    final theme = Theme.of(context);
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.language),
              Container(
                margin: const EdgeInsets.only(left: 5),
                child: Text(
                  s.language,
                  style: theme.textTheme.titleLarge,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              s.chooseLanguage,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) => switch (state) {
              SettingsStateLoading() => const Loading(useScaffold: false),
              SettingsStateLoaded() => CommonDropdownButton<AppLanguageType>(
                hint: s.chooseLanguage,
                currentValue: state.currentLanguage,
                padding: Styles.edgeInsetHorizontal16,
                values: EnumUtils.getTranslatedAndSortedEnum<AppLanguageType>(
                  AppLanguageType.values,
                  (val, _) => s.translateAppLanguageType(val),
                ),
                onChanged: _languageChanged,
              ),
            },
          ),
        ],
      ),
    );
  }

  void _languageChanged(AppLanguageType newValue, BuildContext context) {
    final s = S.of(context);
    final fToast = ToastUtils.of(context);
    ToastUtils.showInfoToast(fToast, s.restartMayBeNeeded);
    context.read<SettingsBloc>().add(SettingsEvent.languageChanged(newValue: newValue));
  }
}
