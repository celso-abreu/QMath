import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Adds immediate, lightweight press feedback without owning the tap gesture.
///
/// The child keeps its own InkWell/GestureDetector and accessibility actions.
/// Tracking the pointer here only animates the visual pressed state.
class AppPressable extends StatefulWidget {
  const AppPressable({
    super.key,
    required this.child,
    this.enabled = true,
    this.pressedScale = 0.98,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<AppPressable> createState() => _AppPressableState();
}

class _AppPressableState extends State<AppPressable> {
  int? _activePointer;
  bool _pressed = false;

  void _press(PointerDownEvent event) {
    if (!widget.enabled || _activePointer != null) return;
    _activePointer = event.pointer;
    setState(() => _pressed = true);
  }

  void _release(PointerEvent event) {
    if (event.pointer != _activePointer) return;
    _activePointer = null;
    if (_pressed) setState(() => _pressed = false);
  }

  @override
  void didUpdateWidget(covariant AppPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.enabled && _pressed) {
      _activePointer = null;
      _pressed = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = context.reduceMotion;
    return Listener(
      behavior: HitTestBehavior.deferToChild,
      onPointerDown: _press,
      onPointerUp: _release,
      onPointerCancel: _release,
      child: AnimatedScale(
        scale: widget.enabled && _pressed && !reduceMotion
            ? widget.pressedScale
            : 1,
        duration: _pressed
            ? const Duration(milliseconds: 70)
            : const Duration(milliseconds: 180),
        curve: _pressed ? Curves.easeOut : Curves.easeOutCubic,
        child: widget.child,
      ),
    );
  }
}
