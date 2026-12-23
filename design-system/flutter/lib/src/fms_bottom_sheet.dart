import 'package:material_ui/material_ui.dart';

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
  double radius = 14,
}) {
  return showModalBottomSheet<int>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    constraints: const BoxConstraints(maxWidth: 460),
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(radius * 1.8)),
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
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              for (final (int i, FmsSheetAction action) in actions.indexed)
                _SheetRow(
                  action: action,
                  index: i,
                  radius: radius,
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
    required this.radius,
    required this.onTap,
  });

  final FmsSheetAction action;
  final int index;
  final double radius;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme c = Theme.of(context).colorScheme;

    // Rows arrive one after another while the sheet slides up.
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + index * 70),
      curve: Curves.easeOutCubic,
      builder: (BuildContext context, double t, Widget? child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 26 * (1 - t)),
          child: child,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(radius),
        onTap: onTap,
        child: SizedBox(
          height: 56,
          child: Row(
            children: [
              const SizedBox(width: 12),
              Icon(action.icon, size: 25, color: c.onSurface),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  action.label,
                  style: TextStyle(
                    color: c.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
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
