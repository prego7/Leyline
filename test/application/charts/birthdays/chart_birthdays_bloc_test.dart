import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:leyline/application/bloc.dart';
import 'package:leyline/domain/enums/enums.dart';
import 'package:leyline/domain/services/genshin_service.dart';
import 'package:leyline/domain/services/locale_service.dart';
import 'package:leyline/domain/services/settings_service.dart';
import 'package:leyline/infrastructure/infrastructure.dart';

import '../../../common.dart';
import '../../../mocks.mocks.dart';

void main() {
  late LocaleService localeService;
  late SettingsService settingsService;
  late GenshinService genshinService;

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    settingsService = MockSettingsService();
    when(settingsService.language).thenReturn(AppLanguageType.english);
    when(settingsService.showCharacterDetails).thenReturn(true);
    localeService = LocaleServiceImpl(settingsService);
    final resourceService = getResourceService(settingsService);
    genshinService = GenshinServiceImpl(resourceService, localeService);

    return Future(() async {
      await genshinService.init(AppLanguageType.english);
    });
  });

  test(
    'Initial state',
    () => expect(ChartBirthdaysBloc(genshinService).state, const ChartBirthdaysState.loading(), reason: 'Should match expected value (property=state)'),
  );

  blocTest<ChartBirthdaysBloc, ChartBirthdaysState>(
    'Init emits loaded state',
    build: () => ChartBirthdaysBloc(genshinService),
    act: (bloc) => bloc.add(const ChartBirthdaysEvent.init()),
    expect: () {
      final birthdays = genshinService.characters.getCharacterBirthdaysForCharts();
      return [ChartBirthdaysState.loaded(birthdays: birthdays)];
    },
  );
}
