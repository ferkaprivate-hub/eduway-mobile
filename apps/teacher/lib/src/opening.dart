import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'widgets.dart';

// The opening, option D "Shine" (board/designs/opening-animation-options.html):
// the logo rises in, a light sweeps across it, then it hands over to the first
// screen. The native launch screens (android/app/src/main/res, ios/Runner) are
// the theme's background with no logo, which is this opening's first frame;
// change their colours with the theme.

/// The logo's size while it opens, and where: the middle of the screen.
const _logoSize = 96.0;

/// Opacity 0 → 1, 6 % of the logo's size up, scale 0.94 → 1.
const _rise = Duration(milliseconds: 500);
const _riseCurve = Cubic(.2, .7, .3, 1);

/// Starts as the rise ends.
const _shine = Duration(milliseconds: 600);
const _shineCurve = Cubic(.4, 0, .2, 1);

const _handOff = Duration(milliseconds: 450);

/// With "reduce motion" on: no rise, no shine, no glide; only this fade in and out.
const _reducedFade = Duration(milliseconds: 200);

/// Still waiting for the session check after this: a small spinner under the logo.
const _slowAfter = Duration(seconds: 2);

/// How far the first screen slides up as it fades in.
const _screenRise = 12.0;

/// Plays the opening over [child], the app's first screen, while the session
/// kept from last time is being checked.
///
/// It never makes opening slower: the check runs meanwhile. When it answers
/// first, the rise and shine finish (1.1 s) and then hand over; when it is
/// slower, the finished logo waits for it. Then the logo glides into the place
/// of the first screen's own logo (marked with [OpeningLogoTarget], as on
/// sign-in) while the rest of that screen fades in; a screen without one fades
/// in as the logo fades out.
///
/// It plays once, when the app starts. After that [child] is shown as it is,
/// so signing out or coming back to the app does not play it again.
class Opening extends StatefulWidget {
  const Opening({super.key, required this.ready, required this.child});

  /// Whether [child] is the screen to hand over to: the session check answered.
  final bool ready;

  final Widget child;

  /// The opening's own logo, for tests.
  @visibleForTesting
  static const logoKey = ValueKey('opening.logo');

  @override
  State<Opening> createState() => _OpeningState();
}

enum _Exit {
  /// The logo lands on the first screen's own logo.
  glide,

  /// The logo fades out (and, with motion, grows a little) as the screen fades in.
  fade,
}

class _OpeningState extends State<Opening> with TickerProviderStateMixin {
  // `preserve`: with reduce motion on, Flutter would otherwise cut every
  // duration to a twentieth, and the 200 ms fade would be a blink.
  late final _intro = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve)
    ..addStatusListener(_introStatus);
  late final _handOver = AnimationController(vsync: this, animationBehavior: AnimationBehavior.preserve)
    ..addStatusListener(_handOverStatus);
  final _screen = GlobalKey();
  final _targets = <_OpeningLogoTargetState>{};
  Timer? _slowTimer;

  bool _begun = false;
  bool _reduced = false;
  bool _introDone = false;
  bool _screenLaidOut = false;
  bool _slow = false;
  _Exit? _exit;
  Rect? _landing;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    if (widget.ready) {
      _whenScreenLaidOut();
    } else {
      _slowTimer = Timer(_slowAfter, () {
        if (mounted && !widget.ready) setState(() => _slow = true);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_begun) return;
    _begun = true;
    _reduced = MediaQuery.disableAnimationsOf(context);
    _intro.duration = _reduced ? _reducedFade : _rise + _shine;
    _handOver.duration = _reduced ? _reducedFade : _handOff;
    // With reduce motion the screen may come as soon as it is known.
    _introDone = _reduced;
    _intro.forward();
  }

  @override
  void didUpdateWidget(Opening oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.ready && !oldWidget.ready) _whenScreenLaidOut();
  }

  @override
  void dispose() {
    _slowTimer?.cancel();
    _intro.dispose();
    _handOver.dispose();
    super.dispose();
  }

  /// The first screen is built this frame: where its logo is is known after it.
  void _whenScreenLaidOut() {
    _slowTimer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _screenLaidOut = true;
      _maybeHandOver();
    });
  }

  void _introStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _introDone = true;
    _maybeHandOver();
  }

  void _handOverStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) setState(() => _done = true);
  }

  void _maybeHandOver() {
    if (!mounted || _exit != null || !_introDone || !_screenLaidOut || !widget.ready) return;
    _landing = _reduced ? null : _landingRect();
    setState(() => _exit = _landing == null ? _Exit.fade : _Exit.glide);
    _handOver.forward();
  }

  /// Where the first screen's own logo is, from its last layout: it can still
  /// move during the glide (the saved language arriving, a rotation).
  Rect? _landingRect() {
    final screen = _screen.currentContext?.findRenderObject();
    if (screen is! RenderBox || !screen.attached || !screen.hasSize) return null;
    for (final target in _targets) {
      final box = target.context.findRenderObject();
      if (box is RenderBox && box.attached && box.hasSize) {
        return box.localToGlobal(Offset.zero, ancestor: screen) & box.size;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final screen = _OpeningScope(
      opening: this,
      hideTarget: !_done && _exit == _Exit.glide,
      child: KeyedSubtree(key: _screen, child: widget.child),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        // The launch screen's colour, until the first screen is fully in.
        Positioned.fill(
          child: _done ? const SizedBox.shrink() : ColoredBox(color: Theme.of(context).scaffoldBackgroundColor),
        ),
        AnimatedBuilder(
          animation: _handOver,
          child: screen,
          builder: (context, screen) {
            final shown = _screenShown(_handOver.value);
            return Opacity(
              opacity: shown,
              child: Transform.translate(offset: Offset(0, _reduced ? 0 : _screenRise * (1 - shown)), child: screen),
            );
          },
        ),
        if (!_done)
          Positioned.fill(
            // Nothing below is tapped before it can be seen.
            child: AbsorbPointer(
              child: LayoutBuilder(
                builder: (context, constraints) => AnimatedBuilder(
                  animation: Listenable.merge([_intro, _handOver]),
                  builder: (context, _) => _logo(context, constraints.biggest),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// How much of the first screen shows, at [t] of the hand-over.
  double _screenShown(double t) {
    if (_reduced) return t;
    final start = _exit == _Exit.glide ? .25 : .2;
    return Curves.easeOut.transform(((t - start) / (1 - start)).clamp(0.0, 1.0));
  }

  Widget _logo(BuildContext context, Size area) {
    final start = Rect.fromCenter(center: area.center(Offset.zero), width: _logoSize, height: _logoSize);
    final t = _handOver.value;
    var rect = start;
    var opacity = 1.0;
    var lift = 0.0;
    var scale = 1.0;
    var shine = 0.0;

    if (_reduced) {
      opacity = Curves.easeOut.transform(_intro.value) * (1 - t);
    } else {
      final ms = _intro.value * (_rise + _shine).inMilliseconds;
      final rise = _riseCurve.transform((ms / _rise.inMilliseconds).clamp(0.0, 1.0));
      opacity = rise;
      lift = .06 * _logoSize * (1 - rise);
      scale = .94 + .06 * rise;
      shine = _shineCurve.transform(((ms - _rise.inMilliseconds) / _shine.inMilliseconds).clamp(0.0, 1.0));
      if (_exit == _Exit.glide) {
        _landing = _landingRect() ?? _landing;
        rect = Rect.lerp(start, _landing ?? start, Curves.fastOutSlowIn.transform(t))!;
      } else if (_exit == _Exit.fade) {
        final out = Curves.easeOut.transform((t / .6).clamp(0.0, 1.0));
        opacity *= 1 - out;
        scale *= 1 + .08 * out;
      }
    }

    final dark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Positioned.fromRect(
          rect: rect,
          child: Transform.translate(
            offset: Offset(0, lift),
            child: Transform.scale(
              scale: scale,
              child: Opacity(
                opacity: opacity,
                child: LogoShine(
                  progress: shine,
                  opacity: dark ? .35 : .6,
                  child: BrandLogo(key: Opening.logoKey, size: rect.width),
                ),
              ),
            ),
          ),
        ),
        if (_slow)
          Positioned(
            left: start.center.dx - 10,
            top: start.bottom + 32,
            width: 20,
            height: 20,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 300),
              builder: (context, shown, spinner) => Opacity(
                opacity: shown * (1 - (t / .25).clamp(0.0, 1.0)),
                child: spinner,
              ),
              child: const CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );
  }
}

/// Marks the logo the opening lands on: the first screen's own (sign-in's).
/// While the opening's logo glides to it, this one is hidden; elsewhere, and
/// after the opening, it is just [child].
class OpeningLogoTarget extends StatefulWidget {
  const OpeningLogoTarget({super.key, required this.child});

  final Widget child;

  @override
  State<OpeningLogoTarget> createState() => _OpeningLogoTargetState();
}

class _OpeningLogoTargetState extends State<OpeningLogoTarget> {
  _OpeningState? _opening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final opening = context.dependOnInheritedWidgetOfExactType<_OpeningScope>()?.opening;
    if (opening == _opening) return;
    _opening?._targets.remove(this);
    _opening = opening?.._targets.add(this);
  }

  @override
  void dispose() {
    _opening?._targets.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hidden = context.dependOnInheritedWidgetOfExactType<_OpeningScope>()?.hideTarget ?? false;
    return Opacity(opacity: hidden ? 0 : 1, child: widget.child);
  }
}

class _OpeningScope extends InheritedWidget {
  const _OpeningScope({required this.opening, required this.hideTarget, required super.child});

  final _OpeningState opening;
  final bool hideTarget;

  @override
  bool updateShouldNotify(_OpeningScope oldWidget) => opening != oldWidget.opening || hideTarget != oldWidget.hideTarget;
}

/// A band of light across [child], kept to the child's own shape (its alpha),
/// not its box. As in the design: 44 of the logo's 256 units wide, tilted 20°,
/// crossing from 130 units left of the logo to 340 units right.
class LogoShine extends SingleChildRenderObjectWidget {
  const LogoShine({super.key, required this.progress, required this.opacity, super.child});

  /// From 0 (not yet on the logo) to 1 (gone past it). At either end nothing
  /// extra is drawn: no layer, the child exactly as it is.
  final double progress;

  /// Of the white band.
  final double opacity;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderLogoShine(progress, opacity);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) => (renderObject as _RenderLogoShine)
    ..progress = progress
    ..opacity = opacity;
}

class _RenderLogoShine extends RenderProxyBox {
  _RenderLogoShine(this._progress, this._opacity);

  static final _across = Offset(math.cos(20 * math.pi / 180), math.sin(20 * math.pi / 180));

  double _progress;
  set progress(double value) {
    if (value == _progress) return;
    final wasActive = _active;
    _progress = value;
    if (wasActive != _active) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  double _opacity;
  set opacity(double value) {
    if (value == _opacity) return;
    final wasActive = _active;
    _opacity = value;
    if (wasActive != _active) markNeedsCompositingBitsUpdate();
    markNeedsPaint();
  }

  bool get _active => _progress > 0 && _progress < 1 && _opacity > 0;

  @override
  bool get alwaysNeedsCompositing => child != null && _active;

  @override
  ShaderMaskLayer? get layer => super.layer as ShaderMaskLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || !_active) {
      layer = null;
      super.paint(context, offset);
      return;
    }
    layer ??= ShaderMaskLayer();
    layer!
      ..shader = _band(size)
      ..maskRect = offset & size
      // The band only where the logo is, over it.
      ..blendMode = BlendMode.srcATop;
    context.pushLayer(layer!, super.paint, offset);
  }

  Shader _band(Size size) {
    final unit = size.width / 256;
    final centre = Offset((22 + ui.lerpDouble(-130, 340, _progress)!) * unit, size.height / 2);
    final halfWidth = _across * (22 * unit);
    final light = Colors.white.withValues(alpha: _opacity);
    final clear = Colors.white.withValues(alpha: 0);
    return ui.Gradient.linear(centre - halfWidth, centre + halfWidth, [clear, light, light, clear], const [0, .06, .94, 1]);
  }
}
