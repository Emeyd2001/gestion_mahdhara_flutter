import 'eleve.dart';

class EleveResponse {
  final int count;
  final String? next;
  final String? previous;
  final List<Eleve> results;

  EleveResponse({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory EleveResponse.fromJson(Map<String, dynamic> json) {
    return EleveResponse(
      count: json['count'],
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List)
          .map((e) => Eleve.fromJson(e))
          .toList(),
    );
  }
}