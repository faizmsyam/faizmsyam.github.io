import 'package:material_ui/material_ui.dart';

import 'fms_theme.dart';

class FmsSheetAction {
  const FmsSheetAction(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// Action sheet from the bottom. Drag it down or tap outside to close.
/// Completes with the index of the picked action, or null.
Future<int?> showFmsSheet(
  BuildContext context, {
  required String title,
  required List<FmsSheetAction> actions,
  double? radius,
}) {
  final FmsTokens fms = FmsTokens.of(context);
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 460),
    backgroundColor: Theme.of(context).colorScheme.surface,
    barrierColor: Colors.black.withValues(alpha: fms.by(0.55, 0.4)),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(radius ?? fms.radius * fms.by(1.8, 2)),
      ),
    ),
    builder: (BuildContext context) {
      final ColorScheme c = Theme.of(context).colorScheme;

      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: Text(
                  title,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: fms.font(22),
                    fontWeight: fms.by(fms.heavy, fms.bold),
                  ),
                ),
              ),
              for (final (int i, FmsSheetAction action) in actions.indexed)
                _SheetRow(
                  action: action,
                  index: i,
                  onTap: () => Navigator.pop(context, i),
                ),
            ],
          ),
        ),
      );
    },
  );
}

class _SheetRow extends StatelessWidget {
  const _SheetRow({
    required this.action,
    required this.index,
    required this.onTap,
  });

  final FmsSheetAction action;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final FmsTokens fms = FmsTokens.of(context);
    final ColorScheme c = Theme.of(context).colorScheme;

    // Rows arrive one after another while the sheet slides up.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: fms.time(320 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, fms.by(26, 6) * (1 - t)),
          child: child,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(fms.radius),
        onTap: onTap,
        child: SizedBox(
          height: fms.buttonHeight + fms.by(8, 6),
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(action.icon, size: fms.by(25, 20), color: c.onSurface),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  action.label,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: fms.text,
                    fontWeight: fms.semi,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
