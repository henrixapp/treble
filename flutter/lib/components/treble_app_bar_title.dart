import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/classical_bloc.dart';
import '../theme/app_theme.dart';
import 'treble_logo.dart';

/// Prompts the user to confirm ending an active local match and, if confirmed,
/// aborts the match and returns to the home screen.
Future<void> confirmAndEndLocalMatch(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('End current match?'),
        content: const Text(
          'Ending this match early will discard uncompleted leg progress. This action cannot be undone.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.accentCoral,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('End Match'),
          ),
        ],
      );
    },
  );

  if (confirmed == true && context.mounted) {
    context.read<ClassicalBloc>().add(GameAborted());
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

/// Navigates to the home screen, prompting for confirmation if a local match
/// is currently active.
Future<void> navigateHomeWithConfirmation(BuildContext context) async {
  ClassicalBloc? classicalBloc;
  try {
    classicalBloc = context.read<ClassicalBloc>();
  } catch (_) {
    classicalBloc = null;
  }

  final state = classicalBloc?.state;
  final isLocalMatchActive =
      state is ClassicalInProgress || state is ClassicalLeg;

  if (isLocalMatchActive) {
    await confirmAndEndLocalMatch(context);
  } else {
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

/// Consistent AppBar title displaying the Treble logo next to the page title.
///
/// Tapping the logo/title navigates to the home screen, prompting to quit if
/// a match is currently in progress.
class TrebleAppBarTitle extends StatelessWidget {
  final String? title;
  final Widget? titleWidget;
  final VoidCallback? onTap;

  const TrebleAppBarTitle({
    super.key,
    this.title,
    this.titleWidget,
    this.onTap,
  }) : assert(
         title != null || titleWidget != null,
         'Either title or titleWidget must be provided.',
       );

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: 'Home',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap ?? () => navigateHomeWithConfirmation(context),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const TrebleLogo(size: 32, showBadge: true),
                const SizedBox(width: 10),
                Flexible(
                  child:
                      titleWidget ??
                      Text(
                        title!,
                        overflow: TextOverflow.ellipsis,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
