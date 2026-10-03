import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/features/home/presentation/views/home_view.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

Widget app() => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const HomeView(),
    );

void main() {
  testWidgets('the shell speaks Arabic, right to left', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('تصوير صفحة'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.byType(Scaffold)));
    expect(direction, TextDirection.rtl);
  });

  test('the whole color scheme follows one seed color', () {
    final theme = AppTheme.light();
    expect(theme.colorScheme.primary, isNot(AppColors.confirmed));
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
  });

  test('the four status colors are all different', () {
    final colors = {
      AppColors.confirmed,
      AppColors.unconfirmed,
      AppColors.debt,
      AppColors.voided,
    };
    expect(colors.length, 4);
  });
}
