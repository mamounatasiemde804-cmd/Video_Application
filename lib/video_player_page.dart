import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';

class VideoPlayerPage extends StatefulWidget {
  final Map<String, dynamic> videoData;
  final String videoId;

  const VideoPlayerPage({
    super.key,
    required this.videoData,
    required this.videoId,
  });

  @override
  State<VideoPlayerPage> createState() => _VideoPlayerPageState();
}

class _VideoPlayerPageState extends State<VideoPlayerPage> {
  VideoPlayerController? _videoPlayerController;
  ChewieController? _chewieController;
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMsg = '';

  // ── États des boutons ──
  bool _isLiked = false;
  bool _isSaved = false;
  int _likesCount = 0;

  final _uid = FirebaseAuth.instance.currentUser?.uid ?? '';

  // ── ID unique pour chaque vidéo (Firebase ou local) ──
  // Si la vidéo est un asset local, on génère un ID à partir du titre
  String get _effectiveVideoId {
    if (widget.videoId.isNotEmpty) return widget.videoId;
    // Créer un ID stable basé sur le titre pour les assets locaux
    final title = (widget.videoData['title'] ?? 'video')
        .toString()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]'), '_');
    return 'local_$title';
  }

  @override
  void initState() {
    super.initState();
    _initPlayer();
    _loadStates();
  }

  // ══════════════════════════════════════
  //  LECTEUR VIDÉO
  // ══════════════════════════════════════
  Future<void> _initPlayer() async {
    final source = widget.videoData['source'] as String? ?? 'network';
    final videoUrl = widget.videoData['videoUrl'] as String? ?? '';

    if (videoUrl.isEmpty) {
      setState(() {
        _hasError = true;
        _errorMsg = 'URL introuvable';
        _isLoading = false;
      });
      return;
    }
    try {
      if (source == 'asset') {
        _videoPlayerController = VideoPlayerController.asset(videoUrl);
      } else if (source == 'file') {
        _videoPlayerController = VideoPlayerController.file(File(videoUrl));
      } else {
        _videoPlayerController =
            VideoPlayerController.networkUrl(Uri.parse(videoUrl));
      }
      await _videoPlayerController!.initialize();
      _chewieController = ChewieController(
        videoPlayerController: _videoPlayerController!,
        autoPlay: true,
        looping: false,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: const Color(0xFFE50914),
          handleColor: const Color(0xFFE50914),
          backgroundColor: Colors.white24,
          bufferedColor: Colors.white38,
        ),
        placeholder: Container(color: Colors.black),
        errorBuilder: (context, msg) => Center(
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            const Icon(Icons.error_outline, color: Color(0xFFE50914), size: 48),
            const SizedBox(height: 12),
            Text(msg,
                style: const TextStyle(color: Colors.white70),
                textAlign: TextAlign.center),
          ]),
        ),
      );
      setState(() => _isLoading = false);
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMsg = 'Impossible de charger la vidéo';
        _isLoading = false;
      });
    }
  }

  // ══════════════════════════════════════
  //  CHARGEMENT DES ÉTATS
  // ══════════════════════════════════════
  Future<void> _loadStates() async {
    if (_uid.isEmpty) return;
    try {
      final id = _effectiveVideoId;

      // Charger le nombre de likes depuis la collection 'video_likes'
      final likeDoc = await FirebaseFirestore.instance
          .collection('video_likes')
          .doc(id)
          .get();

      if (likeDoc.exists) {
        final data = likeDoc.data() as Map<String, dynamic>;
        final likes = data['likes'] as Map<String, dynamic>? ?? {};
        if (mounted)
          setState(() {
            _likesCount = likes.length;
            _isLiked = likes.containsKey(_uid);
          });
      }

      // Vérifier si sauvegardé
      final savedDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('saved')
          .doc(id)
          .get();
      if (mounted) setState(() => _isSaved = savedDoc.exists);
    } catch (e) {
      // Silencieux — pas bloquant
    }
  }

  // ══════════════════════════════════════
  //  ACTION : J'AIME
  // ══════════════════════════════════════
  Future<void> _toggleLike() async {
    if (_uid.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Connectez-vous pour aimer une vidéo'),
        backgroundColor: Colors.grey,
      ));
      return;
    }

    final id = _effectiveVideoId;

    // Mise à jour optimiste de l'UI
    final wasLiked = _isLiked;
    setState(() {
      _isLiked = !_isLiked;
      _likesCount += _isLiked ? 1 : -1;
      if (_likesCount < 0) _likesCount = 0;
    });

    try {
      final docRef =
          FirebaseFirestore.instance.collection('video_likes').doc(id);

      if (!wasLiked) {
        // Ajouter le like
        await docRef.set({
          'likes': {_uid: true},
          'videoTitle': widget.videoData['title'] ?? '',
          'videoSource': widget.videoData['source'] ?? '',
        }, SetOptions(merge: true));
      } else {
        // Retirer le like
        await docRef.update({
          'likes.$_uid': FieldValue.delete(),
        });
      }

      // Recharger le vrai compteur
      final updated = await docRef.get();
      if (updated.exists && mounted) {
        final data = updated.data() as Map<String, dynamic>;
        final likes = data['likes'] as Map<String, dynamic>? ?? {};
        setState(() {
          _likesCount = likes.length;
          _isLiked = likes.containsKey(_uid);
        });
      }
    } catch (e) {
      // Annuler si erreur
      if (mounted)
        setState(() {
          _isLiked = wasLiked;
          _likesCount += wasLiked ? 1 : -1;
          if (_likesCount < 0) _likesCount = 0;
        });
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          Icon(_isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
              color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Text(_isLiked ? 'Vous aimez cette vidéo !' : 'Like retiré'),
        ]),
        backgroundColor: _isLiked ? const Color(0xFFE50914) : Colors.grey[800],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  // ══════════════════════════════════════
  //  ACTION : SAUVEGARDER
  // ══════════════════════════════════════
  Future<void> _toggleSave() async {
    if (_uid.isEmpty) return;

    final id = _effectiveVideoId;
    final wasSaved = _isSaved;
    setState(() => _isSaved = !_isSaved);

    try {
      final savedRef = FirebaseFirestore.instance
          .collection('users')
          .doc(_uid)
          .collection('saved')
          .doc(id);

      if (!wasSaved) {
        await savedRef.set({
          'title': widget.videoData['title'] ?? '',
          'videoUrl': widget.videoData['videoUrl'] ?? '',
          'description': widget.videoData['description'] ?? '',
          'duration': widget.videoData['duration'] ?? '',
          'category': widget.videoData['category'] ?? '',
          'source': widget.videoData['source'] ?? 'network',
          'savedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await savedRef.delete();
      }
    } catch (e) {
      if (mounted) setState(() => _isSaved = wasSaved);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(children: [
          Icon(
              _isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              color: Colors.white,
              size: 16),
          const SizedBox(width: 8),
          Text(_isSaved ? 'Vidéo sauvegardée !' : 'Sauvegarde retirée'),
        ]),
        backgroundColor: _isSaved ? const Color(0xFF1A5276) : Colors.grey[800],
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  // ══════════════════════════════════════
  //  ACTION : PARTAGER
  // ══════════════════════════════════════
  Future<void> _share() async {
    final title = widget.videoData['title'] ?? 'Vidéo';
    final videoUrl = widget.videoData['videoUrl'] ?? '';
    final source = widget.videoData['source'] ?? 'network';

    String text;
    if (source == 'network' && videoUrl.isNotEmpty) {
      text = '🎬 $title\n🔗 $videoUrl\n\nRegardez cette vidéo sur VideoApp !';
    } else {
      text = '🎬 $title\n\nDisponible sur VideoApp !';
    }

    await Clipboard.setData(ClipboardData(text: text));

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: const Row(children: [
          Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
          SizedBox(width: 8),
          Text('Lien copié dans le presse-papiers !'),
        ]),
        backgroundColor: const Color(0xFF1E8449),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ));
    }
  }

  @override
  void dispose() {
    _videoPlayerController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  // ══════════════════════════════════════
  //  BUILD
  // ══════════════════════════════════════
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      body: SafeArea(
          child: Column(children: [
        _buildHeader(),
        _buildVideoPlayer(),
        Expanded(child: _buildVideoInfo()),
      ])),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(children: [
        IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        Expanded(
            child: Text(widget.videoData['title'] ?? 'Vidéo',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis)),
        _buildSourceBadge(widget.videoData['source'] ?? 'network'),
        const SizedBox(width: 8),
      ]),
    );
  }

  Widget _buildSourceBadge(String source) {
    final label = source == 'asset'
        ? 'APP'
        : source == 'file'
            ? 'GALERIE'
            : 'EN LIGNE';
    final color = source == 'asset'
        ? const Color(0xFFE50914)
        : source == 'file'
            ? const Color(0xFF1DB954)
            : Colors.blue;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.4))),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 10, fontWeight: FontWeight.w700)),
    );
  }

  Widget _buildVideoPlayer() {
    return Container(
      width: double.infinity,
      height: MediaQuery.of(context).size.width * 9 / 16,
      color: Colors.black,
      child: _isLoading
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFFE50914)))
          : _hasError
              ? _buildErrorWidget()
              : Chewie(controller: _chewieController!),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
              color: const Color(0xFFE50914).withOpacity(0.1),
              shape: BoxShape.circle),
          child: const Icon(Icons.error_outline_rounded,
              color: Color(0xFFE50914), size: 32)),
      const SizedBox(height: 12),
      Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(_errorMsg,
              style: const TextStyle(color: Colors.white60, fontSize: 13),
              textAlign: TextAlign.center)),
      const SizedBox(height: 16),
      TextButton.icon(
          onPressed: () {
            setState(() {
              _isLoading = true;
              _hasError = false;
            });
            _initPlayer();
          },
          icon: const Icon(Icons.refresh_rounded, color: Color(0xFFE50914)),
          label: const Text('Réessayer',
              style: TextStyle(color: Color(0xFFE50914)))),
    ]));
  }

  Widget _buildVideoInfo() {
    final data = widget.videoData;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Titre
        Text(data['title'] ?? 'Sans titre',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                height: 1.3)),
        const SizedBox(height: 12),

        // Stats
        Wrap(spacing: 12, runSpacing: 8, children: [
          if (data['views'] != null)
            _statChip(Icons.remove_red_eye_outlined, '${data['views']} vues'),
          if (_likesCount > 0)
            _statChip(Icons.thumb_up_rounded, '$_likesCount j\'aime'),
          if (data['duration'] != null &&
              data['duration'].toString().isNotEmpty)
            _statChip(Icons.access_time_rounded, data['duration']),
          if (data['category'] != null) _categoryChip(data['category']),
        ]),

        const SizedBox(height: 20),
        Container(height: 1, color: Colors.white.withOpacity(0.07)),
        const SizedBox(height: 20),

        // Description
        if (data['description'] != null &&
            data['description'].toString().isNotEmpty) ...[
          const Text('Description',
              style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Text(data['description'],
              style: const TextStyle(
                  color: Colors.white60, fontSize: 14, height: 1.6)),
          const SizedBox(height: 20),
        ],

        // Boutons d'action
        Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
              color: const Color(0xFF141420),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.07))),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
            // J'aime
            _actionButton(
              icon: _isLiked ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
              label: _likesCount > 0 ? '$_likesCount j\'aime' : "J'aime",
              color: _isLiked ? const Color(0xFFE50914) : Colors.white70,
              isActive: _isLiked,
              onTap: _toggleLike,
            ),
            Container(
                width: 1, height: 40, color: Colors.white.withOpacity(0.08)),
            // Sauvegarder
            _actionButton(
              icon: _isSaved
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              label: _isSaved ? 'Sauvegardé' : 'Sauvegarder',
              color: _isSaved ? const Color(0xFF2471A3) : Colors.white70,
              isActive: _isSaved,
              onTap: _toggleSave,
            ),
            Container(
                width: 1, height: 40, color: Colors.white.withOpacity(0.08)),
            // Partager
            _actionButton(
              icon: Icons.share_outlined,
              label: 'Partager',
              color: Colors.white70,
              isActive: false,
              onTap: _share,
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _actionButton({
    required IconData icon,
    required String label,
    required Color color,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
            color: isActive ? color.withOpacity(0.12) : Colors.transparent,
            borderRadius: BorderRadius.circular(12)),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child:
                  Icon(icon, color: color, size: 24, key: ValueKey(isActive))),
          const SizedBox(height: 5),
          Text(label,
              style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w400)),
        ]),
      ),
    );
  }

  Widget _statChip(IconData icon, String label) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, color: Colors.white38, size: 14),
      const SizedBox(width: 5),
      Text(label, style: const TextStyle(color: Colors.white38, fontSize: 13)),
    ]);
  }

  Widget _categoryChip(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          color: const Color(0xFFE50914).withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE50914).withOpacity(0.3))),
      child: Text(category,
          style: const TextStyle(
              color: Color(0xFFE50914),
              fontSize: 11,
              fontWeight: FontWeight.w600)),
    );
  }
}
