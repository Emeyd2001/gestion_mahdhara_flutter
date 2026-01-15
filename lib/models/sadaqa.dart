class Sadaqa {
  final int id;
  final int parent;
  final int eleve;
  final String? eleveNom;
  final String? parentNom;
  final double montant;
  final String typePaiement;
  final String statut;
  final String? description;
  final String? moisConcerne;
  final String? datePaiement;

  Sadaqa({
    required this.id,
    required this.parent,
    required this.eleve,
    this.eleveNom,
    this.parentNom,
    required this.montant,
    required this.typePaiement,
    required this.statut,
    this.description,
    this.moisConcerne,
    this.datePaiement,
  });

  factory Sadaqa.fromJson(Map<String, dynamic> json) {
    return Sadaqa(
      id: json['id'],
      parent: json['parent'],
      eleve: json['eleve'],
      eleveNom: json['eleve_nom'],
      parentNom: json['parent_nom'],
      // ← Changement ici: parse la string en double
      montant: json['montant'] is String
          ? double.parse(json['montant'])
          : (json['montant'] as num).toDouble(),
      typePaiement: json['type_paiement'] ?? '',
      statut: json['statut'] ?? 'en_attente',
      description: json['description'],
      moisConcerne: json['mois_concerne'],
      datePaiement: json['date_paiement'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'parent': parent,
      'eleve': eleve,
      'montant': montant,
      'type_paiement': typePaiement,
      'statut': statut,
      'description': description,
      'mois_concerne': moisConcerne,
      'date_paiement': datePaiement,
    };
  }
}