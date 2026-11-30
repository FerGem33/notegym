import 'package:final_proyect/app/routes.dart';
import 'package:final_proyect/app/theme/app_colors.dart';
import 'package:final_proyect/app/theme/app_dimens.dart';
import 'package:final_proyect/core/l10n_extension.dart';
import 'package:final_proyect/core/music/melody.dart';
import 'package:final_proyect/core/widgets/screen_body.dart';
import 'package:final_proyect/features/melody/domain/melody_catalog.dart';
import 'package:final_proyect/features/melody/presentation/melody_labels.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// The pieces bundled with the app. All are always open, and nothing about
/// them is read or saved, so there is no loading, empty or offline state.
class MelodyListScreen extends StatelessWidget {
  const MelodyListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.melodyTitle)),
      body: ScreenBody(
        children: [
          Text(l10n.melodyListIntro),
          const SizedBox(height: AppSpacing.md),
          for (final melody in MelodyCatalog.all) ...[
            _PieceCard(melody: melody),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
      ),
    );
  }
}

class _PieceCard extends StatelessWidget {
  const _PieceCard({required this.melody});

  final Melody melody;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Card(
          child: InkWell(
            onTap: () => context.push(Routes.melodyPiece(melody.id)),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.melodyPieceName(melody),
                          style: textTheme.titleSmall,
                        ),
                        Text(
                          l10n.melodyPieceCredit(melody),
                          style: textTheme.bodySmall,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.melodyPieceDetails(melody),
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(Icons.chevron_right, color: AppColors.accent),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
