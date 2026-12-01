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
  Widget build(BuildContext context) => SegmentedButton<AnswerInputMode>(
    segments: const [
      ButtonSegment(
        value: AnswerInputMode.alternatives,
        icon: Icon(Icons.grid_view_rounded),
        label: Text('Alternativas'),
      ),
      ButtonSegment(
        value: AnswerInputMode.keyboard,
        icon: Icon(Icons.keyboard_rounded),
        label: Text('Teclado'),
      ),
    ],
    selected: {value},
    showSelectedIcon: false,
    onSelectionChanged: onChanged == null
        ? null
        : (selection) => onChanged!(selection.first),
    style: const ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, 42)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 6)),
      textStyle: WidgetStatePropertyAll(
        TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    ),
  );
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
          style: TextStyle(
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
