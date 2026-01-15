// class Sourate {
//   final int id;
//   final int numero;
//   final String nomArabe;
//   final String nomFrancais;
//   final int nombreVersets;
//
//   Sourate({
//     required this.id,
//     required this.numero,
//     required this.nomArabe,
//     required this.nomFrancais,
//     required this.nombreVersets,
//   });
//
//   factory Sourate.fromJson(Map<String, dynamic> json) {
//     return Sourate(
//       id: json['id'],
//       numero: json['numero'],
//       nomArabe: json['nom_arabe'],
//       nomFrancais: json['nom_francais'],
//       nombreVersets: json['nombre_versets'],
//     );
//   }
// }
import 'sourate.dart';

class ProgressionCoran {
  final int id;
  final Sourate sourate;  // ← Changed from int to Sourate object
  final String eleveNom;
  final int pourcentageMemorisation;
  final String statut;
  final String dateDebut;
  final String dateFin;
  final String? notes;
  final int eleve;

  ProgressionCoran({
    required this.id,
    required this.sourate,
    required this.eleveNom,
    required this.pourcentageMemorisation,
    required this.statut,
    required this.dateDebut,
    required this.dateFin,
    this.notes,
    required this.eleve,
  });

  factory ProgressionCoran.fromJson(Map<String, dynamic> json) {
    return ProgressionCoran(
      id: json['id'],
      sourate: Sourate.fromJson(json['sourate']),  // ← Parse nested object
      eleveNom: json['eleve_nom']??'',
      pourcentageMemorisation: json['pourcentage_memorisation']??0,
      statut: json['statut']??'en cours',
      dateDebut: json['date_debut']??'',
      dateFin: json['date_fin']??'',
      notes: json['notes']??'',
      eleve: json['eleve']??0,
    );
  }
}