import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_lab13/demos/animated_list_demo.dart';
import 'package:flutter_lab13/demos/custom_demo.dart';
import 'package:flutter_lab13/demos/explicit_demo.dart';
import 'package:flutter_lab13/demos/hero_demo.dart';
import 'package:flutter_lab13/demos/implicit_demo.dart';
import 'package:flutter_lab13/demos/shopping_list_demo.dart';
import 'package:flutter_lab13/demos/staggered_demo.dart';
import 'package:flutter_lab13/widgets/ring_painter.dart';
import 'package:flutter_lab13/widgets/wave_painter.dart';

/// Every demo is a Scaffold, so it needs a MaterialApp around it.
Widget wrap(Widget child) => MaterialApp(home: child);

void main() {
  // ───────────── Part 2 · implicit ─────────────
  group('Part 2 · implicit', () {
    testWidgets('AnimatedContainer is mid-way after 300 ms, 220 when settled',
        (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));
      final box = find.byType(AnimatedContainer);
      expect(tester.getSize(box).width, 100);

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // first frame: the animation starts here
      await tester.pump(const Duration(milliseconds: 300));

      final mid = tester.getSize(box).width;
      expect(mid, greaterThan(100));
      expect(mid, lessThan(220));

      await tester.pumpAndSettle();
      expect(tester.getSize(box).width, 220);
    });

    testWidgets('AnimatedOpacity reaches opacity 1.0 after the tap',
        (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));

      FadeTransition fade() => tester.widget<FadeTransition>(find
          .descendant(
            of: find.byType(AnimatedOpacity),
            matching: find.byType(FadeTransition),
          )
          .first);

      expect(fade().opacity.value, 0.2);
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(fade().opacity.value, 1.0);
    });

    testWidgets('Counter shows the new number', (tester) async {
      await tester.pumpWidget(wrap(const ImplicitDemo()));
      await tester.tap(find.text('Count'));
      await tester.pumpAndSettle();
      expect(find.text('1'), findsOneWidget);
      expect(find.text('0'), findsNothing);
    });
  });

  // ───────────── Part 3 · explicit ─────────────
  group('Part 3 · explicit', () {
    testWidgets('Forward for 1 s of 2 s shows 50 %', (tester) async {
      await tester.pumpWidget(wrap(const ExplicitDemo()));
      await tester.tap(find.text('Forward'));
      await tester.pump(); // first frame: the controller starts here
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('50 %'), findsOneWidget);
    });

    testWidgets('Staggered box is 200 wide when finished', (tester) async {
      await tester.pumpWidget(wrap(const StaggeredDemo()));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byKey(const ValueKey('stagger-box'))).width,
        200,
      );
    });
  });

  // ───────────── Part 4 · Hero and lists ─────────────
  group('Part 4 · motion', () {
    testWidgets('AnimatedList adds Item 4, then removes it', (tester) async {
      await tester.pumpWidget(wrap(const AnimatedListDemo()));

      await tester.tap(find.byType(FloatingActionButton));
      await tester.pump(); // first frame starts the insert animation
      await tester.pump(const Duration(milliseconds: 150)); // half of 300 ms
      expect(find.text('Item 4'), findsOneWidget);

      await tester.pumpAndSettle(); // full height, so the tap hits the button
      await tester.tap(find.descendant(
        of: find.widgetWithText(ListTile, 'Item 4'),
        matching: find.byIcon(Icons.delete),
      ));
      await tester.pumpAndSettle();
      expect(find.text('Item 4'), findsNothing);
    });

    testWidgets('Hero: tapping the first box opens box-0', (tester) async {
      await tester.pumpWidget(wrap(const HeroDemo()));
      await tester.tap(find.byType(Hero).first);
      await tester.pumpAndSettle(); // waits for the whole flight
      expect(find.text('box-0'), findsOneWidget);
    });

    testWidgets('Shopping list: add, count, clear all', (tester) async {
      await tester.pumpWidget(wrap(const ShoppingListDemo()));
      expect(find.text('3 items'), findsOneWidget);
      expect(find.text('Your list is empty. Add something above.'), findsNothing);

      await tester.enterText(find.byType(TextField), 'Coffee');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsOneWidget);
      expect(find.text('4 items'), findsOneWidget);

      await tester.tap(find.text('Clear all'));
      await tester.pump(const Duration(seconds: 1)); // 4 removals x 80 ms fit in 1 s
      await tester.pumpAndSettle();
      expect(find.text('Coffee'), findsNothing);
      expect(find.text('Your list is empty. Add something above.'), findsOneWidget);
    });
  });

  // ───────────── Part 5 · custom painters ─────────────
  group('Part 5 · custom', () {
    // Unit test: plain Dart, no widgets, no screen
    test('RingPainter repaints only when progress changes', () {
      // newPainter.shouldRepaint(oldPainter)
      expect(const RingPainter(0.5).shouldRepaint(const RingPainter(0.5)), isFalse);
      expect(const RingPainter(0.5).shouldRepaint(const RingPainter(0.75)), isTrue);
    });

    // Widget test: the screen runs for 1 s without errors and uses WavePainter
    testWidgets('CustomDemo runs 1 s and paints a WavePainter', (tester) async {
      await tester.pumpWidget(wrap(const CustomDemo()));
      await tester.pump(const Duration(seconds: 1)); // NOT pumpAndSettle
      expect(tester.takeException(), isNull);
      expect(
        find.byWidgetPredicate((w) => w is CustomPaint && w.painter is WavePainter),
        findsOneWidget,
      );
    });
  });
}