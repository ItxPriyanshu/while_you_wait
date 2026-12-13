import 'dart:ui' show Size;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:while_you_wait/app/while_you_wait_app.dart';

void main() {
  testWidgets('app opens in the student workspace', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WhileYouWaitApp()));

    expect(find.text('Good morning, Sam.'), findsOneWidget);
    expect(find.text('Complete check-in'), findsOneWidget);
    expect(find.text('Play demo'), findsNothing);
  });

  testWidgets('student home stays organized on a phone-sized screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const ProviderScope(child: WhileYouWaitApp()));
    expect(tester.takeException(), isNull);

    expect(find.text('Recent check-ins'), findsOneWidget);
    expect(find.text('Quick support'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'check-in, counsellor review, and appointment offer are connected',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: WhileYouWaitApp()));

      await tester.tap(find.text('Complete check-in'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('WORSE'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Submit check-in'));
      await tester.tap(find.text('Submit check-in'));
      await tester.pumpAndSettle();

      await _switchWorkspace(tester, 'Counsellor workspace');
      expect(find.text('EARLY WARNING · REVIEW TODAY'), findsOneWidget);

      await tester.ensureVisible(find.text('Review case').last);
      await tester.tap(find.text('Review case').last);
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Offer earlier appointment'));
      await tester.tap(find.text('Offer earlier appointment'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Send offer'));
      await tester.pumpAndSettle();

      await _switchWorkspace(tester, 'Student workspace');
      await tester.tap(find.text('View offer'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Accept earlier appointment'));
      await tester.tap(find.text('Accept earlier appointment'));
      await tester.pumpAndSettle();

      expect(
        find.textContaining('Your earlier appointment is confirmed'),
        findsOneWidget,
      );
    },
  );

  testWidgets('marking Sam reviewed clears the overview alert', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: WhileYouWaitApp()));

    await tester.tap(find.text('Complete check-in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WORSE'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Submit check-in'));
    await tester.tap(find.text('Submit check-in'));
    await tester.pumpAndSettle();

    await _switchWorkspace(tester, 'Counsellor workspace');
    await tester.ensureVisible(find.text('Review case').last);
    await tester.tap(find.text('Review case').last);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Mark alert as reviewed'));
    await tester.tap(find.text('Mark alert as reviewed'));
    await tester.pumpAndSettle();

    expect(find.text('REVIEW COMPLETED'), findsOneWidget);
    expect(find.text('Alert marked as reviewed'), findsOneWidget);

    await tester.tap(find.text('Back to overview'));
    await tester.pumpAndSettle();

    expect(find.text('EARLY WARNING · REVIEW TODAY'), findsNothing);
    expect(find.text('Reviewed'), findsOneWidget);
  });
}

Future<void> _switchWorkspace(WidgetTester tester, String workspace) async {
  await tester.tap(find.byTooltip('Switch workspace'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(workspace));
  await tester.pumpAndSettle();
}
