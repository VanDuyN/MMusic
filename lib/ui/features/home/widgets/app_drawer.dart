import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/catalogue_view_model.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/profile/view/profile_view.dart';

class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isLoggedIn = ref.watch(
      sessionViewModelProvider.select((session) => session.isLoggedIn),
    );
    return Drawer(
      backgroundColor: TColor.bg,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          SizedBox(
            height: 280,
            child: DrawerHeader(
              decoration: BoxDecoration(
                color: TColor.primaryText.withValues(alpha: 0.07),
              ),
              child: Column(
                children: [
                  Image.asset(
                    'assets/img/logo_app.png',
                    width: MediaQuery.sizeOf(context).width * 0.30,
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
              label: 'Thông tin cá nhân',
              onTap: () => Navigator.of(context)
                ..pop()
                ..push(
                  MaterialPageRoute<void>(builder: (_) => const ProfileView()),
                ),
            ),
            Divider(color: TColor.primary.withValues(alpha: 0.3), indent: 70),
            _DrawerItem(
              icon: Icons.logout,
              label: 'Đăng xuất',
              onTap: () {
                final session = ref.read(sessionViewModelProvider.notifier);
                Navigator.of(context).pop();
                session.logout();
              },
            ),
            Divider(
              color: TColor.primaryText.withValues(alpha: 0.3),
              indent: 70,
            ),
          ] else
            _DrawerItem(
              icon: Icons.person,
              label: 'Đăng nhập',
              onTap: () => Navigator.of(context)
                ..pop()
                ..push(
                  MaterialPageRoute<void>(builder: (_) => const LoginView()),
                ),
            ),
        ],
      ),
    );
  }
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
      leading: Icon(icon, color: TColor.primary, size: 24),
      title: Text(
        label,
        style: TextStyle(
          color: TColor.primaryText.withValues(alpha: 0.9),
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
          (catalogue.songs.length, 'Bài hát'),
          (catalogue.albums.length, 'Album'),
          (catalogue.artists.length, 'Nghệ sĩ'),
        ])
          Text(
            '$count\n$label',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0xffC1C0C0), fontSize: 13),
          ),
      ],
    );
  }
}
