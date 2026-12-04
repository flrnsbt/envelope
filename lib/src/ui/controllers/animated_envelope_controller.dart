import 'package:flutter/widgets.dart';

/// Controller for [AnimatedEnvelopeWidget]'s opening sequence.
///
/// An envelope `value` of `0.0` is the sealed state and `1.0` is the
/// fully unfolded letter. This controller wraps an [AnimationController]
/// and exposes semantic helpers for the common open/close/toggle
/// operations while still allowing raw control through [animation],
/// [forward], [reverse], etc.
class AnimatedEnvelopeController implements Listenable {
  AnimatedEnvelopeController({
    required TickerProvider vsync,
    Duration duration = const Duration(milliseconds: 3800),
  }) : _controller = AnimationController(vsync: vsync, duration: duration);

  final AnimationController _controller;

  /// The underlying animation — listen to this for rebuilds
  /// (e.g. `AnimatedBuilder(animation: controller.animation, ...)`).
  Animation<double> get animation => _controller;

  /// Current animation value: `0.0` sealed → `1.0` fully open.
  double get value => _controller.value;
  set value(double v) => _controller.value = v;

  /// Current animation status.
  AnimationStatus get status => _controller.status;

  @override
  void addListener(VoidCallback listener) => _controller.addListener(listener);

  @override
  void removeListener(VoidCallback listener) =>
      _controller.removeListener(listener);

  /// Registers a callback invoked when the animation [status] changes.
  void addStatusListener(AnimationStatusListener listener) =>
      _controller.addStatusListener(listener);

  /// Removes a previously registered status listener.
  void removeStatusListener(AnimationStatusListener listener) =>
      _controller.removeStatusListener(listener);

  /// Duration of the full open/close sequence.
  Duration? get duration => _controller.duration;
  set duration(Duration? value) => _controller.duration = value;

  /// Plays the full opening sequence: seal breaks, flap opens, letter
  /// slides out and centers, then unfolds step by step.
  void open() => _controller.forward();

  /// Reverses the sequence back to the sealed envelope.
  void close() => _controller.reverse();

  /// Opens the envelope, or closes it if the opening already completed.
  void toggle() {
    if (_controller.status == AnimationStatus.completed) {
      close();
    } else {
      open();
    }
  }

  /// Whether the letter is fully revealed (unfold complete).
  bool get isOpen => value >= 1.0;

  /// Whether the envelope is back in its sealed state.
  bool get isClosed => value <= 0.0;

  /// Raw pass-throughs for advanced control.
  TickerFuture forward({double? from}) => _controller.forward(from: from);
  TickerFuture reverse({double? from}) => _controller.reverse(from: from);
  TickerFuture animateTo(
    double target, {
    Duration? duration,
    Curve curve = Curves.linear,
  }) => _controller.animateTo(target, duration: duration, curve: curve);
  void stop({bool canceled = true}) => _controller.stop(canceled: canceled);
  void reset() => _controller.reset();
  void dispose() => _controller.dispose();
}
