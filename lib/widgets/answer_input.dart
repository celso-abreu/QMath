import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_controls.dart';

enum AnswerInputMode { alternatives, keyboard }

class AnswerInputSelector extends StatelessWidget {
  const AnswerInputSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final AnswerInputMode value;
  final ValueChanged<AnswerInputMode>? onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 42,
    decoration: BoxDecoration(
      color: context.cardSurface.withAlpha(context.isDarkTheme ? 100 : 150),
      border: Border.all(color: context.hairline),
      borderRadius: BorderRadius.circular(21),
    ),
    clipBehavior: Clip.antiAlias,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: _AnswerInputOption(
            key: const ValueKey('answer-mode-alternatives'),
            mode: AnswerInputMode.alternatives,
            label: 'Alternativas',
            icon: Icons.grid_view_rounded,
            selected: value == AnswerInputMode.alternatives,
            onChanged: onChanged,
          ),
        ),
        Center(child: Container(width: 1, height: 20, color: context.hairline)),
        Expanded(
          child: _AnswerInputOption(
            key: const ValueKey('answer-mode-keyboard'),
            mode: AnswerInputMode.keyboard,
            label: 'Teclado',
            icon: Icons.keyboard_rounded,
            selected: value == AnswerInputMode.keyboard,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}

class _AnswerInputOption extends StatelessWidget {
  const _AnswerInputOption({
    super.key,
    required this.mode,
    required this.label,
    required this.icon,
    required this.selected,
    required this.onChanged,
  });

  final AnswerInputMode mode;
  final String label;
  final IconData icon;
  final bool selected;
  final ValueChanged<AnswerInputMode>? onChanged;

  @override
  Widget build(BuildContext context) {
    final enabled = onChanged != null;
    final color = selected
        ? (context.isDarkTheme ? AppTheme.cyan : AppTheme.primaryDark)
        : context.textSecondary;
    return Semantics(
      button: true,
      enabled: enabled,
      selected: selected,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: enabled ? () => onChanged!(mode) : null,
          child: AnimatedContainer(
            duration: context.motion(const Duration(milliseconds: 180)),
            color: selected
                ? AppTheme.primary.withAlpha(context.isDarkTheme ? 48 : 22)
                : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: color,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class KeyboardAnswer extends StatelessWidget {
  const KeyboardAnswer({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.decimal,
    required this.locked,
    required this.errorText,
    required this.onChanged,
    required this.onClear,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool decimal;
  final bool locked;
  final String? errorText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(20),
      borderSide: BorderSide(color: context.hairline),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: controller,
          focusNode: focusNode,
          enabled: !locked,
          keyboardType: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          textInputAction: TextInputAction.done,
          autocorrect: false,
          enableSuggestions: false,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: context.textPrimary,
            fontSize: 24,
            fontWeight: FontWeight.w700,
          ),
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[0-9,.-]')),
            LengthLimitingTextInputFormatter(12),
          ],
          decoration: InputDecoration(
            labelText: 'Sua resposta',
            hintText: decimal ? 'Ex.: 3,5' : 'Digite sua resposta',
            errorText: errorText,
            filled: true,
            fillColor: context.cardSurface.withAlpha(
              context.isDarkTheme ? 150 : 215,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 16,
            ),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.6),
            ),
            suffixIcon: IconButton(
              tooltip: 'Limpar resposta',
              onPressed: locked ? null : onClear,
              icon: const Icon(Icons.backspace_outlined),
            ),
          ),
          onChanged: onChanged,
          onSubmitted: (_) {
            if (!locked) onSubmit();
          },
        ),
        const SizedBox(height: 12),
        AppButton(
          label: 'Responder',
          icon: Icons.check_rounded,
          onPressed: locked ? null : onSubmit,
        ),
      ],
    );
  }
}
