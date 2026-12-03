import 'package:flutter/material.dart';
import 'package:fynans/ui/theme/app_colors.dart';
import 'package:fynans/ui/theme/app_spacing.dart';
import 'package:fynans/ui/theme/app_typography.dart';

/// Text field backed by autocomplete suggestions.
class SuggestingField extends StatelessWidget {
  const SuggestingField({
    super.key,
    required this.controller,
    required this.suggestions,
    this.hintText,
    this.validator,
  });

  final TextEditingController controller;
  final List<String> suggestions;
  final String? hintText;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return Autocomplete<String>(
      optionsBuilder: (value) => value.text.isEmpty
          ? const Iterable<String>.empty()
          : suggestions.where(
              (o) => o.toLowerCase().contains(value.text.toLowerCase()),
            ),
      onSelected: (selection) => controller.text = selection,
      fieldViewBuilder: (context, _, focusNode, onFieldSubmitted) {
        return TextFormField(
          controller: controller,
          focusNode: focusNode,
          style: context.type.body.copyWith(color: context.colors.ink),
          decoration: InputDecoration(hintText: hintText),
          validator: validator,
          onFieldSubmitted: (_) => onFieldSubmitted(),
        );
      },
      optionsViewBuilder: (context, onSelected, options) => Align(
        alignment: Alignment.topLeft,
        child: Material(
          elevation: 0,
          borderRadius: AppRadius.mdAll,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 200),
            decoration: BoxDecoration(
              color: context.colors.surface,
              borderRadius: AppRadius.mdAll,
              border: Border.all(color: context.colors.border),
            ),
            child: ListView(
              padding: EdgeInsets.zero,
              shrinkWrap: true,
              children: [
                for (final option in options)
                  ListTile(
                    dense: true,
                    title: Text(option, style: context.type.body),
                    onTap: () => onSelected(option),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
