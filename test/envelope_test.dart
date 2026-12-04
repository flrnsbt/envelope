import 'package:envelope/envelope.dart';
import 'package:envelope/src/ui/painters/envelope/envelope_painter.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Settings models', () {
    test(
      'EnvelopeUiSettings supports equality, copyWith, and clearing shadow',
      () {
        const base = EnvelopeUiSettings();
        final copy = base.copyWith();
        expect(copy, equals(base));
        expect(copy.hashCode, equals(base.hashCode));

        final modified = base.copyWith(cornerRadius: 16.0);
        expect(modified, isNot(equals(base)));
        expect(modified.cornerRadius, 16.0);

        final noShadow = base.copyWith(clearEnvelopeShadow: true);
        expect(noShadow.envelopeShadowColor, isNull);
      },
    );

    test(
      'LetterUiSettings supports equality, copyWith, and clearing shadow',
      () {
        const base = LetterUiSettings();
        final copy = base.copyWith();
        expect(copy, equals(base));
        expect(copy.hashCode, equals(base.hashCode));

        final modified = base.copyWith(padding: 32.0);
        expect(modified, isNot(equals(base)));
        expect(modified.padding, 32.0);

        final noShadow = base.copyWith(clearShadow: true);
        expect(noShadow.shadowColor, isNull);
      },
    );
  });

  group('AnimatedEnvelopeWidget customization', () {
    testWidgets('open and close gestures can be controlled independently', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 100),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              animationDuration: const Duration(milliseconds: 100),
              enableOpenGesture: true,
              enableCloseGesture: false,
              letterText: 'Tap me',
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AnimatedEnvelopeWidget));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);

      await tester.tap(find.byType(LetterWidget));
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
    });

    testWidgets(
      'opening can be disabled while letter closing remains enabled',
      (tester) async {
        final controller = AnimatedEnvelopeController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 100),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Center(
              child: AnimatedEnvelopeWidget(
                controller: controller,
                animationDuration: const Duration(milliseconds: 100),
                enableOpenGesture: false,
                enableCloseGesture: true,
                letterText: 'Tap me',
              ),
            ),
          ),
        );

        await tester.tap(find.byType(AnimatedEnvelopeWidget));
        await tester.pumpAndSettle();
        expect(controller.isClosed, isTrue);

        controller.open();
        await tester.pumpAndSettle();
        await tester.tap(find.byType(LetterWidget));
        await tester.pumpAndSettle();
        expect(controller.isClosed, isTrue);
      },
    );

    testWidgets('letter gesture builder wraps each letter', (tester) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 100),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              letterGestureBuilder: (child) => KeyedSubtree(
                key: const ValueKey('custom-letter-gesture'),
                child: child,
              ),
              letterText: 'Custom gestures',
            ),
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('custom-letter-gesture')),
        findsOneWidget,
      );
    });

    testWidgets('letter content margin and envelope front widget are exposed', (
      tester,
    ) async {
      const contentMargin = EdgeInsets.fromLTRB(12, 16, 20, 24);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              LetterWidget.unfolded(
                settings: const LetterUiSettings(),
                width: 120,
                fullHeight: 180,
                contentMargin: contentMargin,
                content: const SizedBox(key: ValueKey('margined-letter')),
              ),
              EnvelopeFrontWidget(
                width: 160,
                height: 90,
                content: const SizedBox(key: ValueKey('front-overlay')),
              ),
              AnimatedEnvelopeWidget(
                width: 160,
                height: 90,
                envelopeFrontContent: const SizedBox(
                  key: ValueKey('animated-front-overlay'),
                ),
              ),
            ],
          ),
        ),
      );

      final contentPadding = tester.widget<Padding>(
        find.ancestor(
          of: find.byKey(const ValueKey('margined-letter')),
          matching: find.byType(Padding),
        ),
      );
      expect(contentPadding.padding, contentMargin);
      expect(find.byKey(const ValueKey('front-overlay')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('animated-front-overlay')),
        findsOneWidget,
      );
    });
  });

  group('AnimatedEnvelopeController', () {
    testWidgets('open, close, toggle, and reset update state', (tester) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      final statuses = <AnimationStatus>[];
      controller.addStatusListener(statuses.add);

      expect(controller.isClosed, isTrue);
      expect(controller.isOpen, isFalse);

      controller.open();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(controller.isOpen, isTrue);
      expect(statuses, contains(AnimationStatus.completed));

      controller.toggle();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(controller.isClosed, isTrue);
      expect(statuses.last, AnimationStatus.dismissed);

      controller.removeStatusListener(statuses.add);
      controller.value = 0.5;
      expect(controller.isClosed, isFalse);
      expect(controller.isOpen, isFalse);
      controller.reset();
      expect(controller.isClosed, isTrue);
    });
  });

  group('Static widgets and painters', () {
    testWidgets('EnvelopeWidget factories forward text and progress', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              EnvelopeWidget.closed(text: 'Closed'),
              EnvelopeWidget.opened(text: 'Opened', drawWaxSeal: false),
            ],
          ),
        ),
      );

      final closed = tester.widget<EnvelopeWidget>(
        find.byType(EnvelopeWidget).first,
      );
      final opened = tester.widget<EnvelopeWidget>(
        find.byType(EnvelopeWidget).last,
      );
      expect(closed.waxSealProgress, 0);
      expect(closed.flapProgress, 0);
      expect(closed.text, 'Closed');
      expect(opened.waxSealProgress, 1);
      expect(opened.flapProgress, 1);
      expect(opened.text, 'Opened');
      expect(opened.drawWaxSeal, isFalse);
    });

    testWidgets('LetterWidget ignores pointer events on content while folded', (
      tester,
    ) async {
      var taps = 0;
      Widget buildLetter(double progress) => Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: LetterWidget(
            settings: const LetterUiSettings(),
            fullHeight: 300,
            progress: progress,
            content: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => taps++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      await tester.pumpWidget(buildLetter(0.0));
      await tester.tap(find.byType(LetterWidget));
      expect(taps, 0);

      await tester.pumpWidget(buildLetter(1.0));
      await tester.tap(find.byType(LetterWidget));
      expect(taps, 1);
    });

    test('EnvelopePainter.shouldRepaint avoids redundant repaints', () {
      const settings = EnvelopeUiSettings();
      const spanA = TextSpan(text: 'VIP');
      const spanB = TextSpan(text: 'Guest');
      final a = EnvelopePainter(settings, 70, text: 'Hello');
      final b = EnvelopePainter(settings, 70, text: 'Hello');
      final c = EnvelopePainter(settings, 70, text: 'Changed');
      final d = EnvelopePainter(settings, 70, text: 'Hello', flapProgress: 0.5);
      final e = EnvelopePainter(
        settings,
        70,
        text: 'Hello',
        textSealSpacing: 32.0,
      );
      final f = EnvelopePainter(settings, 70, richText: spanA);
      final g = EnvelopePainter(settings, 70, richText: spanB);

      expect(b.shouldRepaint(a), isFalse);
      expect(c.shouldRepaint(a), isTrue);
      expect(d.shouldRepaint(a), isTrue);
      expect(e.shouldRepaint(a), isTrue);
      expect(f.shouldRepaint(g), isTrue);
    });

    testWidgets('EnvelopeWidget and LetterWidget accept richText and styling', (
      tester,
    ) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: SingleChildScrollView(
            child: Column(
              children: [
                EnvelopeWidget.closed(
                  richText: const TextSpan(
                    text: 'To: ',
                    children: [
                      TextSpan(
                        text: 'Elena',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  textStyle: const TextStyle(fontSize: 22),
                  textAlign: TextAlign.left,
                  textSealSpacing: 28.0,
                ),
                LetterWidget.unfolded(
                  settings: const LetterUiSettings(),
                  fullHeight: 320,
                  richText: const TextSpan(text: 'Rich letter body'),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      );

      final env = tester.widget<EnvelopeWidget>(find.byType(EnvelopeWidget));
      final letter = tester.widget<LetterWidget>(find.byType(LetterWidget));
      expect(env.textSealSpacing, 28.0);
      expect(env.textAlign, TextAlign.left);
      expect(env.richText, isNotNull);
      expect(letter.richText, isNotNull);
      expect(letter.textAlign, TextAlign.center);
    });
  });

  group('AnimatedEnvelopeWidget', () {
    testWidgets('tap toggles open and close when gestures enabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              animationDuration: Duration(milliseconds: 200),
              fullLetterHeight: 400,
              letterText: 'Hello',
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AnimatedEnvelopeWidget));
      await tester.pumpAndSettle();

      final letter = tester.widget<LetterWidget>(find.byType(LetterWidget));
      expect(letter.progress, 1.0);

      await tester.tap(find.byType(LetterWidget));
      await tester.pumpAndSettle();

      final closedLetter = tester.widget<LetterWidget>(
        find.byType(LetterWidget, skipOffstage: false),
      );
      expect(closedLetter.progress, 0.0);
    });

    testWidgets('enableGestures false ignores taps and honors controller', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              enableGestures: false,
              letterText: 'Controlled',
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AnimatedEnvelopeWidget));
      await tester.pump(const Duration(milliseconds: 250));
      expect(controller.isClosed, isTrue);

      controller.open();
      await tester.pumpAndSettle();
      expect(controller.isOpen, isTrue);
    });

    testWidgets('expandLayoutOnOpen false keeps envelope position fixed', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              AnimatedEnvelopeWidget(
                controller: controller,
                expandLayoutOnOpen: false,
                width: 300,
                height: 180,
                fullLetterHeight: 420,
              ),
            ],
          ),
        ),
      );

      final before = tester.getTopLeft(find.byType(EnvelopeFrontWidget));
      final sizeBefore = tester.getSize(find.byType(AnimatedEnvelopeWidget));

      controller.open();
      await tester.pumpAndSettle();

      final after = tester.getTopLeft(find.byType(EnvelopeFrontWidget));
      final sizeAfter = tester.getSize(find.byType(AnimatedEnvelopeWidget));

      expect(sizeBefore, const Size(300, 180));
      expect(sizeAfter, const Size(300, 180));
      expect(after, equals(before));
    });

    testWidgets('expandLayoutOnOpen true expands bounds to fullLetterHeight', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            children: [
              AnimatedEnvelopeWidget(
                controller: controller,
                expandLayoutOnOpen: true,
                width: 300,
                height: 180,
                fullLetterHeight: 420,
              ),
            ],
          ),
        ),
      );

      expect(
        tester.getSize(find.byType(AnimatedEnvelopeWidget)),
        const Size(300, 180),
      );

      controller.open();
      await tester.pumpAndSettle();

      expect(
        tester.getSize(find.byType(AnimatedEnvelopeWidget)),
        const Size(300, 420),
      );
    });

    testWidgets('letters reveals multiple papers one after another', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 600),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              letters: const [
                EnvelopeLetter(text: 'First paper'),
                EnvelopeLetter(text: 'Second paper'),
                EnvelopeLetter(text: 'Third paper'),
              ],
            ),
          ),
        ),
      );

      List<double> progresses() => tester
          .widgetList<LetterWidget>(find.byType(LetterWidget))
          .map((letter) => letter.progress)
          .toList();

      controller.value = 0.60;
      await tester.pump();
      // Exactly one paper fully unfolded while the others haven't
      // started (layer order differs mid-animation, so compare counts).
      final midProgresses = progresses();
      expect(midProgresses.where((p) => p == 1.0).length, 1);
      expect(midProgresses.where((p) => p == 0.0).length, 2);

      controller.open();
      await tester.pumpAndSettle();
      expect(progresses(), [1.0, 1.0, 1.0]);
      expect(find.byType(LetterWidget), findsNWidgets(3));
    });

    testWidgets('spread papers receive taps outside envelope bounds', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              width: 300,
              height: 180,
              fullLetterHeight: 400,
              letterSpread: 0.8,
              letters: const [
                EnvelopeLetter(text: 'Left'),
                EnvelopeLetter(text: 'Middle'),
                EnvelopeLetter(text: 'Right'),
              ],
            ),
          ),
        ),
      );

      // Closed: the widget keeps the envelope footprint.
      expect(
        tester.getSize(find.byType(AnimatedEnvelopeWidget)),
        const Size(300, 180),
      );

      controller.open();
      await tester.pumpAndSettle();

      // Open: layout grows to cover the whole spread
      // (300 * (1 + 2 * 0.8) + 16 = 796, 400 + 2 * 8 + 24 = 440).
      expect(
        tester.getSize(find.byType(AnimatedEnvelopeWidget)),
        const Size(796, 440),
      );

      // Tap the left paper's center, which is outside the original envelope
      // width but inside the expanded spread bounds.
      final center = tester.getCenter(find.byType(AnimatedEnvelopeWidget));
      final leftPaper = find.byType(LetterWidget).first;
      final leftPaperCenter = tester.getCenter(leftPaper);
      expect(leftPaperCenter.dx, lessThan(center.dx - 150));
      await tester.tapAt(leftPaperCenter);
      await tester.pumpAndSettle();
      expect(controller.isClosed, isTrue);
    });

    testWidgets('letters falls back to single-letter params when empty', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              letters: const [],
              letterText: 'Legacy letter',
            ),
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();

      final letter = tester.widget<LetterWidget>(find.byType(LetterWidget));
      expect(letter.progress, 1.0);
      expect(letter.text, 'Legacy letter');
    });

    test('EnvelopeLetter validates mutually exclusive content and height', () {
      expect(
        () => EnvelopeLetter(
          text: 'A',
          richText: const TextSpan(text: 'B'),
        ),
        throwsAssertionError,
      );
      expect(
        () => EnvelopeLetter(text: 'A', content: const SizedBox()),
        throwsAssertionError,
      );
      expect(() => EnvelopeLetter(fullHeight: 0), throwsAssertionError);
      expect(() => EnvelopeLetter(fullHeight: -10), throwsAssertionError);
    });

    testWidgets('letters forwards per-sheet settings, content, and margins', (
      tester,
    ) async {
      const customSettings = LetterUiSettings(padding: 32);
      const widgetDefaults = LetterUiSettings(padding: 16);
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              letterUiSettings: widgetDefaults,
              fullLetterHeight: 500,
              letterContentMargin: const EdgeInsets.all(24),
              letters: const [
                EnvelopeLetter(
                  settings: customSettings,
                  fullHeight: 360,
                  richText: TextSpan(text: 'Rich sheet'),
                  contentMargin: EdgeInsets.all(8),
                ),
                EnvelopeLetter(content: Text('Widget sheet')),
              ],
            ),
          ),
        ),
      );

      controller.open();
      await tester.pumpAndSettle();

      final letters = tester
          .widgetList<LetterWidget>(find.byType(LetterWidget))
          .toList();
      expect(letters, hasLength(2));
      expect(letters[0].settings, customSettings);
      expect(letters[0].fullHeight, 360);
      expect(letters[0].richText, isNotNull);
      expect(letters[0].contentMargin, const EdgeInsets.all(8));
      expect(letters[1].settings, widgetDefaults);
      expect(letters[1].fullHeight, 500);
      expect(letters[1].contentMargin, const EdgeInsets.all(24));
      expect(find.text('Widget sheet'), findsOneWidget);
    });

    testWidgets(
      'letterActions stays hidden until the last paper in letters unfolds',
      (tester) async {
        final controller = AnimatedEnvelopeController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 200),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) => Center(
                    child: AnimatedEnvelopeWidget(
                      controller: controller,
                      letterSpread: 1.0,
                      letters: const [
                        EnvelopeLetter(text: 'First'),
                        EnvelopeLetter(text: 'Second'),
                        EnvelopeLetter(text: 'Third'),
                      ],
                      letterActions: [
                        LetterActionButton(
                          icon: const IconData(
                            0xe5cd,
                            fontFamily: 'MaterialIcons',
                          ),
                          semanticLabel: 'Close',
                          onPressed: controller.close,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        // At 0.92 the first two papers are open, but the third has barely
        // started unfolding so the action bar must not appear yet.
        controller.value = 0.92;
        await tester.pump();
        expect(find.byType(LetterActionButton), findsNothing);

        controller.open();
        await tester.pumpAndSettle();
        expect(find.byType(LetterActionButton), findsOneWidget);
      },
    );

    testWidgets(
      'letterActions anchors to outer edge of multi-letter spread and switches corners',
      (tester) async {
        final controller = AnimatedEnvelopeController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 200),
        );
        addTearDown(controller.dispose);

        var alignment = LetterActionBarAlignment.topLeft;
        var tapped = 0;

        late StateSetter rebuild;
        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) => StatefulBuilder(
                    builder: (context, setState) {
                      rebuild = setState;
                      return Center(
                        child: AnimatedEnvelopeWidget(
                          controller: controller,
                          width: 240,
                          height: 150,
                          fullLetterHeight: 360,
                          letterSpread: 1.0,
                          letterActionBarAlignment: alignment,
                          letters: const [
                            EnvelopeLetter(text: 'Left'),
                            EnvelopeLetter(text: 'Middle'),
                            EnvelopeLetter(text: 'Right'),
                          ],
                          letterActions: [
                            LetterActionButton(
                              icon: const IconData(
                                0xe838,
                                fontFamily: 'MaterialIcons',
                              ),
                              semanticLabel: 'Action',
                              onPressed: () => tapped++,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        final center = tester.getCenter(find.byType(AnimatedEnvelopeWidget));
        // For topLeft, the button sits to the left of the leftmost paper
        // (left of center.dx - 1.5 * 240).
        final topLeftPos = tester.getCenter(find.bySemanticsLabel('Action'));
        expect(topLeftPos.dx, lessThan(center.dx - 240));
        await tester.tap(find.bySemanticsLabel('Action'));
        await tester.pump();
        expect(tapped, 1);

        // Switch to topRight while open: button moves to the right of the
        // rightmost paper.
        rebuild(() => alignment = LetterActionBarAlignment.topRight);
        await tester.pumpAndSettle();
        final topRightPos = tester.getCenter(find.bySemanticsLabel('Action'));
        expect(topRightPos.dx, greaterThan(center.dx + 240));
        await tester.tap(find.bySemanticsLabel('Action'));
        await tester.pump();
        expect(tapped, 2);

        // Switch to bottomLeft while open: button moves to the left of the
        // leftmost paper at the bottom.
        rebuild(() => alignment = LetterActionBarAlignment.bottomLeft);
        await tester.pumpAndSettle();
        final bottomLeftPos = tester.getCenter(find.bySemanticsLabel('Action'));
        expect(bottomLeftPos.dx, lessThan(center.dx - 240));
        expect(bottomLeftPos.dy, greaterThan(topLeftPos.dy));
      },
    );

    testWidgets(
      'per-letter EnvelopeLetter.actions animate per sheet and respond to taps',
      (tester) async {
        final controller = AnimatedEnvelopeController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 600),
        );
        addTearDown(controller.dispose);

        var firstTaps = 0;
        var secondTaps = 0;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) => Center(
                    child: AnimatedEnvelopeWidget(
                      controller: controller,
                      width: 240,
                      height: 150,
                      fullLetterHeight: 360,
                      letterSpread: 1.1,
                      letters: [
                        EnvelopeLetter(
                          text: 'First',
                          actionBarAlignment: LetterActionBarAlignment.topLeft,
                          actions: [
                            LetterActionButton(
                              icon: const IconData(
                                0xe838,
                                fontFamily: 'MaterialIcons',
                              ),
                              semanticLabel: 'First action',
                              onPressed: () => firstTaps++,
                            ),
                          ],
                        ),
                        EnvelopeLetter(
                          text: 'Second',
                          actionBarAlignment: LetterActionBarAlignment.topRight,
                          actions: [
                            LetterActionButton(
                              icon: const IconData(
                                0xe838,
                                fontFamily: 'MaterialIcons',
                              ),
                              semanticLabel: 'Second action',
                              onPressed: () => secondTaps++,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        // Midway through: only the first paper has unfolded, so only its
        // action bar should be present.
        controller.value = 0.66;
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));
        expect(find.bySemanticsLabel('First action'), findsOneWidget);
        expect(find.bySemanticsLabel('Second action'), findsNothing);

        // Fully open: both sheets' action bars are visible and interactive.
        controller.open();
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel('First action'), findsOneWidget);
        expect(find.bySemanticsLabel('Second action'), findsOneWidget);

        await tester.tap(find.bySemanticsLabel('First action'));
        await tester.tap(find.bySemanticsLabel('Second action'));
        await tester.pump();
        expect(firstTaps, 1);
        expect(secondTaps, 1);

        // Closing dismisses all action bars cleanly.
        controller.close();
        await tester.pumpAndSettle();
        expect(find.byType(LetterActionButton), findsNothing);
      },
    );

    testWidgets(
      'per-letter actionBarAlignment can be changed independently per sheet',
      (tester) async {
        final controller = AnimatedEnvelopeController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 200),
        );
        addTearDown(controller.dispose);

        var page1Align = LetterActionBarAlignment.topLeft;
        var page2Align = LetterActionBarAlignment.bottomRight;
        late StateSetter rebuild;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) => StatefulBuilder(
                    builder: (context, setState) {
                      rebuild = setState;
                      return Center(
                        child: AnimatedEnvelopeWidget(
                          controller: controller,
                          width: 240,
                          height: 150,
                          fullLetterHeight: 360,
                          letterSpread: 1.48,
                          letters: [
                            EnvelopeLetter(
                              text: 'Page 1',
                              actionBarAlignment: page1Align,
                              actions: [
                                LetterActionButton(
                                  icon: const IconData(
                                    0xe838,
                                    fontFamily: 'MaterialIcons',
                                  ),
                                  semanticLabel: 'Page 1 btn',
                                  onPressed: () {},
                                ),
                              ],
                            ),
                            EnvelopeLetter(
                              text: 'Page 2',
                              actionBarAlignment: page2Align,
                              actions: [
                                LetterActionButton(
                                  icon: const IconData(
                                    0xe838,
                                    fontFamily: 'MaterialIcons',
                                  ),
                                  semanticLabel: 'Page 2 btn',
                                  onPressed: () {},
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );

        controller.open();
        await tester.pumpAndSettle();

        final p1Initial = tester.getCenter(find.bySemanticsLabel('Page 1 btn'));
        final p2Initial = tester.getCenter(find.bySemanticsLabel('Page 2 btn'));

        // Move Page 1 from topLeft -> bottomRight while leaving Page 2 fixed.
        rebuild(() => page1Align = LetterActionBarAlignment.bottomRight);
        await tester.pumpAndSettle();

        final p1Moved = tester.getCenter(find.bySemanticsLabel('Page 1 btn'));
        final p2Unchanged = tester.getCenter(
          find.bySemanticsLabel('Page 2 btn'),
        );

        expect(p1Moved.dx, greaterThan(p1Initial.dx));
        expect(p1Moved.dy, greaterThan(p1Initial.dy));
        expect(p2Unchanged, equals(p2Initial));
      },
    );

    testWidgets(
      'global letterActions sits further outer when sharing a corner with a sheet action bar',
      (tester) async {
        for (final align in [
          LetterActionBarAlignment.topRight,
          LetterActionBarAlignment.topLeft,
        ]) {
          final controller = AnimatedEnvelopeController(
            vsync: const TestVSync(),
            duration: const Duration(milliseconds: 200),
          );
          addTearDown(controller.dispose);

          var sheetTapped = 0;
          var globalTapped = 0;

          await tester.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: Overlay(
                key: ValueKey(align),
                initialEntries: [
                  OverlayEntry(
                    builder: (context) => Center(
                      child: AnimatedEnvelopeWidget(
                        controller: controller,
                        width: 240,
                        height: 150,
                        fullLetterHeight: 360,
                        letterSpread: 1.1,
                        letterActionBarAlignment: align,
                        letterActions: [
                          LetterActionButton(
                            icon: const IconData(
                              0xe5cd,
                              fontFamily: 'MaterialIcons',
                            ),
                            semanticLabel: 'Global action',
                            onPressed: () => globalTapped++,
                          ),
                        ],
                        letters: [
                          EnvelopeLetter(
                            text: 'Left',
                            actionBarAlignment: align,
                            actions: [
                              LetterActionButton(
                                icon: const IconData(
                                  0xe838,
                                  fontFamily: 'MaterialIcons',
                                ),
                                semanticLabel: 'Left sheet action',
                                onPressed: () => sheetTapped++,
                              ),
                            ],
                          ),
                          EnvelopeLetter(
                            text: 'Right',
                            actionBarAlignment: align,
                            actions: [
                              LetterActionButton(
                                icon: const IconData(
                                  0xe838,
                                  fontFamily: 'MaterialIcons',
                                ),
                                semanticLabel: 'Right sheet action',
                                onPressed: () => sheetTapped++,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );

          controller.open();
          await tester.pumpAndSettle();

          final outerSheetLabel = align.isLeft
              ? 'Left sheet action'
              : 'Right sheet action';
          final sheetCenter = tester.getCenter(
            find.bySemanticsLabel(outerSheetLabel),
          );
          final globalCenter = tester.getCenter(
            find.bySemanticsLabel('Global action'),
          );

          // Global bar sits strictly further outer than the sheet bar and
          // both remain independently tappable.
          if (align.isLeft) {
            expect(globalCenter.dx, lessThan(sheetCenter.dx - 40));
          } else {
            expect(globalCenter.dx, greaterThan(sheetCenter.dx + 40));
          }

          await tester.tap(find.bySemanticsLabel(outerSheetLabel));
          await tester.tap(find.bySemanticsLabel('Global action'));
          await tester.pump();
          expect(sheetTapped, 1);
          expect(globalTapped, 1);
        }
      },
    );

    testWidgets('letterActions asserts when multiple letters overlap', (
      tester,
    ) async {
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedEnvelopeWidget(
            letters: [
              EnvelopeLetter(text: 'First'),
              EnvelopeLetter(text: 'Second'),
            ],
            letterActions: [SizedBox()],
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);

      // Single-letter list and non-overlapping spread are allowed.
      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedEnvelopeWidget(
            letters: [EnvelopeLetter(text: 'Only one')],
            letterActions: [SizedBox()],
          ),
        ),
      );
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        const Directionality(
          textDirection: TextDirection.ltr,
          child: AnimatedEnvelopeWidget(
            letterSpread: 1.0,
            letters: [
              EnvelopeLetter(text: 'First'),
              EnvelopeLetter(text: 'Second'),
            ],
            letterActions: [SizedBox()],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets(
      'per-sheet action config asserts when multiple letters overlap',
      (tester) async {
        await tester.pumpWidget(
          const Directionality(
            textDirection: TextDirection.ltr,
            child: AnimatedEnvelopeWidget(
              letters: [
                EnvelopeLetter(text: 'First', actions: [SizedBox()]),
                EnvelopeLetter(text: 'Second'),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isAssertionError);

        await tester.pumpWidget(
          const Directionality(
            textDirection: TextDirection.ltr,
            child: AnimatedEnvelopeWidget(
              letters: [
                EnvelopeLetter(
                  text: 'First',
                  actionBarAlignment: LetterActionBarAlignment.topLeft,
                ),
                EnvelopeLetter(text: 'Second'),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isAssertionError);

        // Single-sheet list with actions is allowed even with default spread.
        await tester.pumpWidget(
          const Directionality(
            textDirection: TextDirection.ltr,
            child: AnimatedEnvelopeWidget(
              letters: [
                EnvelopeLetter(text: 'Only one', actions: [SizedBox()]),
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'multi-page open/close animation with topRight and per-sheet action bars has no layer errors',
      (tester) async {
        final controller = AnimatedEnvelopeController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 600),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) => Center(
                    child: AnimatedEnvelopeWidget(
                      controller: controller,
                      width: 260,
                      height: 155,
                      fullLetterHeight: 390,
                      letterSpread: 1.28,
                      letterActionBarAlignment:
                          LetterActionBarAlignment.topRight,
                      letterActions: [
                        LetterActionButton(
                          icon: const IconData(
                            0xe5cd,
                            fontFamily: 'MaterialIcons',
                          ),
                          semanticLabel: 'Close',
                          onPressed: controller.close,
                        ),
                      ],
                      letters: [
                        EnvelopeLetter(
                          text: 'Page 1',
                          actionBarAlignment:
                              LetterActionBarAlignment.bottomRight,
                          actions: [
                            LetterActionButton(
                              icon: const IconData(
                                0xe838,
                                fontFamily: 'MaterialIcons',
                              ),
                              semanticLabel: 'Page 1 action',
                              onPressed: () {},
                            ),
                          ],
                        ),
                        EnvelopeLetter(
                          text: 'Page 2',
                          actionBarAlignment: LetterActionBarAlignment.topRight,
                          actions: [
                            LetterActionButton(
                              icon: const IconData(
                                0xe838,
                                fontFamily: 'MaterialIcons',
                              ),
                              semanticLabel: 'Page 2 action',
                              onPressed: () {},
                            ),
                          ],
                        ),
                        const EnvelopeLetter(text: 'Page 3'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

        controller.open();
        // Step frame-by-frame across the entire open animation so every
        // insideLetters -> outLetters transition is painted.
        for (var i = 0; i < 45; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pumpAndSettle();

        expect(find.bySemanticsLabel('Close'), findsOneWidget);
        expect(find.bySemanticsLabel('Page 1 action'), findsOneWidget);
        expect(find.bySemanticsLabel('Page 2 action'), findsOneWidget);

        controller.close();
        for (var i = 0; i < 45; i++) {
          await tester.pump(const Duration(milliseconds: 20));
        }
        await tester.pumpAndSettle();
        expect(find.byType(LetterActionButton), findsNothing);
      },
    );

    testWidgets('letter remains visible until top flap finishes closing', (
      tester,
    ) async {
      final controller = AnimatedEnvelopeController(
        vsync: const TestVSync(),
        duration: const Duration(milliseconds: 200),
      );
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: AnimatedEnvelopeWidget(
              controller: controller,
              letterText: 'Inside letter',
            ),
          ),
        ),
      );

      bool isLetterVisible() => tester
          .widget<Visibility>(
            find.ancestor(
              of: find.byType(LetterWidget, skipOffstage: false),
              matching: find.byType(Visibility, skipOffstage: false),
            ),
          )
          .visible;

      // Fully closed: letter hidden.
      controller.value = 0.0;
      await tester.pump();
      expect(isLetterVisible(), isFalse);

      // Flap still open / closing (0.17..0.33): letter stays visible inside.
      controller.value = 0.25;
      await tester.pump();
      expect(isLetterVisible(), isTrue);

      // Flap finished closing (<= 0.17): letter hidden again.
      controller.value = 0.15;
      await tester.pump();
      expect(isLetterVisible(), isFalse);
    });

    for (final corner in LetterActionBarAlignment.values) {
      testWidgets('letterActions bar animates and responds at $corner', (
        tester,
      ) async {
        final controller = AnimatedEnvelopeController(
          vsync: const TestVSync(),
          duration: const Duration(milliseconds: 200),
        );
        addTearDown(controller.dispose);

        var starTapped = 0;

        await tester.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: Overlay(
              initialEntries: [
                OverlayEntry(
                  builder: (context) => Center(
                    child: AnimatedEnvelopeWidget(
                      controller: controller,
                      width: 320,
                      height: 180,
                      fullLetterHeight: 380,
                      letterActionBarAlignment: corner,
                      letterActions: [
                        LetterActionButton(
                          icon: const IconData(
                            0xe5cd,
                            fontFamily: 'MaterialIcons',
                          ),
                          semanticLabel: 'Close',
                          onPressed: controller.close,
                        ),
                        LetterActionButton(
                          icon: const IconData(
                            0xe838,
                            fontFamily: 'MaterialIcons',
                          ),
                          semanticLabel: 'Star',
                          onPressed: () => starTapped++,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        expect(find.byType(LetterActionButton), findsNothing);

        controller.open();
        await tester.pumpAndSettle();

        expect(find.byType(LetterActionButton), findsNWidgets(2));

        await tester.tap(find.bySemanticsLabel('Star'));
        await tester.pump();
        expect(starTapped, 1);

        await tester.tap(find.bySemanticsLabel('Close'));
        await tester.pumpAndSettle();

        expect(controller.isClosed, isTrue);
        expect(find.byType(LetterActionButton), findsNothing);
      });
    }
  });
}
