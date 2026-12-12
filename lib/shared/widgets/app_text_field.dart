import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

/// Themed text field used by search and form inputs.
/// Works with or without a surrounding [Form] (validator is optional).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.prefixIcon,
    this.suffix,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.autofocus = false,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.compact = false,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final IconData? prefixIcon;
  final Widget? suffix;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final bool autofocus;
  final int? maxLength;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;

  /// Compact fields (search bars) drop the label and use tighter padding.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      style: TextStyle(color: p.ink),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: p.muted),
        labelStyle: TextStyle(color: p.muted),
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, color: p.muted),
        suffixIcon: suffix,
        filled: true,
        fillColor: p.dark ? p.card : Colors.white,
        contentPadding: EdgeInsets.symmetric(
          vertical: compact ? 14 : 16,
          horizontal: 16,
        ),
        border: border(p.border),
        enabledBorder: border(p.border),
        focusedBorder: border(Palette.violet, 1.6),
        errorBorder: border(Palette.danger),
        focusedErrorBorder: border(Palette.danger, 1.6),
      ),
    );
  }
}
