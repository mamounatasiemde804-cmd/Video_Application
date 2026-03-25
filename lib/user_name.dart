class User {
  final String id;
  final String email;
  final String token; // Le jeton pour accéder aux vidéos

  User({required this.id, required this.email, required this.token});

  // Pour transformer le JSON reçu du serveur en objet Dart
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      token: json['token'],
    );
  }
}
