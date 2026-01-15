class MessageModel {
  final int id;
  final UserMini expediteur;
  final UserMini destinataire;
  final EleveMini? eleve;
  final String sujet;
  final String contenu;
  final bool lu;
  final String createdAt;

  MessageModel({
    required this.id,
    required this.expediteur,
    required this.destinataire,
    this.eleve,
    required this.sujet,
    required this.contenu,
    required this.lu,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['id'],
      expediteur: UserMini.fromJson(json['expediteur']),
      destinataire: UserMini.fromJson(json['destinataire']),
      eleve: json['eleve'] != null ? EleveMini.fromJson(json['eleve']) : null,
      sujet: json['sujet'] ?? '',
      contenu: json['contenu'] ?? '',
      lu: json['lu'] ?? false,
      createdAt: json['created_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'expediteur': expediteur.toJson(),
      'destinataire': destinataire.toJson(),
      'eleve': eleve?.toJson(),
      'sujet': sujet,
      'contenu': contenu,
      'lu': lu,
      'created_at': createdAt,
    };
  }
}

// Modèle simplifié pour User (expediteur/destinataire)
class UserMini {
  final int id;
  final String username;

  UserMini({
    required this.id,
    required this.username,
  });

  factory UserMini.fromJson(Map<String, dynamic> json) {
    return UserMini(
      id: json['id'],
      username: json['username'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
    };
  }
}

// Modèle simplifié pour Eleve
class EleveMini {
  final int id;
  final String nom;
  final String prenom;

  EleveMini({
    required this.id,
    required this.nom,
    required this.prenom,
  });

  factory EleveMini.fromJson(Map<String, dynamic> json) {
    return EleveMini(
      id: json['id'],
      nom: json['nom'] ?? '',
      prenom: json['prenom'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
    };
  }

  String get fullName => '$prenom $nom';
}