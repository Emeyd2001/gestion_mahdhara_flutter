class Sourate {
  final int id;
  final int numero;
  final String nomArabe;
  final String nomFrancais;
  final int nombreVersets;

  Sourate({
    required this.id,
    required this.numero,
    required this.nomArabe,
    required this.nomFrancais,
    required this.nombreVersets,
  });

  factory Sourate.fromJson(Map<String, dynamic> json) {
    return Sourate(
      id: json['id'],
      numero: json['numero']??0,
      nomArabe: json['nom_arabe']??'',
      nomFrancais: json['nom_francais']??'',
      nombreVersets: json['nombre_versets']??'',
    );
  }
}