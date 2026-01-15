class FraisFonctionnement {
  final int id;
  final int mahadaraId;
  final String mahadaraNom;
  final String typeFrais;
  final double montant;
  final String date;
  final String description;
  final String? recu;
  final String createdAt;

  FraisFonctionnement({
    required this.id,
    required this.mahadaraId,
    required this.mahadaraNom,
    required this.typeFrais,
    required this.montant,
    required this.date,
    required this.description,
    this.recu,
    required this.createdAt,
  });

  factory FraisFonctionnement.fromJson(Map<String, dynamic> json) {
    return FraisFonctionnement(
      id: json['id'],
      mahadaraId: json['mahadara'], // ✅ int
      mahadaraNom: json['mahadara_nom'] ?? '', // ✅ String
      typeFrais: json['type_frais'] ?? '',
      montant: double.parse(json['montant'].toString()),
      date: json['date'] ?? '',
      description: json['description'] ?? '',
      recu: json['recu'],
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mahadara': mahadaraId,
      'type_frais': typeFrais,
      'montant': montant,
      'date': date,
      'description': description,
    };
  }
}
