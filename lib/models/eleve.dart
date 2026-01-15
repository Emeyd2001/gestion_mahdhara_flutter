import 'package:mahadara_app/models/progression_coran.dart';

class Eleve {
  final int id;
  final String nom;
  final String prenom;
  final String dateNaissance;
  final String? photo;  // ← Make nullable
  final String dateInscription;
  final int parent;
  final int mahadara;
  final String? parentNom;  // ← Make nullable
  final String? mahadaraNom;  // ← Make nullable
  final List<ProgressionCoran>? progressions;  // ← Make nullable
  final double? pourcentageTotal;  // ← Make nullable

  Eleve({
    required this.id,
    required this.nom,
    required this.prenom,
    required this.dateNaissance,
    this.photo,  // ← Remove 'required'
    required this.dateInscription,
    required this.parent,
    required this.mahadara,
    this.parentNom,  // ← Remove 'required'
    this.mahadaraNom,  // ← Remove 'required'
    this.progressions,  // ← Remove 'required'
    this.pourcentageTotal,  // ← Remove 'required'
  });

  factory Eleve.fromJson(Map<String, dynamic> json) {
    return Eleve(
      id: json['id'],
      nom: json['nom']??'',
      prenom: json['prenom']??'',
      dateNaissance: json['date_naissance']??'',
      photo: json['photo'],  // Can be null
      dateInscription: json['date_inscription']??'',
      parent: json['parent']??0,
      mahadara: json['mahadara']??0,
      parentNom: json['parent_nom']?.isEmpty == true ? null : json['parent_nom'],  // Handle empty string
      mahadaraNom: json['mahadara_nom'],
      progressions: json['progressions'] != null
          ? (json['progressions'] as List)
          .map((p) => ProgressionCoran.fromJson(p))
          .toList()
          : [],
      pourcentageTotal: json['pourcentage_total']?.toDouble(),
    );
  }

  String get fullName => '$prenom $nom';
}