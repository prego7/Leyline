import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leyline/application/bloc.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/generated/l10n.dart';
import 'package:leyline/presentation/settings/widgets/settings_card.dart';
import 'package:leyline/presentation/shared/common_dropdown_button.dart';
import 'package:leyline/presentation/shared/extensions/app_color_scheme_type_extensions.dart';
import 'package:leyline/presentation/shared/extensions/app_theme_type_extensions.dart';
import 'package:leyline/presentation/shared/extensions/i18n_extensions.dart';
import 'package:leyline/presentation/shared/loading.dart';
import 'package:leyline/presentation/shared/styles.dart';
import 'package:leyline/presentation/shared/utils/enum_utils.dart';

class ColorSchemeSettingsCard extends StatelessWidget {
  const ColorSchemeSettingsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return SettingsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.palette),
              Container(
                margin: const EdgeInsets.only(left: 5),
                child: Text(
                  s.colorScheme,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Text(
              s.chooseColorScheme,
              style: const TextStyle(color: Colors.grey),
            ),
          ),
          BlocBuilder<SettingsBloc, SettingsState>(
            builder: (context, state) => switch (state) {
              SettingsStateLoading() => const Loading(useScaffold: false),
              SettingsStateLoaded() => CommonDropdownButton<AppColorSchemeType>(
                hint: s.chooseColorScheme,
                currentValue: state.currentColorScheme,
                padding: Styles.edgeInsetHorizontal16,
                values: EnumUtils.getTranslatedAndSortedEnum<AppColorSchemeType>(
                  AppColorSchemeType.values,
                  (val, _) => s.translateAppColorSchemeType(val),
                ),
                leadingIconBuilder: (val) => Container(
                  margin: const EdgeInsets.only(right: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    color: _getSchemeSwatchColor(val, state.currentAccentColor),
                  ),
                  width: 20,
                  height: 20,
                ),
                onChanged: _colorSchemeChanged,
              ),
            },
          ),
        ],
      ),
    );
  }

  void _colorSchemeChanged(AppColorSchemeType newValue, BuildContext context) {
    context.read<SettingsBloc>().add(SettingsEvent.colorSchemeChanged(newValue: newValue));
  }

  Color _getSchemeSwatchColor(AppColorSchemeType scheme, AppAccentColorType accentColor) {
    if (scheme.isClassic) {
      return accentColor.getAccentColor();
    }
    return scheme.palette.primary;
  }
}
