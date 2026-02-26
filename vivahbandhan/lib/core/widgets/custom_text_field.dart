import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:vivahbandhan/app/theme/app_colors.dart';

/// A formatter that formats Indian phone numbers as they are typed.
///
/// Formats the input as: `XXXXX XXXXX` (5-5 grouping for Indian mobile numbers).
class IndianPhoneNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digitsOnly = newValue.text.replaceAll(RegExp(r'\D'), '');

    // Limit to 10 digits.
    final trimmed = digitsOnly.length > 10 ? digitsOnly.substring(0, 10) : digitsOnly;

    final buffer = StringBuffer();
    for (int i = 0; i < trimmed.length; i++) {
      if (i == 5) buffer.write(' ');
      buffer.write(trimmed[i]);
    }

    final formatted = buffer.toString();
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

/// A reusable text field widget styled consistently with the VivahBandhan theme.
///
/// Supports labels, hints, prefix/suffix icons, validation, obscure text toggle,
/// and an optional Indian phone number formatter.
class CustomTextField extends StatefulWidget {
  const CustomTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffixIcon,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
    this.obscureText = false,
    this.enableObscureToggle = false,
    this.isPhoneNumber = false,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.focusNode,
    this.inputFormatters,
    this.textCapitalization = TextCapitalization.none,
    this.initialValue,
    this.onTap,
    this.contentPadding,
    this.fillColor,
    this.borderRadius,
    this.prefixText,
    this.autovalidateMode,
  });

  /// Controls the text being edited.
  final TextEditingController? controller;

  /// The label displayed above the text field.
  final String? label;

  /// Hint text shown inside the text field when empty.
  final String? hint;

  /// Icon displayed at the start of the text field.
  final IconData? prefixIcon;

  /// Widget displayed at the end of the text field.
  ///
  /// When [enableObscureToggle] is `true`, this is overridden with a
  /// visibility toggle icon.
  final Widget? suffixIcon;

  /// Validation callback returning an error string or `null`.
  final String? Function(String?)? validator;

  /// Called when the text value changes.
  final ValueChanged<String>? onChanged;

  /// Called when the user submits the field (e.g. presses done).
  final ValueChanged<String>? onFieldSubmitted;

  /// Whether the text should be obscured (e.g. for passwords).
  final bool obscureText;

  /// Whether to show a suffix toggle for password visibility.
  ///
  /// When `true`, [obscureText] is used as the initial state and a
  /// tap-toggleable eye icon is appended.
  final bool enableObscureToggle;

  /// Whether to apply Indian phone number formatting (XXXXX XXXXX)
  /// and restrict input to digits.
  final bool isPhoneNumber;

  /// The type of keyboard to display.
  final TextInputType? keyboardType;

  /// The action button to use for the keyboard.
  final TextInputAction? textInputAction;

  /// Maximum number of lines the text field can expand to.
  final int? maxLines;

  /// Minimum number of lines the text field should display.
  final int? minLines;

  /// Maximum character length.
  final int? maxLength;

  /// Whether the text field is enabled.
  final bool enabled;

  /// Whether the text field is read-only.
  final bool readOnly;

  /// Whether the text field should be focused when first displayed.
  final bool autofocus;

  /// Focus node for controlling focus programmatically.
  final FocusNode? focusNode;

  /// Additional input formatters.
  final List<TextInputFormatter>? inputFormatters;

  /// Text capitalisation behaviour.
  final TextCapitalization textCapitalization;

  /// Initial value for the text field (used when no controller is provided).
  final String? initialValue;

  /// Called when the text field is tapped.
  final VoidCallback? onTap;

  /// Custom content padding overriding the theme default.
  final EdgeInsetsGeometry? contentPadding;

  /// Custom fill colour overriding the theme default.
  final Color? fillColor;

  /// Custom border radius overriding the theme default (12).
  final double? borderRadius;

  /// Prefix text displayed inside the field before user input (e.g. "+91").
  final String? prefixText;

  /// When to auto-validate the field.
  final AutovalidateMode? autovalidateMode;

  @override
  State<CustomTextField> createState() => _CustomTextFieldState();
}

class _CustomTextFieldState extends State<CustomTextField> {
  late bool _obscured;

  @override
  void initState() {
    super.initState();
    _obscured = widget.obscureText;
  }

  List<TextInputFormatter> _buildFormatters() {
    final formatters = <TextInputFormatter>[];

    if (widget.isPhoneNumber) {
      formatters.add(FilteringTextInputFormatter.digitsOnly);
      formatters.add(IndianPhoneNumberFormatter());
      formatters.add(LengthLimitingTextInputFormatter(11)); // 10 digits + 1 space
    }

    if (widget.inputFormatters != null) {
      formatters.addAll(widget.inputFormatters!);
    }

    return formatters;
  }

  TextInputType _resolveKeyboardType() {
    if (widget.keyboardType != null) return widget.keyboardType!;
    if (widget.isPhoneNumber) return TextInputType.phone;
    if (widget.obscureText) return TextInputType.visiblePassword;
    return TextInputType.text;
  }

  Widget? _buildSuffix() {
    if (widget.enableObscureToggle) {
      return IconButton(
        icon: Icon(
          _obscured ? Icons.visibility_off_outlined : Icons.visibility_outlined,
          color: AppColors.textSecondaryLight,
          size: 22,
        ),
        onPressed: () => setState(() => _obscured = !_obscured),
        splashRadius: 20,
        tooltip: _obscured ? 'Show password' : 'Hide password',
      );
    }
    return widget.suffixIcon;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = widget.borderRadius ?? 12.0;

    return TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      obscureText: widget.enableObscureToggle ? _obscured : widget.obscureText,
      validator: widget.validator,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onFieldSubmitted,
      keyboardType: _resolveKeyboardType(),
      textInputAction: widget.textInputAction,
      maxLines: widget.obscureText || widget.enableObscureToggle ? 1 : widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.isPhoneNumber ? null : widget.maxLength,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      autofocus: widget.autofocus,
      focusNode: widget.focusNode,
      textCapitalization: widget.textCapitalization,
      onTap: widget.onTap,
      autovalidateMode: widget.autovalidateMode ?? AutovalidateMode.onUserInteraction,
      inputFormatters: _buildFormatters(),
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface,
      ),
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hint,
        prefixText: widget.prefixText,
        prefixIcon: widget.prefixIcon != null
            ? Icon(widget.prefixIcon, size: 22, color: AppColors.textSecondaryLight)
            : null,
        suffixIcon: _buildSuffix(),
        filled: true,
        fillColor: widget.fillColor ?? theme.inputDecorationTheme.fillColor,
        contentPadding: widget.contentPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.dividerLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.dividerLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: const BorderSide(color: AppColors.error, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: AppColors.dividerLight.withAlpha(128)),
        ),
      ),
    );
  }
}
