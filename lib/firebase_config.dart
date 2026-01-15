import 'package:flutter/material.dart';

class FirebaseConfig {
  static String? fcmToken;

  /// Initialiser Firebase (version désactivée)
  static Future<void> initialize() async {
    print('✅ Firebase désactivé - Mode développement');
    // Firebase sera configuré plus tard
  }

  /// Obtenir le token FCM
  static Future<String?> getToken() async {
    return null;
  }

  /// Enregistrer le token sur le serveur
  static Future<void> registerToken(int parentId) async {
    print('📱 registerToken($parentId) - Firebase désactivé');
  }

  /// Écouter les messages en premier plan
  static void setupForegroundNotificationHandler(BuildContext context) {
    print('🔔 Notifications en premier plan - Firebase désactivé');
  }

  /// Gérer les clics sur les notifications
  static void setupNotificationClickHandler(BuildContext context) {
    print('👆 Clics notifications - Firebase désactivé');
  }

  /// S'abonner à un topic
  static Future<void> subscribeToTopic(String topic) async {
    print('📢 Abonnement topic: $topic - Firebase désactivé');
  }

  /// Se désabonner d'un topic
  static Future<void> unsubscribeFromTopic(String topic) async {
    print('🔕 Désabonnement topic: $topic - Firebase désactivé');
  }
}