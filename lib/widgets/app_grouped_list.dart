import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_controls.dart';
import 'app_pressable.dart';
import 'glass_container.dart';

/// A single surface for related rows, with hairlines instead of nested cards.
class AppGroupedList extends StatelessWidget {
  const AppGroupedList({
    super.key,
    required this.children,
    this.singleColumn = false,
  });

  final List<Widget> children;
  final bool singleColumn;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (singleColumn || constraints.maxWidth < 680 || children.length < 4) {
        return _ListGroup(children: children);
      }

      final left = <Widget>[];
      final right = <Widget>[];
      for (var index = 0; index < children.length; index += 1) {
        (index.isEven ? left : right).add(children[index]);
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: _ListGroup(children: left)),
          const SizedBox(width: 16),
          Expanded(child: _ListGroup(children: right)),
        ],
      );
    },
  );
}

class _ListGroup extends StatelessWidget {
  const _ListGroup({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => GlassContainer(
    blur: 0,
    opacity: context.isDarkTheme ? 0.50 : 0.64,
    borderRadius: 22,
    shadows: const [],
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var index = 0; index < children.length; index += 1) ...[
          if (index > 0)
            Divider(
              height: 1,
              thickness: 1,
              indent: 72,
              endIndent: 16,
              color: context.hairline,
            ),
          children[index],
        ],
      ],
    ),
  );
}

class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.semanticLabel,
    this.iconColor,
    this.leading,
    this.muted = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final Color? iconColor;
  final Widget? leading;
  final bool muted;

  @override
  Widget build(BuildContext context) {
    final contentColor = muted ? context.textSecondary : context.textPrimary;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      button: onTap != null,
      enabled: onTap != null,
      child: AppPressable(
        enabled: onTap != null,
        pressedScale: 0.992,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 76),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: MediaQuery.textScalerOf(context).scale(1.0) > 1.3
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            leading ?? AppIconBadge(icon: icon, color: iconColor ?? AppTheme.primary, muted: muted),
                            const SizedBox(width: 12),
                            Expanded(child: Text(title, style: TextStyle(color: contentColor, fontSize: 15, fontWeight: FontWeight.w600))),
                          ],
                        ),
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 8, left: 56),
                            child: Text(subtitle!, style: TextStyle(color: context.textSecondary, fontSize: 12, height: 1.35)),
                          ),
                        if (trailing != null)
                          Padding(padding: const EdgeInsets.only(top: 8, left: 56), child: trailing!),
                      ],
                    )
                  : Row(
                children: [
                  leading ??
                      AppIconBadge(
                        icon: icon,
                        color: iconColor ?? AppTheme.primary,
                        muted: muted,
                      ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: contentColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            subtitle!,
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: context.textSecondary,
                              fontSize: 12,
                              height: 1.35,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 12),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
      ),
    );
  }
}
