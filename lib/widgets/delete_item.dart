import 'dart:async';

import 'package:material_ui/material_ui.dart';
import '../theme.dart';
import 'common.dart';

/// Asks the person to confirm deleting an item. Returns true only when the
/// destructive button in the sheet is pressed.
Future<bool> confirmDeleteItem(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Delete',
  String cancelLabel = 'Cancel',
}) async {
  final result = await showSheet<bool>(context, (ctx) {
    final c = ctx.c;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(color: c.dangerSoft, shape: BoxShape.circle),
          child: Icon(Icons.delete_outline_rounded, size: 21, color: c.danger),
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(title, style: Theme.of(ctx).textTheme.headlineMedium)),
      ]),
      const SizedBox(height: 12),
      Text(message, style: TextStyle(fontSize: 13, height: 1.45, color: c.muted)),
      const SizedBox(height: 20),
      Row(children: [
        Expanded(child: Btn(label: cancelLabel, kind: 'ghost', onTap: () => Navigator.pop(ctx, false))),
        const SizedBox(width: 10),
        Expanded(child: Btn(label: confirmLabel, kind: 'danger', icon: Icons.delete_outline_rounded, onTap: () => Navigator.pop(ctx, true))),
      ]),
    ]);
  });
  return result ?? false;
}

/// Reusable delete action: opens a confirmation sheet, then runs [onDelete].
/// Renders a danger [Btn] or, with [iconOnly], a compact round danger button.
class DeleteItemButton extends StatelessWidget {
  final String label;
  final String title;
  final String message;
  final FutureOr<void> Function() onDelete;
  final bool small;
  final bool block;
  final bool iconOnly;

  const DeleteItemButton({
    super.key,
    this.label = 'Delete',
    required this.title,
    required this.message,
    required this.onDelete,
    this.small = false,
    this.block = false,
    this.iconOnly = false,
  });

  Future<void> _confirmAndDelete(BuildContext context) async {
    final confirmed = await confirmDeleteItem(context, title: title, message: message);
    if (confirmed) await onDelete();
  }

  @override
  Widget build(BuildContext context) {
    if (!iconOnly) {
      return Btn(
        label: label,
        kind: 'danger',
        icon: Icons.delete_outline_rounded,
        small: small,
        block: block,
        onTap: () => _confirmAndDelete(context),
      );
    }
    final c = context.c;
    final size = small ? 38.0 : 50.0;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: () => _confirmAndDelete(context),
        borderRadius: BorderRadius.circular(small ? 12 : 16),
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(color: c.dangerSoft, borderRadius: BorderRadius.circular(small ? 12 : 16)),
          child: Icon(Icons.delete_outline_rounded, size: small ? 17 : 20, color: c.danger),
        ),
      ),
    );
  }
}
