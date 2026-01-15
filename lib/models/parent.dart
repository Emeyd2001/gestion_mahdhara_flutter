class Parent {
  final int id;
  final String username;
  final String email;
  final String firstName;
  final String lastName;
  final String telephone;
  final String adresse;

  Parent({
    required this.id,
    required this.username,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.telephone,
    required this.adresse,
  });

  factory Parent.fromJson(Map<String, dynamic> json) {
    return Parent(
      id: json['id'],
      username: json['user']['username'] ?? '',
      email: json['user']['email'] ?? '',
      firstName: json['user']['first_name'] ?? '',
      lastName: json['user']['last_name'] ?? '',
      telephone: json['telephone'] ?? '',
      adresse: json['adresse'] ?? '',
    );
  }
}
