class Enseignant {
  final int id;
  final UserInfo user;
  final MahadaraInfo mahadara;
  final String telephone;
  final String specialite;

  Enseignant({
    required this.id,
    required this.user,
    required this.mahadara,
    required this.telephone,
    required this.specialite,
  });

  factory Enseignant.fromJson(Map<String, dynamic> json) {
    return Enseignant(
      id: json['id'],
      user: UserInfo.fromJson(json['user']),
      mahadara: MahadaraInfo.fromJson(json['mahadara']),
      telephone: json['telephone'] ?? '',
      specialite: json['specialite'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user': user.id,
      'mahadara': mahadara.id,
      'telephone': telephone,
      'specialite': specialite,
    };
  }

  String get fullName => user.fullName;
}

class UserInfo {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;

  UserInfo({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) {
    return UserInfo(
      id: json['id'],
      username: json['username'] ?? '',
      email: json['email'] ?? '',
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
    );
  }

  String get fullName {
    final name = '$firstName $lastName'.trim();
    return name.isNotEmpty ? name : username;
  }
}

class MahadaraInfo {
  final int id;
  final String nom;
  final String adresse;
  final String telephone;
  final String email;

  MahadaraInfo({
    required this.id,
    required this.nom,
    required this.adresse,
    required this.telephone,
    required this.email,
  });

  factory MahadaraInfo.fromJson(Map<String, dynamic> json) {
    return MahadaraInfo(
      id: json['id'],
      nom: json['nom'] ?? '',
      adresse: json['adresse'] ?? '',
      telephone: json['telephone'] ?? '',
      email: json['email'] ?? '',
    );
  }
}