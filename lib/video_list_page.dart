import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'video_player_page.dart';
import 'profile_page.dart';
import 'settings_page.dart';

// ══════════════════════════════════════
//  EMAIL ADMIN — seul cet utilisateur
//  peut ajouter des vidéos
// ══════════════════════════════════════
const String kAdminEmail = 'mamounatasiemde804@gmail.com';

const List<String> kCategories = ['Tous', 'Danse', 'musique', 'Galerie'];

final List<Map<String, dynamic>> localAssetVideos = [
  {
    'title': 'Danse 1',
    'videoUrl': 'assets/videos/video1.mp4',
    'description': 'Vidéo de danse 1',
    'duration': '00:55',
    'category': 'Danse',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'Danse 2',
    'videoUrl': 'assets/videos/video2.mp4',
    'description': 'Vidéo de danse 2',
    'duration': '01:03',
    'category': 'Danse',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'Danse 3',
    'videoUrl': 'assets/videos/video3.mp4',
    'description': 'Vidéo de danse 3',
    'duration': '00:20',
    'category': 'Danse',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'only one 1',
    'videoUrl': 'assets/videos/video4.mp4',
    'description': "video de goulam",
    'duration': '00:20',
    'category': 'musique',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'musique 2',
    'videoUrl': 'assets/videos/video5.mp4',
    'description': 'Ramadan',
    'duration': '00:13',
    'category': 'musique',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'conseil ',
    'videoUrl': 'assets/videos/video6.mp4',
    'description': 'conseil',
    'duration': '00:42',
    'category': 'vie',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'Danse ',
    'videoUrl': 'assets/videos/video7.mp4',
    'description': 'Vidéo de danse',
    'duration': '00:18',
    'category': 'Danse',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'Danse 2',
    'videoUrl': 'assets/videos/video8.mp4',
    'description': 'Vidéo de danse 2',
    'duration': '00:47',
    'category': 'Danse',
    'views': 0,
    'source': 'asset'
  },
  {
    'title': 'only one 1',
    'videoUrl': 'assets/videos/video9.mp4',
    'description': "video de goulam",
    'duration': '00:20',
    'category': 'musique',
    'views': 0,
    'source': 'asset'
  },
];

class VideoListPage extends StatefulWidget {
  const VideoListPage({super.key});
  @override
  State<VideoListPage> createState() => _VideoListPageState();
}

class _VideoListPageState extends State<VideoListPage> {
  int _selectedIndex = 0;
  String _searchQuery = '';
  String _selectedCat = 'Tous';
  final _searchCtrl = TextEditingController();
  final List<Map<String, dynamic>> _galleryVideos = [];

  // ── Vérification admin ──
  bool get _isAdmin {
    final user = FirebaseAuth.instance.currentUser;
    return user?.email == kAdminEmail;
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickVideo() async {
    // Double sécurité : vérifier encore ici
    if (!_isAdmin) return;

    final picker = ImagePicker();
    final XFile? file = await picker.pickVideo(source: ImageSource.gallery);
    if (file != null) {
      setState(() => _galleryVideos.add({
            'title': file.name.replaceAll(RegExp(r'\.[^.]+$'), ''),
            'videoUrl': file.path,
            'description': 'Vidéo galerie',
            'duration': '',
            'category': 'Galerie',
            'views': 0,
            'source': 'file',
          }));
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Row(children: [
            Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Text('Vidéo ajoutée !'),
          ]),
          backgroundColor: const Color(0xFF1DB954),
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ));
    }
  }

  List<Map<String, dynamic>> get _filteredLocal {
    return [...localAssetVideos, ..._galleryVideos].where((v) {
      final catOk = _selectedCat == 'Tous' || v['category'] == _selectedCat;
      final qOk = _searchQuery.isEmpty ||
          (v['title'] ?? '').toLowerCase().contains(_searchQuery);
      return catOk && qOk;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: IndexedStack(
        index: _selectedIndex,
        children: [_buildHomeTab(), _buildSearchTab(), const ProfilePage()],
      ),
      bottomNavigationBar: _buildBottomNav(),
      // ── Bouton + visible UNIQUEMENT pour l'admin ──
      floatingActionButton: (_selectedIndex == 0 && _isAdmin)
          ? FloatingActionButton(
              onPressed: _pickVideo,
              backgroundColor: const Color(0xFFE50914),
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F0F1A),
        border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.07), width: 1)),
      ),
      child: SafeArea(
          child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
          _navItem(0, Icons.play_circle_outline_rounded,
              Icons.play_circle_rounded, 'Vidéos'),
          _navItem(1, Icons.search_rounded, Icons.search_rounded, 'Recherche'),
          _navItem(
              2, Icons.person_outline_rounded, Icons.person_rounded, 'Profil'),
        ]),
      )),
    );
  }

  Widget _navItem(int index, IconData icon, IconData activeIcon, String label) {
    final isActive = _selectedIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? const Color(0xFFE50914).withOpacity(0.15)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(isActive ? activeIcon : icon,
              color: isActive ? const Color(0xFFE50914) : Colors.white38,
              size: 24),
          const SizedBox(height: 4),
          Text(label,
              style: TextStyle(
                color: isActive ? const Color(0xFFE50914) : Colors.white38,
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w400,
              )),
        ]),
      ),
    );
  }

  // ══════════════════════════════════════
  //  ONGLET ACCUEIL
  // ══════════════════════════════════════
  Widget _buildHomeTab() {
    return CustomScrollView(slivers: [
      _buildAppBar(),
      SliverToBoxAdapter(child: _buildCategoryFilter()),
      SliverToBoxAdapter(child: _buildSectionLabel('🎬 Mes vidéos')),
      SliverToBoxAdapter(child: _buildLocalGrid()),
      SliverToBoxAdapter(child: _buildSectionLabel('🌐 En ligne')),
      _buildFirebaseGrid(),

      // ── Bouton Ajouter visible UNIQUEMENT pour l'admin ──
      if (_isAdmin)
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            child: GestureDetector(
              onTap: _pickVideo,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF141420),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                      color: const Color(0xFFE50914).withOpacity(0.3)),
                ),
                child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add_circle_outline_rounded,
                          color: Color(0xFFE50914), size: 20),
                      SizedBox(width: 8),
                      Text('Ajouter depuis la galerie',
                          style: TextStyle(
                              color: Color(0xFFE50914),
                              fontWeight: FontWeight.w600,
                              fontSize: 14)),
                    ]),
              ),
            ),
          ),
        )
      else
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
    ]);
  }

  SliverAppBar _buildAppBar() {
    return SliverAppBar(
      floating: true,
      pinned: true,
      backgroundColor: const Color(0xFF0A0A0F),
      elevation: 0,
      title: Row(children: [
        Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
                color: const Color(0xFFE50914),
                borderRadius: BorderRadius.circular(9)),
            child: const Icon(Icons.play_arrow_rounded,
                color: Colors.white, size: 22)),
        const SizedBox(width: 10),
        const Text('VideoApp',
            style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                letterSpacing: 1)),
      ]),
      actions: [
        // Badge ADMIN visible uniquement pour vous
        if (_isAdmin)
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFE50914).withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
              border:
                  Border.all(color: const Color(0xFFE50914).withOpacity(0.4)),
            ),
            child: const Center(
              child: Text('ADMIN',
                  style: TextStyle(
                      color: Color(0xFFE50914),
                      fontSize: 9,
                      fontWeight: FontWeight.w800)),
            ),
          ),
        IconButton(
          icon: const Icon(Icons.settings_outlined, color: Colors.white70),
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const SettingsPage())),
        ),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    return SizedBox(
        height: 48,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          itemCount: kCategories.length,
          itemBuilder: (context, i) {
            final cat = kCategories[i];
            final isSelected = _selectedCat == cat;
            return GestureDetector(
              onTap: () => setState(() => _selectedCat = cat),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFFE50914)
                      : const Color(0xFF141420),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                      color: isSelected
                          ? const Color(0xFFE50914)
                          : Colors.white.withOpacity(0.1)),
                ),
                child: Text(cat,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white54,
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w400,
                    )),
              ),
            );
          },
        ));
  }

  Widget _buildSectionLabel(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 10),
      child: Row(children: [
        Container(
            width: 3,
            height: 18,
            decoration: BoxDecoration(
                color: const Color(0xFFE50914),
                borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700)),
      ]),
    );
  }

  Widget _buildLocalGrid() {
    final videos = _filteredLocal;
    if (videos.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
              color: const Color(0xFF141420),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.06))),
          child: const Center(
              child: Text('Aucune vidéo dans cette catégorie',
                  style: TextStyle(color: Colors.white38, fontSize: 13))),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.72),
      itemCount: videos.length,
      itemBuilder: (context, i) => _buildVideoCard(videos[i]),
    );
  }

  Widget _buildFirebaseGrid() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('videos')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snap) {
        if (snap.connectionState == ConnectionState.waiting) {
          return const SliverToBoxAdapter(
              child: Center(
                  child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                          color: Color(0xFFE50914)))));
        }
        if (!snap.hasData || snap.data!.docs.isEmpty) {
          return SliverToBoxAdapter(
              child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                  color: const Color(0xFF141420),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.06))),
              child: const Center(
                  child: Text('Aucune vidéo en ligne',
                      style: TextStyle(color: Colors.white38, fontSize: 13))),
            ),
          ));
        }
        final docs = snap.data!.docs.where((doc) {
          final d = doc.data() as Map<String, dynamic>;
          return _selectedCat == 'Tous' ||
              (d['category'] ?? '') == _selectedCat;
        }).toList();
        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.72),
            delegate: SliverChildBuilderDelegate(
              (context, i) {
                final data = Map<String, dynamic>.from(
                    docs[i].data() as Map<String, dynamic>);
                data['source'] = 'network';
                data['id'] = docs[i].id;
                return _buildVideoCard(data);
              },
              childCount: docs.length,
            ),
          ),
        );
      },
    );
  }

  Widget _buildVideoCard(Map<String, dynamic> data) {
    final isFile = data['source'] == 'file';
    final isAsset = data['source'] == 'asset';
    final cat = data['category'] as String? ?? '';
    final badgeBg = isFile
        ? const Color(0xFF1DB954)
        : isAsset
            ? const Color(0xFFE50914)
            : Colors.blue;
    final badgeTxt = isFile
        ? 'GALERIE'
        : isAsset
            ? 'APP'
            : 'NET';

    return GestureDetector(
      onTap: () {
        if (data['id'] != null) {
          FirebaseFirestore.instance
              .collection('videos')
              .doc(data['id'] as String)
              .update({'views': FieldValue.increment(1)});
        }
        Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => VideoPlayerPage(
                  videoData: data, videoId: data['id'] as String? ?? ''),
            ));
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF141420),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
              flex: 6,
              child: Stack(children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(14)),
                  child: Container(
                      width: double.infinity,
                      color: const Color(0xFF1E1E2E),
                      child: Center(
                          child: Icon(
                              cat == 'Danse'
                                  ? Icons.music_note_rounded
                                  : cat == 'Informatique'
                                      ? Icons.computer_rounded
                                      : Icons.movie_outlined,
                              color: const Color(0xFFE50914).withOpacity(0.35),
                              size: 38))),
                ),
                Center(
                    child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.55),
                            shape: BoxShape.circle,
                            border:
                                Border.all(color: Colors.white54, width: 1.5)),
                        child: const Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 24))),
                Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(6)),
                        child: Text(badgeTxt,
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.w800)))),
                if (data['duration'] != null &&
                    data['duration'].toString().isNotEmpty)
                  Positioned(
                      bottom: 6,
                      right: 6,
                      child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                              color: Colors.black87,
                              borderRadius: BorderRadius.circular(5)),
                          child: Text(data['duration'],
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600)))),
              ])),
          Expanded(
              flex: 4,
              child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(data['title'] ?? 'Sans titre',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w600),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis),
                        const Spacer(),
                        Row(children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 7, vertical: 2),
                            decoration: BoxDecoration(
                              color: cat == 'Danse'
                                  ? Colors.purple.withOpacity(0.2)
                                  : cat == 'Informatique'
                                      ? Colors.blue.withOpacity(0.2)
                                      : Colors.green.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(cat,
                                style: TextStyle(
                                  color: cat == 'Danse'
                                      ? Colors.purpleAccent
                                      : cat == 'Informatique'
                                          ? Colors.lightBlue
                                          : Colors.greenAccent,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                )),
                          ),
                          const Spacer(),
                          const Icon(Icons.remove_red_eye_outlined,
                              color: Colors.white24, size: 12),
                          const SizedBox(width: 3),
                          Text('${data['views'] ?? 0}',
                              style: const TextStyle(
                                  color: Colors.white24, fontSize: 11)),
                        ]),
                      ]))),
        ]),
      ),
    );
  }

  // ══════════════════════════════════════
  //  ONGLET RECHERCHE
  // ══════════════════════════════════════
  Widget _buildSearchTab() {
    return Column(children: [
      SafeArea(
          child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Rechercher',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
                color: const Color(0xFF141420),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white.withOpacity(0.08))),
            child: TextField(
              controller: _searchCtrl,
              style: const TextStyle(color: Colors.white),
              onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
              decoration: const InputDecoration(
                  hintText: 'Titre de la vidéo...',
                  hintStyle: TextStyle(color: Colors.white30),
                  prefixIcon: Icon(Icons.search_rounded, color: Colors.white30),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 14)),
            ),
          ),
        ]),
      )),
      const SizedBox(height: 16),
      Expanded(
          child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          ...[...localAssetVideos, ..._galleryVideos]
              .where((v) =>
                  _searchQuery.isEmpty ||
                  (v['title'] ?? '').toLowerCase().contains(_searchQuery))
              .map(_buildSearchItem),
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance.collection('videos').snapshots(),
            builder: (context, AsyncSnapshot<QuerySnapshot> snap) {
              if (!snap.hasData) return const SizedBox();
              return Column(
                  children: snap.data!.docs.where((doc) {
                final d = doc.data() as Map<String, dynamic>;
                return _searchQuery.isEmpty ||
                    (d['title'] ?? '').toLowerCase().contains(_searchQuery);
              }).map((doc) {
                final d = Map<String, dynamic>.from(
                    doc.data() as Map<String, dynamic>);
                d['source'] = 'network';
                d['id'] = doc.id;
                return _buildSearchItem(d);
              }).toList());
            },
          ),
        ],
      )),
    ]);
  }

  Widget _buildSearchItem(Map<String, dynamic> data) {
    final isFile = data['source'] == 'file';
    final isAsset = data['source'] == 'asset';
    final cat = data['category'] as String? ?? '';
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => VideoPlayerPage(
                videoData: data, videoId: data['id'] as String? ?? ''),
          )),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: const Color(0xFF141420),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.06))),
        child: Row(children: [
          ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                  width: 72,
                  height: 54,
                  color: const Color(0xFF1E1E2E),
                  child: Center(
                      child: Icon(
                          cat == 'Danse'
                              ? Icons.music_note_rounded
                              : cat == 'Informatique'
                                  ? Icons.computer_rounded
                                  : Icons.movie_outlined,
                          color: const Color(0xFFE50914).withOpacity(0.5),
                          size: 26)))),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(data['title'] ?? 'Sans titre',
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: isFile
                            ? const Color(0xFF1DB954).withOpacity(0.15)
                            : isAsset
                                ? const Color(0xFFE50914).withOpacity(0.15)
                                : Colors.blue.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4)),
                    child: Text(
                        isFile
                            ? 'Galerie'
                            : isAsset
                                ? 'App'
                                : 'En ligne',
                        style: TextStyle(
                            color: isFile
                                ? const Color(0xFF1DB954)
                                : isAsset
                                    ? const Color(0xFFE50914)
                                    : Colors.blue,
                            fontSize: 10,
                            fontWeight: FontWeight.w600))),
              ])),
          const Icon(Icons.play_circle_outline_rounded,
              color: Color(0xFFE50914), size: 28),
        ]),
      ),
    );
  }
}
