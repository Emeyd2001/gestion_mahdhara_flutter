// class Message {
//   final int id;
//   final UserInfo expediteur;
//   final UserInfo destinataire;
//   final EleveInfo? eleve;
//   final String sujet;
//   final String contenu;
//   final bool lu;
//   final String createdAt;
//
//   Message({
//     required this.id,
//     required this.expediteur,
//     required this.destinataire,
//     this.eleve,
//     required this.sujet,
//     required this.contenu,
//     required this.lu,
//     required this.createdAt,
//   });
//
//   factory Message.fromJson(Map<String, dynamic> json) {
//     return Message(
//       id: json['id'],
//       expediteur: UserInfo.fromJson(json['expediteur']),
//       destinataire: UserInfo.fromJson(json['destinataire']),
//       eleve: json['eleve'] != null ? EleveInfo.fromJson(json['eleve']) : null,
//       sujet: json['sujet'] ?? '',
//       contenu: json['contenu'] ?? '',
//       lu: json['lu'] ?? false,
//       createdAt: json['created_at'] ?? '',
//     );
//   }
//
//   Map<String, dynamic> toJson() {
//     return {
//       'expediteur': expediteur.id,
//       'destinataire': destinataire.id,
//       'eleve': eleve?.id,
//       'sujet': sujet,
//       'contenu': contenu,
//     };
//   }
// }
//
// class UserInfo {
//   final int id;
//   final String username;
//   final String email;
//   final String firstName;
//   final String lastName;
//
//   UserInfo({
//     required this.id,
//     required this.username,
//     required this.email,
//     required this.firstName,
//     required this.lastName,
//   });
//
//   factory UserInfo.fromJson(Map<String, dynamic> json) {
//     return UserInfo(
//       id: json['id'],
//       username: json['username'] ?? '',
//       email: json['email'] ?? '',
//       firstName: json['first_name'] ?? '',
//       lastName: json['last_name'] ?? '',
//     );
//   }
//
//   String get fullName {
//     final name = '$firstName $lastName'.trim();
//     return name.isNotEmpty ? name : username;
//   }
// }
//
// class EleveInfo {
//   final int id;
//   final String nom;
//   final String prenom;
//
//   EleveInfo({
//     required this.id,
//     required this.nom,
//     required this.prenom,
//   });
//
//   factory EleveInfo.fromJson(Map<String, dynamic> json) {
//     return EleveInfo(
//       id: json['id'],
//       nom: json['nom'] ?? '',
//       prenom: json['prenom'] ?? '',
//     );
//   }
//
//   String get fullName => '$prenom $nom';
// }