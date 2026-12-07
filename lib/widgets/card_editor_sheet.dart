import 'package:flutter/material.dart';

import '../models/flashcard.dart';
import '../theme/app_theme.dart';

/// The text the user entered in the editor.
typedef CardDraft = ({String question, String answer});

/// Opens the add/edit form in a bottom sheet. Pass [initial] to edit an
/// existing card. Returns `null` if the user cancels.
Future<CardDraft?> showCardEditor(BuildContext context, {Flashcard? initial}) {
  return showModalBottomSheet<CardDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (context) => CardEditorSheet(initial: initial),
  );
}

class CardEditorSheet extends StatefulWidget {
  const CardEditorSheet({super.key, this.initial});

  final Flashcard? initial;

  @override
  State<CardEditorSheet> createState() => _CardEditorSheetState();
}

class _CardEditorSheetState extends State<CardEditorSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _question =
      TextEditingController(text: widget.initial?.question);
  late final TextEditingController _answer =
      TextEditingController(text: widget.initial?.answer);

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      (question: _question.text.trim(), answer: _answer.text.trim()),
    );
  }

  String? _required(String? value, String message) {
    return (value == null || value.trim().isEmpty) ? message : null;
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initial != null;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      // Lift the form above the on-screen keyboard.
      padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isEditing ? AppColors.lavender : AppColors.mint,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isEditing ? Icons.edit_outlined : Icons.add_rounded,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    isEditing ? 'Edit card' : 'New card',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _question,
                autofocus: true,
                minLines: 2,
                maxLines: 4,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                decoration: AppTheme.fieldDecoration(label: 'Question'),
                validator: (value) => _required(value, 'Enter a question'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _answer,
                minLines: 2,
                maxLines: 5,
                maxLength: 600,
                textCapitalization: TextCapitalization.sentences,
                decoration: AppTheme.fieldDecoration(label: 'Answer'),
                validator: (value) => _required(value, 'Enter an answer'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _submit,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                      ),
                      child: const Text('Save card'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
