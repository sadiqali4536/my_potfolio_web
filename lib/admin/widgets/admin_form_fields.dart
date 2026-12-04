import 'package:flutter/material.dart';
import 'package:code_way/admin/widgets/admin_common_widgets.dart';

/// Shared modern SaaS design system and reusable form widgets for the Admin Panel.
class AdminFormTheme {
  static const double borderRadius = 12.0;

  static const Color inputBg = Color(0xFFF8FAFC);
  static const Color inputFocusedBg = Colors.white;
  static const Color inputHoverBg = Color(0xFFF1F5F9);
  static const Color inputDisabledBg = Color(0xFFF1F5F9);
  static const Color inputReadOnlyBg = Color(0xFFF1F5F9);
  static const Color inputBorder = Color(0xFFE2E8F0);
  static const Color inputBorderHover = Color(0xFFCBD5E1);
  static const Color labelColor = Color(0xFF334155);
  static const Color hintColor = Color(0xFF94A3B8);

  static OutlineInputBorder _border(Color color, {double width = 1.1}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(borderRadius),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  static InputDecorationTheme get inputDecorationTheme => InputDecorationTheme(
    filled: true,
    fillColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) return inputDisabledBg;
      if (states.contains(WidgetState.focused)) return inputFocusedBg;
      if (states.contains(WidgetState.hovered)) return inputHoverBg;
      return inputBg;
    }),
    hoverColor: inputHoverBg,
    isDense: false,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    border: _border(inputBorder),
    enabledBorder: _border(inputBorder),
    focusedBorder: _border(AdminColors.primary, width: 1.65),
    errorBorder: _border(AdminColors.danger, width: 1.25),
    focusedErrorBorder: _border(AdminColors.danger, width: 1.65),
    disabledBorder: _border(const Color(0xFFE2E8F0), width: 1.0),
    hintStyle: const TextStyle(
      color: hintColor,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    ),
    labelStyle: const TextStyle(
      color: AdminColors.textMuted,
      fontSize: 14,
      fontWeight: FontWeight.w500,
    ),
    floatingLabelStyle: const TextStyle(
      color: AdminColors.primary,
      fontSize: 13.5,
      fontWeight: FontWeight.w600,
    ),
    helperStyle: const TextStyle(
      color: AdminColors.textMuted,
      fontSize: 12,
      height: 1.35,
    ),
    errorStyle: const TextStyle(
      color: AdminColors.danger,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.35,
    ),
    errorMaxLines: 2,
    prefixIconColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.error)) return AdminColors.danger;
      if (states.contains(WidgetState.focused)) return AdminColors.primary;
      if (states.contains(WidgetState.disabled)) return hintColor;
      return AdminColors.textMuted;
    }),
    suffixIconColor: WidgetStateColor.resolveWith((states) {
      if (states.contains(WidgetState.error)) return AdminColors.danger;
      if (states.contains(WidgetState.focused)) return AdminColors.primary;
      return AdminColors.textMuted;
    }),
  );

  static ThemeData get themeData => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AdminColors.primary,
      surface: AdminColors.surface,
    ),
    scaffoldBackgroundColor: AdminColors.background,
    inputDecorationTheme: inputDecorationTheme,
    dialogTheme: DialogThemeData(
      backgroundColor: AdminColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        side: const BorderSide(color: inputBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
    ),
  );

  static InputDecoration decoration({
    String? hintText,
    String? helperText,
    IconData? prefixIcon,
    Widget? suffixIcon,
    bool isSearch = false,
    bool isMultiline = false,
    bool readOnly = false,
    bool enabled = true,
  }) {
    final fillOverride = !enabled
        ? inputDisabledBg
        : (readOnly ? inputReadOnlyBg : null);

    return InputDecoration(
      hintText: hintText,
      helperText: helperText,
      filled: true,
      fillColor: fillOverride,
      isDense: isSearch,
      contentPadding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: isSearch ? 12 : 14,
      ),
      prefixIcon: prefixIcon != null
          ? Padding(
              padding: const EdgeInsetsDirectional.only(start: 14, end: 10),
              child: Icon(prefixIcon, size: 19),
            )
          : null,
      prefixIconConstraints: const BoxConstraints(minWidth: 42, minHeight: 24),
      suffixIcon: suffixIcon,
      border: _border(inputBorder),
      enabledBorder: _border(readOnly ? inputBorderHover : inputBorder),
      focusedBorder: _border(
        readOnly ? AdminColors.textMuted : AdminColors.primary,
        width: readOnly ? 1.25 : 1.65,
      ),
      errorBorder: _border(AdminColors.danger, width: 1.25),
      focusedErrorBorder: _border(AdminColors.danger, width: 1.65),
      disabledBorder: _border(const Color(0xFFE2E8F0)),
    );
  }
}

class AdminLabeledField extends StatelessWidget {
  final String label;
  final bool isRequired;
  final bool readOnly;
  final Widget child;

  const AdminLabeledField({
    super.key,
    required this.label,
    required this.child,
    this.isRequired = false,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Flexible(
              child: Text.rich(
                TextSpan(
                  text: label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AdminFormTheme.labelColor,
                    letterSpacing: -0.1,
                  ),
                  children: isRequired
                      ? const [
                          TextSpan(
                            text: ' *',
                            style: TextStyle(
                              color: AdminColors.danger,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ]
                      : null,
                ),
              ),
            ),
            if (readOnly) ...[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AdminFormTheme.inputDisabledBg,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AdminFormTheme.inputBorder),
                ),
                child: const Text(
                  'Read-only',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AdminColors.textMuted,
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        child,
      ],
    );
  }
}

class AdminTextFormField extends StatelessWidget {
  final TextEditingController? controller;
  final String? initialValue;
  final String? label;
  final String? hintText;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool isRequired;
  final bool obscureText;
  final bool readOnly;
  final bool enabled;
  final int? maxLines;
  final int? minLines;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  const AdminTextFormField({
    super.key,
    this.controller,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.isRequired = false,
    this.obscureText = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.minLines,
    this.keyboardType,
    this.autofillHints,
    this.validator,
    this.onChanged,
    this.onFieldSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveMaxLines = obscureText ? 1 : maxLines;
    final effectiveMinLines = obscureText
        ? 1
        : (minLines ??
              ((effectiveMaxLines != null && effectiveMaxLines > 1)
                  ? 1
                  : null));
    final isTallBox = effectiveMinLines != null && effectiveMinLines > 1;
    final field = TextFormField(
      controller: controller,
      initialValue: initialValue,
      obscureText: obscureText,
      readOnly: readOnly,
      enabled: enabled,
      maxLines: effectiveMaxLines,
      minLines: effectiveMinLines,
      textAlignVertical: isTallBox
          ? TextAlignVertical.top
          : TextAlignVertical.center,
      keyboardType: keyboardType,
      autofillHints: autofillHints,
      validator: validator,
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      style: TextStyle(
        fontSize: 14.5,
        height: isTallBox ? 1.45 : 1.35,
        color: enabled ? AdminColors.textPrimary : AdminColors.textMuted,
        fontWeight: FontWeight.w400,
      ),
      decoration: AdminFormTheme.decoration(
        hintText: hintText,
        helperText: helperText,
        prefixIcon: isTallBox ? null : prefixIcon,
        suffixIcon: suffixIcon,
        isMultiline: isTallBox,
        readOnly: readOnly,
        enabled: enabled,
      ),
    );

    if (label == null || label!.isEmpty) return field;
    return AdminLabeledField(
      label: label!,
      isRequired: isRequired,
      readOnly: readOnly,
      child: field,
    );
  }
}

class AdminTextField extends StatelessWidget {
  final TextEditingController? controller;
  final String? label;
  final String? hintText;
  final String? helperText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final bool isRequired;
  final bool isSearch;
  final bool readOnly;
  final bool enabled;
  final int maxLines;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  const AdminTextField({
    super.key,
    this.controller,
    this.label,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.suffixIcon,
    this.isRequired = false,
    this.isSearch = false,
    this.readOnly = false,
    this.enabled = true,
    this.maxLines = 1,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: controller,
      readOnly: readOnly,
      enabled: enabled,
      maxLines: maxLines,
      keyboardType: keyboardType,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      style: TextStyle(
        fontSize: 14.5,
        color: enabled ? AdminColors.textPrimary : AdminColors.textMuted,
      ),
      decoration: AdminFormTheme.decoration(
        hintText: hintText,
        helperText: helperText,
        prefixIcon: prefixIcon,
        suffixIcon: suffixIcon,
        isSearch: isSearch,
        isMultiline: maxLines > 1,
        readOnly: readOnly,
        enabled: enabled,
      ),
    );

    if (label == null || label!.isEmpty) return field;
    return AdminLabeledField(
      label: label!,
      isRequired: isRequired,
      readOnly: readOnly,
      child: field,
    );
  }
}

class AdminDropdownFormField<T> extends StatelessWidget {
  final T? initialValue;
  final String? label;
  final String? hintText;
  final String? helperText;
  final IconData? prefixIcon;
  final bool isRequired;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;
  final FormFieldValidator<T>? validator;

  const AdminDropdownFormField({
    super.key,
    required this.items,
    this.initialValue,
    this.label,
    this.hintText,
    this.helperText,
    this.prefixIcon,
    this.isRequired = false,
    this.onChanged,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final field = DropdownButtonFormField<T>(
      initialValue: initialValue,
      items: items,
      onChanged: onChanged,
      validator: validator,
      isExpanded: true,
      dropdownColor: AdminColors.surface,
      borderRadius: BorderRadius.circular(AdminFormTheme.borderRadius),
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AdminColors.textMuted,
      ),
      style: const TextStyle(
        fontSize: 14.5,
        color: AdminColors.textPrimary,
        fontWeight: FontWeight.w400,
      ),
      decoration: AdminFormTheme.decoration(
        hintText: hintText,
        helperText: helperText,
        prefixIcon: prefixIcon,
      ),
    );

    if (label == null || label!.isEmpty) return field;
    return AdminLabeledField(
      label: label!,
      isRequired: isRequired,
      child: field,
    );
  }
}

class AdminResponsiveRow extends StatelessWidget {
  final Widget first;
  final Widget second;
  final int firstFlex;
  final int secondFlex;
  final double gap;
  final double breakpoint;

  const AdminResponsiveRow({
    super.key,
    required this.first,
    required this.second,
    this.firstFlex = 1,
    this.secondFlex = 1,
    this.gap = 16,
    this.breakpoint = 600,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= breakpoint) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: firstFlex, child: first),
              SizedBox(width: gap),
              Expanded(flex: secondFlex, child: second),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            first,
            SizedBox(height: gap),
            second,
          ],
        );
      },
    );
  }
}

class AdminFormSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;

  const AdminFormSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: AdminColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 18, color: AdminColors.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AdminColors.textPrimary,
                  ),
                ),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AdminColors.textMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
