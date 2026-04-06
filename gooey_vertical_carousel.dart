import 'dart:math' as math;
import 'package:flutter/material.dart';

/// A vertically-swipeable carousel with a gooey blob transition effect.
///
/// Inspired by the original gooey_carousel by davidsdearaujo (gskinner team),
/// rebuilt for Flutter 3+ / Dart 3 compatibility with vertical swipe support.
class GooeyVerticalCarousel extends StatefulWidget {
  const GooeyVerticalCarousel({
    super.key,
    required this.children,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeInOutCubic,
    this.blobColor,
    this.onPageChanged,
    this.controller,
  }) : assert(children.length > 0, 'Must supply at least one child');

  /// The pages to display.
  final List<Widget> children;

  /// Duration of the swipe animation.
  final Duration duration;

  /// Curve applied to the swipe animation.
  final Curve curve;

  /// Color of the gooey blob. Defaults to the background color of the
  /// incoming page (white if not specified).
  final Color? blobColor;

  /// Called whenever the visible page changes.
  final ValueChanged<int>? onPageChanged;

  /// Optional external controller.
  final GooeyCarouselController? controller;

  @override
  State<GooeyVerticalCarousel> createState() => _GooeyVerticalCarouselState();
}

class _GooeyVerticalCarouselState extends State<GooeyVerticalCarousel>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _animation;

  int _currentIndex = 0;
  int _nextIndex = 0;
  bool _isAnimating = false;

  // Drag tracking
  double _dragStart = 0;
  double _dragDelta = 0;
  static const double _dragThreshold = 60.0;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = CurvedAnimation(parent: _animController, curve: widget.curve);
    _animController.addStatusListener(_onAnimStatus);
    widget.controller?._attach(this);
  }

  @override
  void dispose() {
    _animController.removeStatusListener(_onAnimStatus);
    _animController.dispose();
    super.dispose();
  }

  void _onAnimStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      setState(() {
        _currentIndex = _nextIndex;
        _isAnimating = false;
        _dragDelta = 0;
      });
      _animController.reset();
      widget.onPageChanged?.call(_currentIndex);
    }
  }

  void _animateTo(int targetIndex) {
    if (_isAnimating) return;
    if (targetIndex < 0 || targetIndex >= widget.children.length) return;
    if (targetIndex == _currentIndex) return;

    setState(() {
      _nextIndex = targetIndex;
      _isAnimating = true;
    });
    _animController.forward(from: 0);
  }

  void _onVerticalDragStart(DragStartDetails d) {
    if (_isAnimating) return;
    _dragStart = d.localPosition.dy;
    _dragDelta = 0;
  }

  void _onVerticalDragUpdate(DragUpdateDetails d) {
    if (_isAnimating) return;
    setState(() => _dragDelta = d.localPosition.dy - _dragStart);
  }

  void _onVerticalDragEnd(DragEndDetails d) {
    if (_isAnimating) return;
    final velocity = d.primaryVelocity ?? 0;

    if (_dragDelta < -_dragThreshold || velocity < -300) {
      // Swiping up → go to next page
      _animateTo(_currentIndex + 1);
    } else if (_dragDelta > _dragThreshold || velocity > 300) {
      // Swiping down → go to previous page
      _animateTo(_currentIndex - 1);
    } else {
      setState(() => _dragDelta = 0);
    }
  }

  /// Snap back drag delta when not committed
  void _onVerticalDragCancel() => setState(() => _dragDelta = 0);

  bool get _goingDown => _nextIndex < _currentIndex;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragStart: _onVerticalDragStart,
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      onVerticalDragCancel: _onVerticalDragCancel,
      child: ClipRect(
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, _) {
            final progress = _isAnimating ? _animation.value : 0.0;
            return CustomPaint(
              painter: _GooeyBlobPainter(
                progress: progress,
                blobColor: widget.blobColor ?? Colors.white,
                goingDown: _goingDown,
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Current (base) page
                  widget.children[_currentIndex],

                  // Incoming page — revealed by the blob clipper
                  if (_isAnimating)
                    ClipPath(
                      clipper: _GooeyBlobClipper(
                        progress: progress,
                        goingDown: _goingDown,
                      ),
                      child: widget.children[_nextIndex],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Blob clipper — cuts out the expanding blob shape to reveal the next page
// ---------------------------------------------------------------------------

class _GooeyBlobClipper extends CustomClipper<Path> {
  const _GooeyBlobClipper({
    required this.progress,
    required this.goingDown,
  });

  final double progress;
  final bool goingDown;

  @override
  Path getClip(Size size) {
    return _buildBlobPath(size, progress, goingDown);
  }

  @override
  bool shouldReclip(_GooeyBlobClipper old) =>
      old.progress != progress || old.goingDown != goingDown;
}

// ---------------------------------------------------------------------------
// Blob painter — draws the gooey blob on top for color continuity
// ---------------------------------------------------------------------------

class _GooeyBlobPainter extends CustomPainter {
  const _GooeyBlobPainter({
    required this.progress,
    required this.blobColor,
    required this.goingDown,
  });

  final double progress;
  final Color blobColor;
  final bool goingDown;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.0 || progress >= 1.0) return;
    final paint = Paint()..color = blobColor;
    final path = _buildBlobPath(size, progress, goingDown);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_GooeyBlobPainter old) =>
      old.progress != progress || old.blobColor != blobColor;
}

// ---------------------------------------------------------------------------
// Shared blob path construction
// ---------------------------------------------------------------------------

/// Builds the gooey blob path that expands from one edge to fill the screen.
///
/// The blob originates from the top (when swiping up / going forward) or
/// from the bottom (when swiping down / going back).
Path _buildBlobPath(Size size, double progress, bool goingDown) {
  final w = size.width;
  final h = size.height;

  // The blob grows from t=0 to t=1
  // We use a slightly exaggerated ease so it feels organic:
  //   - leading edge advances linearly
  //   - trailing edge lags with a cubic ease
  final eased = Curves.easeInOutCubic.transform(progress);

  // Leading and trailing edges travel along the vertical axis
  final double leading;
  final double trailing;

  if (!goingDown) {
    // Swiping up: blob expands downward from the top
    leading = h * eased; // front of blob
    trailing = h * math.max(0.0, eased - _blobGap(progress)); // back of blob
  } else {
    // Swiping down: blob expands upward from the bottom
    leading = h - h * eased;
    trailing = h - h * math.max(0.0, eased - _blobGap(progress));
  }

  // Bulge in the middle of the blob (gooey effect)
  final bulge = _bulgeAmount(progress) * w * 0.35;

  final path = Path();

  if (!goingDown) {
    // Top-anchored blob going down
    path.moveTo(0, trailing);
    // Left control points
    path.cubicTo(
      -bulge, trailing + (leading - trailing) * 0.25,
      -bulge, trailing + (leading - trailing) * 0.75,
      0, leading,
    );
    path.lineTo(w, leading);
    // Right control points (mirror)
    path.cubicTo(
      w + bulge, trailing + (leading - trailing) * 0.75,
      w + bulge, trailing + (leading - trailing) * 0.25,
      w, trailing,
    );
  } else {
    // Bottom-anchored blob going up
    path.moveTo(0, trailing);
    path.cubicTo(
      -bulge, trailing - (trailing - leading) * 0.25,
      -bulge, trailing - (trailing - leading) * 0.75,
      0, leading,
    );
    path.lineTo(w, leading);
    path.cubicTo(
      w + bulge, trailing - (trailing - leading) * 0.75,
      w + bulge, trailing - (trailing - leading) * 0.25,
      w, trailing,
    );
  }

  path.close();
  return path;
}

/// The gap (in normalised units) between the leading and trailing edge.
/// Creates the stretched blob feel.
double _blobGap(double t) {
  // Bell-curve shaped gap: small at start & end, max in the middle
  const peak = 0.28;
  return peak * math.sin(math.pi * t);
}

/// How much the sides of the blob bulge outward.
double _bulgeAmount(double t) {
  return math.sin(math.pi * t);
}

// ---------------------------------------------------------------------------
// External controller
// ---------------------------------------------------------------------------

class GooeyCarouselController {
  _GooeyVerticalCarouselState? _state;

  void _attach(_GooeyVerticalCarouselState state) => _state = state;

  /// Navigate to the next page.
  void next() {
    final s = _state;
    if (s == null) return;
    s._animateTo(s._currentIndex + 1);
  }

  /// Navigate to the previous page.
  void previous() {
    final s = _state;
    if (s == null) return;
    s._animateTo(s._currentIndex - 1);
  }

  /// Jump to a specific page index.
  void goTo(int index) => _state?._animateTo(index);

  /// Current page index.
  int get currentIndex => _state?._currentIndex ?? 0;
}
