import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';
import 'package:mmusic/ui/core/widgets/name_dialog.dart';
import 'package:mmusic/ui/features/profile/view_model/profile_view_model.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionViewModelProvider).user;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppColors.lightGray),
        title: FittedBox(
          child: Text(
            context.l10n.profile,
            style: const TextStyle(
              color: AppColors.accent,
              fontSize: 27,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
      // The session can end while this screen is open.
      body: user == null
          ? Center(
              child: Text(
                context.l10n.notLoggedIn,
                style: const TextStyle(color: AppColors.lightGray),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 120,
                    backgroundColor: AppColors.primary,
                    child: ClipOval(
                      child: Artwork(user.image, width: 240, height: 240),
                    ),
                  ),
                  const SizedBox(height: 40),
                  _InfoRow(
                    icon: Icons.person_outline,
                    text: user.name,
                    editLabel: context.l10n.changeName,
                    onEdit: () => showDialog<void>(
                      context: context,
                      builder: (_) => NameDialog(
                        title: context.l10n.fullName,
                        label: context.l10n.fullName,
                        initialName: user.name,
                        emptyMessage: context.l10n.nameRequired,
                        maxLength: 60,
                        textCapitalization: TextCapitalization.words,
                        onSave: ref.read(renameProvider),
                      ),
                    ),
                  ),
                  _InfoRow(icon: Icons.mail_outline, text: user.email),
                  _InfoRow(
                    icon: Icons.lock_outline,
                    text: context.l10n.password,
                    editLabel: context.l10n.changePassword,
                    onEdit: () => context.go(Routes.changePassword),
                  ),
                  _InfoRow(
                    icon: Icons.delete_outline,
                    text: context.l10n.deleteAccount,
                    editLabel: context.l10n.deleteAccount,
                    editIcon: Icons.chevron_right,
                    onEdit: () => context.go(Routes.deleteAccount),
                  ),
                ],
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.text,
    this.editLabel,
    this.editIcon = Icons.edit_outlined,
    this.onEdit,
  });

  final IconData icon;
  final String text;

  /// Set both for something the user can change: the row then opens the editor.
  final String? editLabel;
  final IconData editIcon;
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Material(
        color: AppColors.darkGray,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onEdit,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            child: Row(
              children: [
                Icon(icon, color: AppColors.textSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    text,
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.lightGray,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (onEdit != null)
                  Icon(
                    editIcon,
                    size: 20,
                    color: AppColors.textSecondary,
                    semanticLabel: editLabel,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
