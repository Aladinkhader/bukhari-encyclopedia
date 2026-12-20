
import 'package:flutter/material.dart';

class BookmarkNoteDialog extends StatefulWidget {
  final String? initialNote;

  const BookmarkNoteDialog({
    super.key,
    this.initialNote,
  });

  static Future<String?> show(
    BuildContext context, {
    String? initialNote,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => BookmarkNoteDialog(
        initialNote: initialNote,
      ),
    );
  }

  @override
  State<BookmarkNoteDialog> createState() =>
      _BookmarkNoteDialogState();
}

class _BookmarkNoteDialogState
    extends State<BookmarkNoteDialog> {
  late final TextEditingController controller;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(
      text: widget.initialNote ?? '',
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void save() {
    Navigator.pop(context, controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text(
        'ملاحظة على الحديث',
        textDirection: TextDirection.rtl,
      ),
      content: TextField(
        controller: controller,
        maxLines: 5,
        minLines: 3,
        textDirection: TextDirection.rtl,
        decoration: const InputDecoration(
          hintText: 'اكتب ملاحظتك هنا...',
          border: OutlineInputBorder(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: save,
          child: const Text('حفظ'),
        ),
      ],
    );
  }
}
