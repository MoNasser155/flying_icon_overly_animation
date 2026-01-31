import 'package:flutter/material.dart';

class FlyingIconModel {
  final BuildContext context;
  final GlobalKey sourceKey;
  final Widget icon;
  final Color iconColor;
  final int duration; //duration of the animation
  final bool reverse; //for reverse animation

  FlyingIconModel({
    required this.context,
    required this.sourceKey,
    required this.icon,
    required this.iconColor,
    required this.duration,
    this.reverse = false, // Default to forward animation
  });
}

class FlyingIconAnimationHelper {
  static final GlobalKey iconKey = GlobalKey();

  static Future<void> animateToCart(FlyingIconModel model) async {
    final sourceContext = model.sourceKey.currentContext;
    final targetContext = iconKey.currentContext;

    if (sourceContext == null || targetContext == null) return;
    //position of the source
    final RenderBox sourceBox = sourceContext.findRenderObject() as RenderBox;
    final sourcePosition = sourceBox.localToGlobal(Offset.zero);
    //position of the target
    final RenderBox targetBox = targetContext.findRenderObject() as RenderBox;
    final targetPosition = targetBox.localToGlobal(Offset(0 - 40, 0));

    final overlay = Overlay.of(
      model.context,
    ); //overlay is a widget that allows you to draw widgets on top of the current screen
    final overlayEntry = OverlayEntry(
      builder: (context) => _FlyingCartIcon(
        model: FlyingIconWidgetModel(
          startPosition: model.reverse ? targetPosition : sourcePosition,
          endPosition: model.reverse ? sourcePosition : targetPosition,
          sourceSize: sourceBox.size,
          targetSize: targetBox.size,
          icon: model.icon,
          iconColor: model.iconColor,
          duration: model.duration,
          reverse: model.reverse,
        ),
      ),
    );

    overlay.insert(overlayEntry);

    await Future.delayed(
      Duration(milliseconds: model.duration), //wait for the animation to finish
    );
    overlayEntry.remove(); //remove the overlay entry
  }
}

class FlyingIconWidgetModel {
  final Offset startPosition;
  final Offset endPosition;
  final Size sourceSize;
  final Size targetSize;
  final Widget icon;
  final Color iconColor;
  final int duration;
  final bool reverse;

  FlyingIconWidgetModel({
    required this.startPosition,
    required this.endPosition,
    required this.sourceSize,
    required this.targetSize,
    required this.icon,
    required this.iconColor,
    required this.duration,
    this.reverse = false,
  });
}

class _FlyingCartIcon extends StatefulWidget {
  final FlyingIconWidgetModel model;

  const _FlyingCartIcon({required this.model});

  @override
  State<_FlyingCartIcon> createState() => _FlyingCartIconState();
}

class _FlyingCartIconState extends State<_FlyingCartIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _positionAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(milliseconds: widget.model.duration),
      vsync: this,
    );

    _positionAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    switch (widget.model.reverse) {
      case true:
        //Reverse animation: start small and grow
        _scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
          ),
        );

        _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.3, curve: Curves.easeIn),
          ),
        );
      case false:
        //Forward animation: start normal and shrink
        _scaleAnimation = Tween<double>(begin: 1.0, end: 0.3).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.0, 0.8, curve: Curves.easeInOut),
          ),
        );
        _opacityAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
          CurvedAnimation(
            parent: _controller,
            curve: const Interval(0.7, 1.0, curve: Curves.easeOut),
          ),
        );

        break;
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final progress = _positionAnimation.value;

        final dx =
            widget.model.startPosition.dx +
            (widget.model.endPosition.dx - widget.model.startPosition.dx) *
                progress;

        final peakHeight = 100.0;
        final straightLine =
            widget.model.startPosition.dy +
            (widget.model.endPosition.dy - widget.model.startPosition.dy) *
                progress;
        final arc = peakHeight * (1 - (2 * progress - 1) * (2 * progress - 1));
        final dy = straightLine - arc;

        return Positioned(
          left: dx + (widget.model.sourceSize.width / 2) - 15,
          top: dy + (widget.model.sourceSize.height / 2) - 15,
          child: Opacity(
            opacity: _opacityAnimation.value,
            child: Transform.scale(
              scale: _scaleAnimation.value,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: widget.model.iconColor,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: widget.model.iconColor.withValues(alpha: 0.5),
                      blurRadius: 10,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: widget.model.icon,
              ),
            ),
          ),
        );
      },
    );
  }
}
