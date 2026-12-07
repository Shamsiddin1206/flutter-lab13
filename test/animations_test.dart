import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_lab13/demos/implicit_demo.dart';

/// Every demo is a Scaffold, so it needs a MaterialApp around it.
Widget wrap(Widget child) => MaterialApp(home: child);

void main() {
  group('Part 2 · implicit', () {
    // Test 1: the box is mid-way after 300 ms and exactly 220 when settled
    testWidgets('AnimatedContainer is mid-way after 300 ms, 220 when settled',
        (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));
      final box = find.byType(AnimatedContainer);
      expect(tester.getSize(box).width, 100); // starts small

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // first frame: the animation starts here
      await tester.pump(const Duration(milliseconds: 300)); // half of 600 ms

      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle(); // run until nothing moves
      expect(tester.getSize(box).width, 220);
    });

    // Test 2: the FadeTransition inside AnimatedOpacity reaches 1.0
    testWidgets('AnimatedOpacity reaches opacity 1.0 after the tap',
        (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));

      FadeTransition fade() => tester.widget<FadeTransition>(find
          .descendant(
            of: find.byType(AnimatedOpacity),
            matching: find.byType(FadeTransition),
          )
          .first);

      expect(fade().opacity.value, 0.2); // dim at the start
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(fade().opacity.value, 1.0);
    });

    // Bonus test: the AnimatedSwitcher counter
    testWidgets('Counter shows the new number', (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));
      await tester.tap(find.text('Count'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsNothing); // the old number has left
    });
  });
}