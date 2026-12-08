import 'package:flutter/material.dart';

import '../../../design/keyboard_viewport.dart';

Future<String?> showNameDialog(
  BuildContext context, {
  required String title,
  required String label,
  required String action,
  String initialName = '',
}) {
  final form = GlobalKey<FormState>();
  var name = initialName;
  return showDialog<String>(
    context: context,
    animationStyle: AnimationStyle.noAnimation,
    builder: (context) {
      void submit() {
        if (form.currentState!.validate()) Navigator.pop(context, name.trim());
      }

      return KeyboardViewport(
        child: AlertDialog(
          scrollable: true,
          title: Text(title),
          content: Form(
            key: form,
            child: TextFormField(
              initialValue: initialName,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onChanged: (value) => name = value,
              onFieldSubmitted: (_) => submit(),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter a name.'
                  : null,
              decoration: InputDecoration(labelText: label),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(onPressed: submit, child: Text(action)),
          ],
        ),
      );
    },
  );
}

Future<String?> showCategoryNameDialog(BuildContext context) => showNameDialog(
  context,
  title: 'New category',
  label: 'Category name',
  action: 'Add category',
);
