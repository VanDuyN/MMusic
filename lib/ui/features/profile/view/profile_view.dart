import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mmusic/ui/core/theme/app_colors.dart';
import 'package:mmusic/ui/core/view_models/session_view_model.dart';
import 'package:mmusic/ui/core/widgets/artwork.dart';

class ProfileView extends ConsumerWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionViewModelProvider).user;
    return Scaffold(
      backgroundColor: TColor.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: BackButton(color: TColor.lightGray),
        title: FittedBox(
          child: Text(
            'Thông tin cá nhân',
            style: TextStyle(
              color: TColor.primaryTextM,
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
                'Bạn chưa đăng nhập',
                style: TextStyle(color: TColor.lightGray),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 120,
                    backgroundColor: TColor.primary,
                    child: ClipOval(
                      child: Artwork(user.image, width: 240, height: 240),
                    ),
                  ),
                  const SizedBox(height: 40),
                  _InfoRow(icon: Icons.person_outline, text: user.name),
                  _InfoRow(icon: Icons.mail_outline, text: user.email),
                ],
              ),
            ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
      decoration: BoxDecoration(
        color: TColor.darkGray,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: TColor.lightGray.withValues(alpha: 0.5)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 18,
                color: TColor.lightGray,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
