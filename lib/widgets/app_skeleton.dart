import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_background.dart';

class AppSkeletonScope extends StatefulWidget {
  const AppSkeletonScope({super.key, required this.child});

  final Widget child;

  @override
  State<AppSkeletonScope> createState() => _AppSkeletonScopeState();
}

class _AppSkeletonScopeState extends State<AppSkeletonScope>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  var _animating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldAnimate = !context.reduceMotion;
    if (shouldAnimate && !_animating) {
      _animating = true;
      _controller.repeat();
    } else if (!shouldAnimate && _animating) {
      _animating = false;
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: 'Carregando conteúdo',
    child: ExcludeSemantics(
      child: _SkeletonAnimation(
        animation: _controller,
        child: widget.child,
      ),
    ),
  );
}

class _SkeletonAnimation extends InheritedWidget {
  const _SkeletonAnimation({required this.animation, required super.child});

  final Animation<double> animation;

  static Animation<double>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<_SkeletonAnimation>()
      ?.animation;

  @override
  bool updateShouldNotify(_SkeletonAnimation oldWidget) =>
      animation != oldWidget.animation;
}

class AppSkeleton extends StatelessWidget {
  const AppSkeleton({
    super.key,
    this.width,
    this.height = 16,
    this.radius = 8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkTheme;
    final base = isDark ? const Color(0xFF1D1D21) : const Color(0xFFE4E6EC);
    final highlight = isDark
        ? const Color(0xFF303036)
        : const Color(0xFFF8F9FC);
    final animation = _SkeletonAnimation.maybeOf(context);

    Widget box(double value) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(-1 + value * 2, 0),
          end: Alignment(1 + value * 2, 0),
          colors: [base, highlight, base],
        ),
      ),
    );

    if (animation == null || context.reduceMotion) return box(0);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) => box(animation.value),
    );
  }
}

class HomeLoadingSkeleton extends StatelessWidget {
  const HomeLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    body: AppBackground(
      child: SafeArea(
        bottom: false,
        child: AppSkeletonScope(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1080),
              child: LayoutBuilder(
                builder: (context, constraints) => SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    constraints.maxWidth >= 900 ? 32 : 20,
                    12,
                    constraints.maxWidth >= 900 ? 32 : 20,
                    126,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const AppSkeleton(height: 224, radius: 30),
                      const SizedBox(height: 28),
                      const AppSkeleton(width: 112, height: 28, radius: 8),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: context.cardSurface.withAlpha(
                            context.isDarkTheme ? 110 : 160,
                          ),
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: context.hairline),
                        ),
                        child: Column(
                          children: [
                            for (var index = 0; index < 8; index += 1) ...[
                              if (index > 0)
                                Divider(height: 1, color: context.hairline),
                              const _SkeletonListRow(),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _SkeletonListRow extends StatelessWidget {
  const _SkeletonListRow();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 18),
    child: Row(
      children: [
        AppSkeleton(width: 26, height: 26, radius: 8),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FractionallySizedBox(
                widthFactor: 0.46,
                child: AppSkeleton(height: 14),
              ),
              SizedBox(height: 8),
              FractionallySizedBox(
                widthFactor: 0.7,
                child: AppSkeleton(height: 10),
              ),
            ],
          ),
        ),
        SizedBox(width: 16),
        AppSkeleton(width: 12, height: 20, radius: 6),
      ],
    ),
  );
}
