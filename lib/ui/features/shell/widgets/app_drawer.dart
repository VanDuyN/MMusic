import 'package:flutter/material.dart';
import 'package:mmusic/data/repositories/auth_repository.dart';
import 'package:mmusic/data/repositories/catalog_repository.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/features/auth/view/login_view.dart';
import 'package:mmusic/ui/features/profile/view/profile_view.dart';
import 'package:provider/provider.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthRepository>();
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
          if (auth.isLoggedIn) ...[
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
                Navigator.of(context).pop();
                auth.logout();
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
class _CatalogueSize extends StatefulWidget {
  const _CatalogueSize();

  @override
  State<_CatalogueSize> createState() => _CatalogueSizeState();
}

class _CatalogueSizeState extends State<_CatalogueSize> {
  late final Future<List<int>> _counts = _load(
    context.read<CatalogRepository>(),
  );

  static Future<List<int>> _load(CatalogRepository catalog) async {
    final (songs, albums, artists) = await (
      catalog.songs(),
      catalog.albums(),
      catalog.artists(),
    ).wait;
    return [songs.length, albums.length, artists.length];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _counts,
      builder: (context, snapshot) {
        final counts = snapshot.data;
        if (counts == null) return const SizedBox.shrink();
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            for (final (index, label) in const [
              'Bài hát',
              'Album',
              'Nghệ sĩ',
            ].indexed)
              Text(
                '${counts[index]}\n$label',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xffC1C0C0), fontSize: 13),
              ),
          ],
        );
      },
    );
  }
}
