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
