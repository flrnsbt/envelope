import 'package:envelope/envelope.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdfrx/pdfrx.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Envelope package demo',
      themeMode: ThemeMode.light,
      theme: ThemeData.light(),
      home: const GalleryPage(),
    );
  }
}

class GalleryPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Envelope demos')),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 24),
        children: [
          const _DemoSection(
            title: '1. Default — tap to open/close',
            child: AnimatedEnvelopeWidget(),
          ),
          const _DemoSection(
            title: '2. Text on envelope + styled letter',
            child: AnimatedEnvelopeWidget(
              envelopeText: 'To: Anna\n123 Harbor Street',
              envelopeTextStyle: TextStyle(
                fontSize: 17,
                fontStyle: FontStyle.italic,
                color: Color(0xFF5A4A33),
              ),
              letterText:
                  'Dear Anna,\n\n'
                  'This envelope is addressed to you, and this letter '
                  'has a custom ink style — notice the deeper blue '
                  'and slightly larger serif lettering.\n\n'
                  'Everything else works exactly the same.\n\n'
                  'With love,\nYour friend',
              letterTextStyle: TextStyle(
                fontSize: 19,
                height: 1.6,
                color: Color(0xFF1F3A6E),
              ),
            ),
          ),
          const _DemoSection(
            title: '3. PDF letter — close button shown only when opened',
            child: _PdfLetterDemo(),
          ),
          const _DemoSection(
            title: '4. Kraft envelope + blue stationery',
            child: AnimatedEnvelopeWidget(
              envelopeUISettings: EnvelopeUiSettings(
                color: Color(0xFFC8A878),
                secondaryColor: Color(0xFFB08D5A),
                borderColor: Color(0xFF8A6B42),
                innerBorderColor: Color(0xFFD9BE96),
              ),
              letterUiSettings: LetterUiSettings(
                color: Color(0xFFEAF2FF),
                secondaryColor: Color(0xFFD4E2FB),
                ruledLineColor: Color(0xFFB9CDEC),
                borderColor: Color(0xFF9DB8DE),
                innerBorderColor: Color(0xFFC9D8F2),
              ),
              letterText:
                  'Custom color scheme: a kraft paper envelope holding '
                  'blue-lined stationery.\n\n'
                  'All the painters share the same UI settings objects, '
                  'so styling stays consistent across every layer.',
            ),
          ),
          const _DemoSection(
            title: '5. Compact size',
            child: AnimatedEnvelopeWidget(
              width: 340,
              height: 200,
              fullLetterHeight: 480,
              waxSealSize: 48,
              envelopeText: 'Small but mighty',
              letterText: 'A smaller envelope with a shorter letter.',
            ),
          ),
          _DemoSection(
            title: 'Letter paper sizes — compact, portrait, and tall sheets',
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _LetterPaperExample(
                    label: 'Compact',
                    width: 240,
                    height: 140,
                    fullLetterHeight: 340,
                  ),
                  _LetterPaperExample(
                    label: 'Portrait',
                    width: 280,
                    height: 160,
                    fullLetterHeight: 396,
                  ),
                  _LetterPaperExample(
                    label: 'Tall',
                    width: 280,
                    height: 160,
                    fullLetterHeight: 520,
                  ),
                ],
              ),
            ),
          ),
          _DemoSection(
            title: '6. Static envelope — closed / opened',
            child: Padding(
              padding: const EdgeInsets.only(top: 100),
              child: Wrap(
                spacing: 24,
                runSpacing: 120,
                alignment: WrapAlignment.center,
                children: [
                  EnvelopeWidget.closed(
                    width: 340,
                    height: 190,
                    waxSealSize: 48,
                  ),
                  EnvelopeWidget.opened(
                    width: 340,
                    height: 190,
                    waxSealSize: 48,
                  ),
                ],
              ),
            ),
          ),
          const _DemoSection(
            title: '7. Programmatic control — gestures disabled',
            child: _ControlledDemo(),
          ),
          const _DemoSection(
            title: '8. Rich text & typography on envelope + letter',
            child: AnimatedEnvelopeWidget(
              envelopeTextStyle: TextStyle(
                fontSize: 16,
                letterSpacing: 0.4,
                color: Color(0xFF4A3B2B),
              ),
              envelopeRichText: TextSpan(
                children: [
                  TextSpan(
                    text: 'INVITATION\n',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.4,
                      color: Color(0xFF9E1B1B),
                    ),
                  ),
                  TextSpan(
                    text: 'Elena Vance',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
                  ),
                  TextSpan(
                    text: '  •  Table 4',
                    style: TextStyle(
                      fontStyle: FontStyle.italic,
                      color: Color(0xFF7A6852),
                    ),
                  ),
                ],
              ),
              letterRichText: TextSpan(
                style: TextStyle(fontSize: 18, height: 1.55),
                children: [
                  TextSpan(
                    text: 'Save the Date\n\n',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9E1B1B),
                    ),
                  ),
                  TextSpan(text: 'You are warmly invited to the '),
                  TextSpan(
                    text: 'Winter Solstice Gala',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                  TextSpan(
                    text:
                        ' on December 21st at 7:00 PM.\n\n'
                        'Dress code: ',
                  ),
                  TextSpan(
                    text: 'Black Tie Optional',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ),
          const _DemoSection(
            title: '9. Custom seal-to-text spacing & navy wax seal',
            child: AnimatedEnvelopeWidget(
              waxSealPainter: DefaultWaxSealPainter(
                baseColor: Color(0xFF1F3A6E),
                highlightColor: Color(0xFF4C6EB0),
                shadowColor: Color(0xFF0E1D3B),
              ),
              envelopeTextSealSpacing: 32,
              envelopeText: 'Extra breathing room below the seal',
              envelopeTextStyle: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.3,
              ),
              letterText:
                  'Notice how `envelopeTextSealSpacing` gives extra space '
                  'between the wax seal and the address block.',
            ),
          ),
          const _DemoSection(
            title: '10. Outer corner vertical action bar (animated)',
            child: _ActionBarDemo(),
          ),
          const _DemoSection(
            title: '11. Fixed layout footprint (expandLayoutOnOpen: false)',
            child: AnimatedEnvelopeWidget(
              expandLayoutOnOpen: false,
              envelopeText: 'Opens without shifting surrounding layout',
              letterText:
                  'When `expandLayoutOnOpen` is false, the envelope stays '
                  'fixed in place while the letter overflows smoothly.',
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoSection extends StatelessWidget {
  const new({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      child: Column(
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          child,
          const SizedBox(height: 24),
          const Divider(),
        ],
      ),
    );
  }
}

class _LetterPaperExample extends StatelessWidget {
  const _LetterPaperExample({
    required this.label,
    required this.width,
    required this.height,
    required this.fullLetterHeight,
  });

  final String label;
  final double width;
  final double height;
  final double fullLetterHeight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 16),
      child: SizedBox(
        width: width,
        child: Column(
          children: [
            Text(
              '$label — ${width.toInt()} × ${fullLetterHeight.toInt()} logical px',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            AnimatedEnvelopeWidget(
              width: width,
              height: height,
              fullLetterHeight: fullLetterHeight,
              waxSealSize: width * 0.14,
              letterText: '$label sheet',
            ),
          ],
        ),
      ),
    );
  }
}

/// Demo 3: PDF content inside the letter, listening to controller status
/// so the Close button only appears once the envelope is fully open.
class _PdfLetterDemo extends StatefulWidget {
  const new();

  @override
  State<_PdfLetterDemo> createState() => _PdfLetterDemoState();
}

class _PdfLetterDemoState extends State<_PdfLetterDemo>
    with SingleTickerProviderStateMixin {
  late final AnimatedEnvelopeController _controller;
  bool _isOpened = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimatedEnvelopeController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    )..addStatusListener(_handleStatusChanged);
  }

  void _handleStatusChanged(AnimationStatus status) {
    final opened = status == AnimationStatus.completed;
    if (opened != _isOpened && mounted) {
      setState(() => _isOpened = opened);
    }
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleStatusChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedEnvelopeWidget(
          controller: _controller,
          letterContent: PdfViewer.asset('assets/sample_letter.pdf'),
        ),
        if (_isOpened) ...[
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: _controller.close,
            child: const Text('Close'),
          ),
        ],
      ],
    );
  }
}

/// Demo 7: the animation is driven by an externally owned
/// [AnimatedEnvelopeController] — taps do nothing
/// (`enableGestures: false`), buttons control the state instead.
class _ControlledDemo extends StatefulWidget {
  const new();

  @override
  State<_ControlledDemo> createState() => _ControlledDemoState();
}

class _ControlledDemoState extends State<_ControlledDemo>
    with SingleTickerProviderStateMixin {
  late final AnimatedEnvelopeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimatedEnvelopeController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedEnvelopeWidget(
          controller: _controller,
          enableGestures: false,
          letterText: 'This letter is controlled by buttons, not taps.',
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: _controller.open,
              child: const Text('Open'),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: _controller.close,
              child: const Text('Close'),
            ),
          ],
        ),
      ],
    );
  }
}

/// Demo 10: vertical action bar on an outer corner of the opened letter,
/// with animated icon buttons and a corner switcher.
class _ActionBarDemo extends StatefulWidget {
  const new();

  @override
  State<_ActionBarDemo> createState() => _ActionBarDemoState();
}

class _ActionBarDemoState extends State<_ActionBarDemo>
    with SingleTickerProviderStateMixin {
  late final AnimatedEnvelopeController _controller;
  LetterActionBarAlignment _alignment = LetterActionBarAlignment.topRight;
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimatedEnvelopeController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showNotice(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: LetterActionBarAlignment.values.map((corner) {
            return ChoiceChip(
              label: Text(corner.name),
              selected: _alignment == corner,
              onSelected: (_) => setState(() => _alignment = corner),
            );
          }).toList(),
        ),
        const SizedBox(height: 16),
        AnimatedEnvelopeWidget(
          controller: _controller,
          letterActionBarAlignment: _alignment,
          envelopeText: 'Open for outer-corner actions',
          letterText:
              'When the letter finishes unfolding, the vertical action bar '
              'animates in on the chosen outer corner.\n\n'
              'Try switching corners above or tapping the close, favorite, '
              'and share buttons.',
          letterActions: [
            LetterActionButton(
              icon: Icons.close,
              semanticLabel: 'Close letter',
              onPressed: _controller.close,
            ),
            LetterActionButton(
              icon: _isFavorite ? Icons.favorite : Icons.favorite_border,
              iconColor: _isFavorite
                  ? const Color(0xFF9E1B1B)
                  : const Color(0xFF3B3128),
              semanticLabel: 'Favorite letter',
              onPressed: () => setState(() => _isFavorite = !_isFavorite),
            ),
            LetterActionButton(
              icon: Icons.share_outlined,
              semanticLabel: 'Share letter',
              onPressed: () => _showNotice('Share action tapped'),
            ),
          ],
        ),
      ],
    );
  }
}
