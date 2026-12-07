import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_lab13/demos/explicit_demo.dart';
import 'package:flutter_lab13/demos/implicit_demo.dart';
import 'package:flutter_lab13/demos/staggered_demo.dart';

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
      await tester.pump();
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
      await tester.pump(const Duration(seconds: 1)); // half of 2 s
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
}