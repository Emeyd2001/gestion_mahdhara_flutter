class Mahdhara {
  final int id;
  final int nombreEleves;
  final String nom;
  final String adresse;
  final String telephone;
  final String email;
  final String description;
  final DateTime createdAt;

  Mahdhara({
    required this.id,
    required this.nombreEleves,
    required this.nom,
    required this.adresse,
    required this.telephone,
    required this.email,
    required this.description,
    required this.createdAt,
  });

  factory Mahdhara.fromJson(Map<String, dynamic> json) {
    return Mahdhara(
      id: json['id'],
      nombreEleves: json['nombre_eleves'] ?? 0,
      nom: json['nom'] ?? '',
      adresse: json['adresse'] ?? '',
      telephone: json['telephone'] ?? '',
      email: json['email'] ?? '',
      description: json['description'] ?? '',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
