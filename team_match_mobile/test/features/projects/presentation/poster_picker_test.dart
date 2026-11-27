import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:team_match_mobile/app/app.dart';
import 'package:team_match_mobile/app/router.dart';

void main() {
  testWidgets('ProjectFormScreen poster picker opens cleanly without exceptions', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      const TeamMatchApp(initialRoute: AppRoutes.projectForm),
    );
    await tester.pumpAndSettle();

    final openBtn = find.byKey(const Key('btn_open_poster_picker'));
    expect(openBtn, findsOneWidget);

    await tester.ensureVisible(openBtn);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(openBtn);
    await tester.pumpAndSettle();

    expect(find.text('Poster / Pamflet Proyek'), findsOneWidget);
    expect(find.byKey(const Key('btn_pick_poster_gallery')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
