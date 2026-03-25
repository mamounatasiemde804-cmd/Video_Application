import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'Login_page.dart';
import 'saved_videos_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141420),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Déconnexion', style: TextStyle(color: Colors.white)),
        content: const Text('Voulez-vous vraiment vous déconnecter ?',
            style: TextStyle(color: Colors.white60)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler',
                  style: TextStyle(color: Colors.white38))),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Déconnecter',
                  style: TextStyle(color: Color(0xFFE50914)))),
        ],
      ),
    );
    if (confirm == true) {
      await FirebaseAuth.instance.signOut();
      if (context.mounted) {
        Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => const LoginPage()),
            (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
          child: SafeArea(
              child: Column(children: [
        const SizedBox(height: 24),
        _buildAvatar(user),
        const SizedBox(height: 16),
        Text(
            user?.displayName ?? user?.email?.split('@').first ?? 'Utilisateur',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(user?.email ?? '',
            style: const TextStyle(color: Colors.white38, fontSize: 14)),
        const SizedBox(height: 28),
        _buildStatsRow(user),
        const SizedBox(height: 28),
        _buildMenu(context, user),
      ]))),
    ]);
  }

  Widget _buildAvatar(User? user) {
    return Stack(children: [
      Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                  colors: [Color(0xFFE50914), Color(0xFF8B0000)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight),
              boxShadow: [
                BoxShadow(
                    color: const Color(0xFFE50914).withOpacity(0.4),
                    blurRadius: 20,
                    spreadRadius: 2)
              ]),
          child: user?.photoURL != null
              ? ClipOval(
                  child: Image.network(user!.photoURL!, fit: BoxFit.cover))
              : Center(
                  child: Text(
                      (user?.displayName ?? user?.email ?? 'U')[0]
                          .toUpperCase(),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w700)))),
      Positioned(
          bottom: 0,
          right: 0,
          child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                  color: const Color(0xFF141420),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF0A0A0F), width: 2)),
              child: const Icon(Icons.edit_rounded,
                  color: Colors.white70, size: 13))),
    ]);
  }

  Widget _buildStatsRow(User? user) {
    return FutureBuilder<QuerySnapshot>(
      future: FirebaseFirestore.instance.collection('videos').get(),
      builder: (context, snap) {
        final totalVideos = snap.data?.docs.length ?? 0;
        final uid = user?.uid ?? '';
        return FutureBuilder<QuerySnapshot>(
          future: uid.isNotEmpty
              ? FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('saved')
                  .get()
              : null,
          builder: (context, savedSnap) {
            final savedCount = savedSnap.data?.docs.length ?? 0;
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(vertical: 16),
              decoration: BoxDecoration(
                  color: const Color(0xFF141420),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.07))),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _statItem(totalVideos.toString(), 'Vidéos'),
                    Container(width: 1, height: 30, color: Colors.white12),
                    _statItem(savedCount.toString(), 'Sauvegardées'),
                    Container(width: 1, height: 30, color: Colors.white12),
                    _statItem(
                        user?.emailVerified == true ? '✓' : '✗', 'Vérifié'),
                  ]),
            );
          },
        );
      },
    );
  }

  Widget _statItem(String value, String label) {
    return Column(children: [
      Text(value,
          style: const TextStyle(
              color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text(label, style: const TextStyle(color: Colors.white38, fontSize: 12)),
    ]);
  }

  Widget _buildMenu(BuildContext context, User? user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _sectionLabel('Mon compte'),
        _menuItem(
            icon: Icons.person_outline_rounded,
            label: 'Informations personnelles',
            subtitle: user?.email ?? '',
            onTap: () {}),
        // ── Vidéos sauvegardées ──
        _menuItem(
          icon: Icons.bookmark_rounded,
          label: 'Vidéos sauvegardées',
          subtitle: 'Voir mes vidéos favorites',
          iconColor: const Color(0xFF2471A3),
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => const SavedVideosPage())),
        ),
        _menuItem(
            icon: Icons.lock_outline_rounded,
            label: 'Sécurité & Mot de passe',
            onTap: () {}),
        const SizedBox(height: 20),
        _sectionLabel('Application'),
        _menuItem(
            icon: Icons.info_outline_rounded, label: 'À propos', onTap: () {}),
        _menuItem(
            icon: Icons.help_outline_rounded,
            label: 'Aide & Support',
            onTap: () {}),
        const SizedBox(height: 20),
        // ── Bouton déconnexion ──
        GestureDetector(
          onTap: () => _signOut(context),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
                color: const Color(0xFFE50914).withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: const Color(0xFFE50914).withOpacity(0.3))),
            child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.logout_rounded,
                      color: Color(0xFFE50914), size: 20),
                  SizedBox(width: 10),
                  Text('Se déconnecter',
                      style: TextStyle(
                          color: Color(0xFFE50914),
                          fontSize: 15,
                          fontWeight: FontWeight.w600)),
                ]),
          ),
        ),
        const SizedBox(height: 100),
      ]),
    );
  }

  Widget _sectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 1)),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required String label,
    String? subtitle,
    Color? iconColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
            color: const Color(0xFF141420),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.white.withOpacity(0.06))),
        child: Row(children: [
          Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                  color: (iconColor ?? Colors.white).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(icon, color: iconColor ?? Colors.white70, size: 20)),
          const SizedBox(width: 14),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500)),
                if (subtitle != null && subtitle.isNotEmpty)
                  Text(subtitle,
                      style:
                          const TextStyle(color: Colors.white38, fontSize: 12)),
              ])),
          const Icon(Icons.chevron_right_rounded,
              color: Colors.white24, size: 20),
        ]),
      ),
    );
  }
}
