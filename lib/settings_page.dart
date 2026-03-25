import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _autoPlay = true;
  bool _downloadOnWifi = true;
  String _videoQuality = 'HD (720p)';

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0F),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Paramètres',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700)),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // ── Compte ──
          _sectionTitle('Compte'),
          _infoTile(
            icon: Icons.person_outline_rounded,
            title: 'Email',
            subtitle: user?.email ?? 'Non connecté',
          ),
          _infoTile(
            icon: Icons.verified_user_outlined,
            title: 'Email vérifié',
            subtitle: user?.emailVerified == true ? 'Oui ✅' : 'Non ❌',
          ),
          const SizedBox(height: 24),

          // ── Lecture ──
          _sectionTitle('Lecture'),
          _switchTile(
            icon: Icons.play_circle_outline_rounded,
            title: 'Lecture automatique',
            subtitle: 'Lancer la vidéo automatiquement',
            value: _autoPlay,
            onChanged: (v) => setState(() => _autoPlay = v),
          ),
          _dropdownTile(
            icon: Icons.hd_outlined,
            title: 'Qualité vidéo',
            subtitle: _videoQuality,
            options: ['Auto', 'SD (360p)', 'HD (720p)', 'Full HD (1080p)'],
            onChanged: (v) => setState(() => _videoQuality = v!),
          ),
          const SizedBox(height: 24),

          // ── Notifications ──
          _sectionTitle('Notifications'),
          _switchTile(
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Recevoir des alertes',
            value: _notificationsEnabled,
            onChanged: (v) => setState(() => _notificationsEnabled = v),
          ),
          const SizedBox(height: 24),

          // ── Données ──
          _sectionTitle('Données'),
          _switchTile(
            icon: Icons.wifi_outlined,
            title: 'Télécharger via Wi-Fi',
            subtitle: 'Uniquement sur Wi-Fi',
            value: _downloadOnWifi,
            onChanged: (v) => setState(() => _downloadOnWifi = v),
          ),
          _actionTile(
            icon: Icons.delete_outline_rounded,
            title: 'Vider le cache',
            subtitle: 'Libérer de l\'espace',
            onTap: () => _showConfirmDialog(
              'Vider le cache',
              'Voulez-vous vider le cache de l\'application ?',
              () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Cache vidé !')),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // ── À propos ──
          _sectionTitle('À propos'),
          _infoTile(
            icon: Icons.info_outline_rounded,
            title: 'Version',
            subtitle: '1.0.0',
          ),
          _infoTile(
            icon: Icons.code_rounded,
            title: 'Technologie',
            subtitle: 'Flutter + Firebase',
          ),
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: const Color(0xFFE50914),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(title,
              style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2)),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    String? subtitle,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF141420),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFE50914).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFFE50914), size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w500)),
                  if (subtitle != null)
                    Text(subtitle,
                        style: const TextStyle(
                            color: Colors.white38, fontSize: 12)),
                ],
              ),
            ),
            if (trailing != null) trailing,
          ],
        ),
      ),
    );
  }

  Widget _infoTile(
      {required IconData icon,
      required String title,
      required String subtitle}) {
    return _tile(icon: icon, title: title, subtitle: subtitle);
  }

  Widget _switchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return _tile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFFE50914),
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return _tile(
      icon: icon,
      title: title,
      subtitle: subtitle,
      onTap: onTap,
      trailing: const Icon(Icons.chevron_right_rounded,
          color: Colors.white24, size: 20),
    );
  }

  Widget _dropdownTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF141420),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: const Color(0xFFE50914).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFFE50914), size: 20),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w500)),
          ),
          DropdownButton<String>(
            value: subtitle,
            dropdownColor: const Color(0xFF141420),
            style: const TextStyle(color: Colors.white70, fontSize: 13),
            underline: const SizedBox(),
            icon: const Icon(Icons.expand_more_rounded,
                color: Colors.white38, size: 18),
            items: options
                .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                .toList(),
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmDialog(
      String title, String message, VoidCallback onConfirm) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141420),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(message, style: const TextStyle(color: Colors.white60)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child:
                const Text('Annuler', style: TextStyle(color: Colors.white38)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Confirmer',
                style: TextStyle(color: Color(0xFFE50914))),
          ),
        ],
      ),
    );
    if (ok == true) onConfirm();
  }
}
