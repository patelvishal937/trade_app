import 'package:flutter/material.dart';

import '../theme/app_dimens.dart';
import '../theme/trading_colors.dart';

/// Briefly tints its background green (up) or red (down) when [version]
/// changes, then fades back to transparent.
///
/// [direction] is the sign of the move: 1 up, -1 down, 0 flat (no flash).
/// [version] identifies the update, e.g. the tick's timestamp. The child is
/// built once and reused on every animation frame, and the tint sits in its
/// own [RepaintBoundary] so a flash never repaints neighbouring rows.
class PriceFlash extends StatefulWidget {
  const PriceFlash({
    super.key,
    required this.direction,
    required this.version,
    required this.child,
    this.borderRadius = BorderRadius.zero,
  });

  final int direction;
  final Object version;
  final Widget child;
  final BorderRadius borderRadius;

  @override
  State<PriceFlash> createState() => _PriceFlashState();
}

class _PriceFlashState extends State<PriceFlash> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppDimens.flash,
    value: 1, // start "finished", i.e. no tint
  );
  int _direction = 0;

  @override
  void didUpdateWidget(PriceFlash oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.version != oldWidget.version && widget.direction != 0) {
      _direction = widget.direction;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) return;
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.tradingColors;
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        child: widget.child,
        builder: (context, child) {
          final base = _direction > 0 ? colors.gainFlash : colors.lossFlash;
          final strength = 1 - Curves.easeOut.transform(_controller.value);
          return DecoratedBox(
            decoration: BoxDecoration(
              color: base.withValues(alpha: base.a * strength),
              borderRadius: widget.borderRadius,
            ),
            child: child,
          );
        },
      ),
    );
  }
}
