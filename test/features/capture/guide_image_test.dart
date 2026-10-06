import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/capture/presentation/views/capture_guide_view.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

void main() {
  testWidgets('the guide shows the handwritten example page',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      locale: Locale('ar'),
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: CaptureGuideView(),
    ));
    await tester.pump();
    final image = find.byType(Image);
    expect(image, findsOneWidget);
    expect(find.textContaining('خط اليد'), findsOneWidget);
  });
}
