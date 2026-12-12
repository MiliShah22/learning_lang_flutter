import 'package:bonjour_club/core/theme/theme.dart';
import 'package:bonjour_club/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _host(Widget child) => MaterialApp(
  theme: darkTheme,
  home: Scaffold(body: child),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('CountUp counts up to its value', (tester) async {
    await tester.pumpWidget(_host(const CountUp(value: 42)));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('42'), findsNothing); // still counting
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('CountUp shows the final value at once when motion is reduced', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(_host(const CountUp(value: 42)));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('Shake and Pop run when triggered without errors', (tester) async {
    Widget build(int trigger) => _host(
      Shake(trigger: trigger, child: Pop(trigger: trigger, child: const Text('x'))),
    );
    await tester.pumpWidget(build(0));
    await tester.pumpWidget(build(1));
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('x'), findsOneWidget);
  });

  testWidgets('result panel celebrates with confetti', (tester) async {
    await tester.pumpWidget(
      _host(
        DonePanel(
          title: 'Done',
          subtitle: 'Nice',
          emoji: '🎉',
          onDone: () {},
        ),
      ),
    );
    expect(find.byType(ConfettiBurst), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('confetti is skipped when motion is reduced', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(_host(const SizedBox.expand(child: ConfettiBurst())));
    expect(
      find.descendant(
        of: find.byType(ConfettiBurst),
        matching: find.byType(CustomPaint),
      ),
      findsNothing,
    );
  });
}
