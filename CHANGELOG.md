## 0.0.1

* Initial release.
* `AnimatedEnvelopeWidget` with a full open/close animation: the wax seal lifts
  away, the flap opens, and the letter rises and unfolds.
* `AnimatedEnvelopeWidget.letters` accepts multiple `EnvelopeLetter` papers
  inside one envelope; they are revealed one after another and finish
  spread out side by side. Each letter can override the paper settings,
  text, content, unfolded height, and per-sheet `actions`.
* Optional tap-to-open / tap-the-letter-to-close gestures, or programmatic
  animation via `AnimatedEnvelopeController`.
* Envelope address text and letter text with `TextStyle`, alignment, and rich
  text (`InlineSpan`) support; a custom widget can be shown as the unfolded
  letter content.
* `EnvelopeUiSettings` and `LetterUiSettings` for configuring paper colors,
  borders, corners, shadows, ruled lines, and fold creases.
* Optional stationery-style action buttons (`LetterActionBar`) and a
  replaceable wax seal painter (`WaxSealPainter`).
* Static widgets (`EnvelopeWidget`, `EnvelopeFrontWidget`, `EnvelopeBackWidget`,
  `EnvelopeFlapWidget`, `WaxSealWidget`, `LetterWidget`) for custom layered
  layouts.
