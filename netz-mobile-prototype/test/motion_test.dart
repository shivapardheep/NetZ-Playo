import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:netz_mobile_prototype/design.dart';

void main() {
  Widget scene({bool reduce = false, String label = 'First'}) => MaterialApp(
    home: MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Scaffold(body: MotionReveal(index: 3, child: Text(label))),
    ),
  );
  double opacity(WidgetTester tester) => tester
      .widget<Opacity>(
        find
            .descendant(
              of: find.byType(MotionReveal),
              matching: find.byType(Opacity),
            )
            .first,
      )
      .opacity;
  testWidgets('entrance settles once and data refresh does not replay it', (
    tester,
  ) async {
    await tester.pumpWidget(scene());
    expect(opacity(tester), 0);
    await tester.pump(const Duration(milliseconds: 180));
    expect(opacity(tester), greaterThan(0));
    expect(opacity(tester), lessThan(1));
    await tester.pumpAndSettle();
    expect(opacity(tester), 1);
    await tester.pumpWidget(scene(label: 'Refreshed'));
    expect(opacity(tester), 1);
    expect(tester.binding.hasScheduledFrame, isFalse);
  });
  testWidgets(
    'reduced motion is immediately readable and can interrupt an entrance',
    (tester) async {
      await tester.pumpWidget(scene(reduce: true));
      expect(opacity(tester), 1);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(scene());
      await tester.pump(const Duration(milliseconds: 90));
      expect(opacity(tester), lessThan(1));
      await tester.pumpWidget(scene(reduce: true));
      expect(opacity(tester), 1);
      await tester.pumpAndSettle();
      expect(tester.binding.hasScheduledFrame, isFalse);
    },
  );
}
