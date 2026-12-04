# envelope

`envelope` is a Flutter package for drawing paper envelopes, wax seals, and
letters with Flutter widgets and custom painters. Use `AnimatedEnvelopeWidget`
for an interactive envelope that opens to reveal a letter, or use the static
widgets to build your own layered composition.

**[Live demo](https://flrnsbt.github.io/envelope/)** — try the example app in
your browser (WASM build hosted on GitHub Pages).

## Features

- Animated opening and closing sequence: the wax seal lifts away, the flap
  opens, and the letter rises and unfolds.
- Optional tap-to-open and tap-the-letter-to-close gestures, or programmatic
  animation through `AnimatedEnvelopeController`.
- Envelope address text and letter text, with `TextStyle`, alignment, and rich
  text (`InlineSpan`) options.
- A custom widget can be displayed as the fully unfolded letter content, for
  example a document viewer or a form, with optional content margins.
- A custom widget can be layered over the envelope front, and letter gestures
  can be extended with a wrapper such as `InteractiveViewer`.
- Configurable paper colors, borders, corners, shadows, ruled lines, and fold
  crease through `EnvelopeUiSettings` and `LetterUiSettings`.
- Optional stationery-style action buttons around the opened letter and a
  replaceable wax-seal painter.
- Multiple papers inside one envelope (`letters` / `EnvelopeLetter`), revealed
  sequentially and spread out side by side with configurable `letterSpread`.
- Static closed/open envelope and folded/unfolded letter widgets for custom
  layouts.

## Requirements

The package requires Dart SDK `^3.14.0` and Flutter `>=1.17.0` as declared in
`pubspec.yaml`. Its only runtime dependency is Flutter.

## Installation

When the package is available from pub.dev, add it to a Flutter project with:

```shell
flutter pub add envelope
```

For local development, add a path dependency to the package instead:

```yaml
dependencies:
  envelope:
    path: ../envelope
```

Then import the public library:

```dart
import 'package:envelope/envelope.dart';
```

## Quick start

Place `AnimatedEnvelopeWidget` in your widget tree. It starts closed; tap the
envelope to open it and tap the revealed letter to close it again.

```dart
import 'package:envelope/envelope.dart';
import 'package:flutter/material.dart';

class LetterCard extends StatelessWidget {
  const LetterCard({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: AnimatedEnvelopeWidget(
        envelopeText: 'To: Alex Morgan',
        letterText: 'Hello, Alex!\n\nYour message goes here.',
      ),
    );
  }
}
```

The widget defaults to an envelope size of `500 × 280`, an unfolded letter
height of `707`, and a wax seal size of `70` logical pixels. Adjust these values
to fit your layout.

### Different letter paper sizes

Set `width` to choose the shared envelope and letter width, `height` for the
envelope and folded sheet height, and `fullLetterHeight` for the unfolded
sheet height. These values are Flutter logical pixels; the package does not
provide fixed A4 or US Letter presets. The following example compares a
compact sheet, a portrait sheet, and a taller sheet with the same envelope
width:

```dart
import 'package:envelope/envelope.dart';
import 'package:flutter/widgets.dart';

Widget buildLetterPaperSizes() => SingleChildScrollView(
  scrollDirection: Axis.horizontal,
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AnimatedEnvelopeWidget(
        width: 240,
        height: 140,
        fullLetterHeight: 340,
        waxSealSize: 34,
        letterText: 'Compact sheet',
      ),
      const SizedBox(width: 16),
      AnimatedEnvelopeWidget(
        width: 280,
        height: 160,
        fullLetterHeight: 396,
        waxSealSize: 40,
        letterText: 'Portrait sheet',
      ),
      const SizedBox(width: 16),
      AnimatedEnvelopeWidget(
        width: 280,
        height: 160,
        fullLetterHeight: 520,
        waxSealSize: 40,
        letterText: 'Taller sheet',
      ),
    ],
  ),
);
```

For a static unfolded sheet, `LetterWidget.unfolded` accepts the same `width`
and `fullHeight` dimensions directly. Choose the height that suits your
content and available layout space; it is not automatically inferred from the
text.

## Usage

### Static envelope

`EnvelopeWidget.closed` and `EnvelopeWidget.opened` create a static envelope
with the flap and seal in the corresponding state. They accept the same address
text and styling options as `EnvelopeWidget`; use `drawTopFlap` and
`drawWaxSeal` to omit either feature.

```dart
import 'package:envelope/envelope.dart';
import 'package:flutter/widgets.dart';

Widget buildStaticEnvelopes() {
  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      EnvelopeWidget.closed(text: 'Still sealed'),
      const SizedBox(width: 24),
      EnvelopeWidget.opened(text: 'Already opened'),
    ],
  );
}
```

For a custom animation or composition, use `EnvelopeBackWidget`,
`EnvelopeFrontWidget`, `EnvelopeFlapWidget`, `WaxSealWidget`, and `LetterWidget`
as separate layers. `LetterWidget.folded` and `LetterWidget.unfolded` are
convenience constructors for the two static letter states. `EnvelopeFrontWidget`
accepts a `content` widget to layer custom decoration or artwork over its
painted design.

### Rich text and custom letter content

Use `envelopeRichText` or `letterRichText` when different parts of the text
need different styles. Each rich-text option is exclusive with its matching
plain-text option. For non-text content, supply `letterContent`; it cannot be
combined with `letterText` or `letterRichText`.

For envelope text, `envelopeTextStyle` and `envelopeTextAlign` control its
typography and alignment. `envelopeTextOffset` sets a custom position;
`envelopeTextSealSpacing` controls the default gap below the seal when no
custom offset is provided. `envelopeTextMaxLines`, `envelopeTextOverflow`, and
`envelopeTextMaxWidth` constrain longer addresses.

```dart
import 'package:envelope/envelope.dart';
import 'package:flutter/widgets.dart';

Widget buildRichLetter() => AnimatedEnvelopeWidget(
  envelopeRichText: const TextSpan(
    children: [
      TextSpan(text: 'INVITATION\n'),
      TextSpan(
        text: 'Alex Morgan',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
    ],
  ),
  letterContent: const Center(
    child: Text('Any Flutter widget can go on the unfolded letter.'),
  ),
);
```

`letterContent` is constrained to the letter's full size and fades in as the
sheet finishes unfolding. While the sheet is folded, pointer events on this
content are ignored. Set `letterContentMargin` to inset the widget; the same
option is available per sheet as `EnvelopeLetter.contentMargin`. These margins
affect widget content, not text rendered by the painter.

### Multiple papers inside one envelope

Pass `letters` to put several sheets inside the same envelope. Each
`EnvelopeLetter` accepts its own `settings`, `text`/`richText`, `textStyle`,
`textAlign`, `content`, `contentMargin`, `fullHeight`, and per-sheet `actions`
(`actionBarAlignment`, `actionBarSpacing`, `actionSpacing`); unset fields
fall back to the widget-level defaults (`letterUiSettings`,
`fullLetterHeight`, `letterActionBarAlignment`, `letterActionBarSpacing`,
and `letterActionSpacing`). Widget-level `letterActions` anchors to the
outermost corner of the spread (leftmost sheet for `topLeft`/`bottomLeft`,
rightmost sheet for `topRight`/`bottomRight`).

```dart
Widget buildStackedEnvelope() => AnimatedEnvelopeWidget(
  envelopeText: 'Three sheets inside',
  letters: const [
    EnvelopeLetter(text: 'Cover note'),
    EnvelopeLetter(text: 'Second sheet', fullHeight: 560),
    EnvelopeLetter(richText: TextSpan(text: 'Third sheet')),
  ],
);
```

The papers are revealed one after another — each slides out and unfolds
before the next one starts — and finish spread out side by side at the
center so every sheet stays readable. `letterSpread` controls the spacing
between adjacent papers as a fraction of the letter width: `1.0` places
pages edge to edge, values below `1.0` overlap them, and values above `1.0`
leave clear gaps (the default is `0.55`). When `letters` is null or empty,
the single-letter parameters (`letterText`, `letterRichText`,
`letterContent`, …) are used instead.

Because Flutter only delivers pointer events inside a widget's layout
bounds, the opened layout grows to cover the whole spread so every paper
stays tappable. With `expandLayoutOnOpen: false` the widget keeps its fixed
footprint by design, so only the parts overlapping the envelope receive
gestures. When combining multiple papers with `letterActions` or per-sheet
`EnvelopeLetter.actions`, set `letterSpread` to at least `1.0` so papers do
not overlap the action bars.

### Styling

Pass settings objects to customize the paper, borders, and shadows. Both
settings classes have `copyWith` methods; pass `clearEnvelopeShadow: true` or
`clearShadow: true` to remove the corresponding shadow color.

```dart
import 'package:envelope/envelope.dart';
import 'package:flutter/widgets.dart';

Widget buildStyledEnvelope() => AnimatedEnvelopeWidget(
  envelopeUISettings: const EnvelopeUiSettings(
    color: Color(0xFFC8A878),
    secondaryColor: Color(0xFFB08D5A),
    borderColor: Color(0xFF8A6B42),
  ),
  letterUiSettings: const LetterUiSettings(
    color: Color(0xFFEAF2FF),
    ruledLineColor: Color(0xFFB9CDEC),
    padding: 24,
  ),
  drawRuledLines: true,
  drawFoldCrease: true,
  waxSealPainter: const DefaultWaxSealPainter(
    baseColor: Color(0xFF1F3A6E),
    highlightColor: Color(0xFF4C6EB0),
    shadowColor: Color(0xFF0E1D3B),
  ),
);
```

`EnvelopeUiSettings` controls the envelope's main and secondary paper colors,
borders, corner radius, and envelope shadow. `LetterUiSettings` controls the
letter's paper colors, ruled-line color, padding, line spacing, borders, corner
radius, and letter shadow. Their fields are final, and both settings objects
support value equality.

To provide a completely custom seal, extend `WaxSealPainter` and implement
`paint(Canvas canvas, Size size, double progress)` and
`shouldRepaint(oldDelegate)`. Pass an instance with `waxSealPainter`.

### Controller-driven animation

By default, the animated widget creates and disposes its own controller. To
drive the animation from other UI, create an `AnimatedEnvelopeController` in a
`State` with a `TickerProvider`, pass it to the widget, and dispose it from the
owning state. Disable gestures when the controller should be the only way to
change the animation.

```dart
import 'package:envelope/envelope.dart';
import 'package:flutter/material.dart';

class ControlledLetter extends StatefulWidget {
  const ControlledLetter({super.key});

  @override
  State<ControlledLetter> createState() => _ControlledLetterState();
}

class _ControlledLetterState extends State<ControlledLetter>
    with SingleTickerProviderStateMixin {
  late final AnimatedEnvelopeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimatedEnvelopeController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedEnvelopeWidget(
          controller: _controller,
          enableOpenGesture: false,
          enableCloseGesture: false,
          letterText: 'Opened by the buttons below.',
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: _controller.open, child: const Text('Open')),
            TextButton(onPressed: _controller.close, child: const Text('Close')),
          ],
        ),
      ],
    );
  }
}
```

The controller's `value` runs from `0.0` (sealed) to `1.0` (fully open).
`open()`, `close()`, and `toggle()` provide the common operations; `forward`,
`reverse`, `animateTo`, `stop`, and `reset` expose lower-level control. The
widget does not dispose a controller passed to it. The controller also exposes
its animation, status, and `isOpen` / `isClosed` state.

### Letter action buttons

Set `letterActions` to a list of widgets to show a vertical action bar as the
letter finishes opening. `LetterActionButton` is a ready-made circular icon
button; choose its corner with `letterActionBarAlignment`.

```dart
import 'package:envelope/envelope.dart';
import 'package:flutter/material.dart';

Widget buildLetterWithActions() => AnimatedEnvelopeWidget(
  letterText: 'A letter with actions.',
  letterActions: [
    LetterActionButton(
      icon: Icons.close,
      semanticLabel: 'Close letter',
      onPressed: () {},
    ),
  ],
  letterActionBarAlignment: LetterActionBarAlignment.topRight,
);
```

The available alignments are `topLeft`, `topRight`, `bottomLeft`, and
`bottomRight`. The action bar uses the nearest root overlay when one exists;
without an overlay, it is placed alongside the letter in the widget's stack.
Use `letterActionBarSpacing` and `letterActionSpacing` to adjust its gaps.

## Layout and animation options

`AnimatedEnvelopeWidget` has several options for adapting the opening effect to
an app's layout:

- `animationDuration` sets the duration of the full open or close sequence
  (default: 3800 milliseconds).
- `enableOpenGesture` enables tapping a closed envelope to open it (default:
  `true`); `enableCloseGesture` independently enables tapping a revealed letter
  to close it (default: `true`). The deprecated `enableGestures` option, when
  supplied, overrides both and retains the previous toggle-on-envelope behavior.
- `letterGestureBuilder` optionally wraps each letter widget to add custom
  interactions, for example `InteractiveViewer` for pinch-to-zoom.
- `enableScaleAnimations` controls the intro, hover, and letter scale effects
  (default: `true`).
- `moveLetterToCenter` moves the lifted letter to the center of the envelope
  area before it unfolds (default: `true`).
- `expandLayoutOnOpen` expands the widget's vertical layout bounds to
  `fullLetterHeight` as the letter emerges (default: `true`). Set it to `false`
  to keep the layout footprint at `width × height` and let the letter overflow.

When `expandLayoutOnOpen` is enabled, place the widget in a parent that can
accommodate the taller open state, such as a scrollable layout when necessary.

## Public API

Import `package:envelope/envelope.dart` to access the package's public API:

| Type | Purpose |
| --- | --- |
| `AnimatedEnvelopeWidget` | Animated envelope and letter composition. |
| `AnimatedEnvelopeController` | Programmatic animation control and status. |
| `EnvelopeLetter` | Per-sheet configuration for multi-paper envelopes (`AnimatedEnvelopeWidget.letters`). |
| `EnvelopeWidget` | Static envelope; includes `closed` and `opened` constructors. |
| `LetterWidget` | Letter painter widget; includes `folded` and `unfolded` constructors. |
| `EnvelopeBackWidget`, `EnvelopeFrontWidget`, `EnvelopeFlapWidget` | Individual envelope layers for custom compositions. |
| `WaxSealWidget`, `WaxSealPainter`, `DefaultWaxSealPainter` | Wax seal widget and painter interface/default implementation. |
| `EnvelopeUiSettings`, `LetterUiSettings` | Appearance settings for envelope and letter. |
| `LetterActionButton`, `LetterActionBarAlignment` | Optional action button and its corner alignment. |

## Example and tests

The `example/` directory contains a Flutter demo app with static and animated
envelopes, text and rich-text styling, custom letter content, controller
examples, and action buttons. From the package root, run the package tests with:

```shell
flutter test
```

## License

See [LICENSE](LICENSE).
