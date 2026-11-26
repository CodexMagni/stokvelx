import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class SxTextField extends StatefulWidget {
  const SxTextField({
    super.key,
    required this.label,
    required this.controller,
    this.prefix,
    this.icon,
    this.hint,
    this.placeholder,
    this.obscure = false,
    this.validator,
    this.keyboardType,
    this.inputFormatters,
    this.textInputAction,
    this.autofillHints,
    this.onSubmitted,
    this.showObscureToggleLabel,
    this.hideObscureToggleLabel,
  });

  final String label;
  final TextEditingController controller;
  final String? prefix;
  final IconData? icon;
  final String? hint;
  final String? placeholder;
  final bool obscure;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onSubmitted;

  /// Accessible labels for the show/hide password toggle.
  final String? showObscureToggleLabel;
  final String? hideObscureToggleLabel;

  @override
  State<SxTextField> createState() => _SxTextFieldState();
}

class _SxTextFieldState extends State<SxTextField> {
  late bool _obscured = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.button),
      borderSide: const BorderSide(color: AppColors.line),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.label, style: AppText.label),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          controller: widget.controller,
          obscureText: _obscured,
          validator: widget.validator,
          keyboardType: widget.keyboardType,
          inputFormatters: widget.inputFormatters,
          textInputAction: widget.textInputAction,
          autofillHints: widget.autofillHints,
          onFieldSubmitted: widget.onSubmitted,
          style: AppText.bodyStrong.copyWith(fontWeight: FontWeight.w500),
          cursorColor: AppColors.violet,
          decoration: InputDecoration(
            hintText: widget.placeholder,
            hintStyle: AppText.bodyStrong.copyWith(color: AppColors.muted, fontWeight: FontWeight.w400),
            filled: true,
            fillColor: AppColors.surface,
            isDense: false,
            contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: 17),
            enabledBorder: border,
            border: border,
            focusedBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.violet, width: 1.5)),
            errorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.rose)),
            focusedErrorBorder: border.copyWith(borderSide: const BorderSide(color: AppColors.rose, width: 1.5)),
            errorStyle: AppText.small.copyWith(color: AppColors.rose),
            prefixIcon: widget.prefix != null
                ? Padding(
                    padding: const EdgeInsets.only(left: AppSpacing.lg, right: AppSpacing.sm),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(widget.prefix!, style: AppText.bodyStrong),
                        const SizedBox(width: 10),
                        Container(width: 1, height: 22, color: AppColors.line),
                      ],
                    ),
                  )
                : widget.icon != null
                    ? Icon(widget.icon, size: 19, color: AppColors.muted)
                    : null,
            suffixIcon: widget.obscure
                ? IconButton(
                    tooltip: _obscured ? widget.showObscureToggleLabel : widget.hideObscureToggleLabel,
                    onPressed: () => setState(() => _obscured = !_obscured),
                    icon: Icon(_obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: AppColors.muted, size: 20),
                  )
                : null,
          ),
        ),
        if (widget.hint != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(widget.hint!, style: AppText.small),
        ],
      ],
    );
  }
}
