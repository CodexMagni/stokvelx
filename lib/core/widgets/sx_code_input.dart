import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// [length] digit boxes backed by one hidden text field: typing, paste,
/// backspace and SMS autofill (AutofillHints.oneTimeCode) all work natively.
/// Used for the 5-digit join code and the 6-digit SMS code.
class SxCodeInput extends StatelessWidget {
  const SxCodeInput({
    super.key,
    required this.length,
    required this.controller,
    required this.focusNode,
    required this.semanticLabel,
    this.enabled = true,
    this.hasError = false,
  });

  final int length;
  final TextEditingController controller;
  final FocusNode focusNode;
  final String semanticLabel;
  final bool enabled;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final boxHeight = length > 5 ? 58.0 : 64.0;
    return Semantics(
      label: semanticLabel,
      textField: true,
      child: GestureDetector(
        onTap: focusNode.requestFocus,
        child: Stack(
          children: [
            Opacity(
              opacity: 0,
              child: SizedBox(
                height: boxHeight,
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  autofocus: true,
                  enabled: enabled,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(length)],
                  autofillHints: const [AutofillHints.oneTimeCode],
                  showCursor: false,
                ),
              ),
            ),
            ListenableBuilder(
              listenable: Listenable.merge([focusNode, controller]),
              builder: (context, _) {
                final text = controller.text;
                return Row(
                  children: [
                    for (var i = 0; i < length; i++) ...[
                      if (i > 0) SizedBox(width: length > 5 ? 8 : 10),
                      Expanded(
                        child: Container(
                          height: boxHeight,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(AppRadius.button),
                            border: Border.all(
                              width: 1.5,
                              color: hasError
                                  ? AppColors.rose
                                  : focusNode.hasFocus && i == text.length.clamp(0, length - 1)
                                      ? AppColors.violet
                                      : AppColors.line,
                            ),
                          ),
                          child: Text(i < text.length ? text[i] : '', style: AppText.mono(length > 5 ? 24 : 28, AppColors.white)),
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
