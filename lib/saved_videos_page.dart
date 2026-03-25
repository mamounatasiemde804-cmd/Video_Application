import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'video_player_page.dart';

class SavedVideosPage extends StatelessWidget {
  const SavedVideosPage({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0F),
        elevation: 0,
        leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Vidéos sauvegardées',
            style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700)),
      ),
      body: uid.isEmpty
          ? const Center(
              child:
                  Text('Non connecté', style: TextStyle(color: Colors.white38)))
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .doc(uid)
                  .collection('saved')
                  .orderBy('savedAt', descending: true)
                  .snapshots(),
              builder: (context, AsyncSnapshot<QuerySnapshot> snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(
                      child:
                          CircularProgressIndicator(color: Color(0xFFE50914)));
                }
                if (!snap.hasData || snap.data!.docs.isEmpty) {
                  return Center(
                      child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                        Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                                color: const Color(0xFFE50914).withOpacity(0.1),
                                shape: BoxShape.circle),
                            child: const Icon(Icons.bookmark_border_rounded,
                                color: Color(0xFFE50914), size: 34)),
                        const SizedBox(height: 16),
                        const Text('Aucune vidéo sauvegardée',
                            style: TextStyle(
                                color: Colors.white60,
                                fontSize: 16,
                                fontWeight: FontWeight.w500)),
                        const SizedBox(height: 8),
                        const Text('Appuyez sur 🔖 pour sauvegarder une vidéo',
                            style:
                                TextStyle(color: Colors.white30, fontSize: 13)),
                      ]));
                }

                final docs = snap.data!.docs;
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final data = Map<String, dynamic>.from(
                        docs[i].data() as Map<String, dynamic>);
                    final isAsset = data['source'] == 'asset';
                    final cat = data['category'] as String? ?? '';
                    return GestureDetector(
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => VideoPlayerPage(
                                  videoData: data, videoId: docs[i].id))),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: const Color(0xFF141420),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                                color: Colors.white.withOpacity(0.06))),
                        child: Row(children: [
                          ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                  width: 80,
                                  height: 60,
                                  color: const Color(0xFF1E1E2E),
                                  child: Center(
                                      child: Icon(
                                          cat == 'Danse'
                                              ? Icons.music_note_rounded
                                              : cat == 'Informatique'
                                                  ? Icons.computer_rounded
                                                  : Icons.movie_outlined,
                                          color: const Color(0xFFE50914)
                                              .withOpacity(0.5),
                                          size: 28)))),
                          const SizedBox(width: 14),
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
                                const SizedBox(height: 6),
                                Row(children: [
                                  Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                          color: const Color(0xFF2471A3)
                                              .withOpacity(0.15),
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                      child: const Text('Sauvegardée',
                                          style: TextStyle(
                                              color: Color(0xFF2471A3),
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600))),
                                  const SizedBox(width: 8),
                                  if (data['duration'] != null &&
                                      data['duration'].toString().isNotEmpty)
                                    Text(data['duration'],
                                        style: const TextStyle(
                                            color: Colors.white30,
                                            fontSize: 11)),
                                ]),
                              ])),
                          const Icon(Icons.play_circle_outline_rounded,
                              color: Color(0xFFE50914), size: 28),
                        ]),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
