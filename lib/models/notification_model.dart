class NotificationModel {
  final int id;
  final String type;
  final String titre;
  final String message;
  final bool lu;
  final DateTime createdAt;
  final int parentId;

  NotificationModel({
    required this.id,
    required this.type,
    required this.titre,
    required this.message,
    required this.lu,
    required this.createdAt,
    required this.parentId,
  });

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: json['id'],
      type: json['type_notification'] ?? '',
      titre: json['titre'] ?? '',
      message: json['message'] ?? '',
      lu: json['lu'] ?? false,
      createdAt: DateTime.parse(json['created_at']),
      parentId: json['parent'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'titre': titre,
      'message': message,
      'lu': lu,
      'created_at': createdAt,
    };
  }
  String get typeNotification => 0 == id ? 'general' : type;
}
