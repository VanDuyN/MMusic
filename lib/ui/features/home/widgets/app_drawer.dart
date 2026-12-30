import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mmusic/routing/routes.dart';
import 'package:mmusic/ui/core/l10n/l10n.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(
      sessionViewModelProvider.select((session) => session.isLoggedIn),
    );
    return Drawer(
      backgroundColor: AppColors.background,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 280,
            child: DrawerHeader(
              decoration: BoxDecoration(
                color: AppColors.text.withValues(alpha: 0.07),
              ),
              child: Column(
                children: [
                  // Shrinks on a wide screen, where the header is no taller.
                  Flexible(
                    child: Image.asset(
                      'assets/img/logo_app.png',
                      width: MediaQuery.sizeOf(context).width * 0.30,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const _CatalogueSize(),
                ],
              ),
            ),
          ),
          if (isLoggedIn) ...[
            _DrawerItem(
              icon: Icons.person,
              label: context.l10n.profile,
              onTap: () {
                Navigator.of(context).pop();
                context.go(Routes.profile);
              },
            ),
            Divider(
              color: AppColors.primary.withValues(alpha: 0.3),
              indent: 70,
            ),
            _DrawerItem(
              icon: Icons.logout,
              label: context.l10n.logOut,
              onTap: () => _logOut(context, ref),
            ),
            Divider(color: AppColors.text.withValues(alpha: 0.3), indent: 70),
          ] else
            _DrawerItem(
              icon: Icons.person,
              label: context.l10n.logIn,
              onTap: () {
                Navigator.of(context).pop();
                context.push<void>(Routes.login);
              },
            ),
        ],
      ),
    );
  }
}

Future<void> _logOut(BuildContext context, WidgetRef ref) async {
  final session = ref.read(sessionViewModelProvider.notifier);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(context.l10n.logOutQuestion),
      content: Text(context.l10n.logOutBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(context.l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(context.l10n.logOut),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  Navigator.of(context).pop();
  await session.logout();
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary, size: 24),
      title: Text(
        label,
        style: TextStyle(
          color: AppColors.text.withValues(alpha: 0.9),
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: onTap,
    );
  }
}

/// How much music the server has. Empty until it is known.
class _CatalogueSize extends ConsumerWidget {
  const _CatalogueSize();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalogue = ref.watch(catalogueViewModelProvider).value;
    if (catalogue == null) return const SizedBox.shrink();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        for (final (count, label) in [
          (catalogue.songs.length, context.l10n.songs),
          (catalogue.albums.length, context.l10n.albums),
          (catalogue.artists.length, context.l10n.artists),
        ])
          Flexible(
            child: Text(
              '$count\n$label',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}
