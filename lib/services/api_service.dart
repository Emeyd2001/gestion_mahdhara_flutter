import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/eleve.dart';
import '../models/enseignant.dart';
import '../models/frais_fonctionnement.dart';
import '../models/message_model.dart';
import '../models/notification_model.dart';
import '../models/parent.dart';
import '../models/progression_coran.dart';
import '../models/sadaqa.dart';
import '../models/sourate.dart';
import '../models/mahadara.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';
  static String? accessToken;
  static String? refreshToken;

  // Headers avec JWT
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    if (accessToken != null) 'Authorization': 'Bearer $accessToken',
  };

  // ===================================================================
  // MÉTHODE HELPER POUR GÉRER LES REQUÊTES AVEC AUTO-REFRESH
  // ===================================================================

  static Future<http.Response> _makeAuthenticatedRequest(
      Future<http.Response> Function() request,
      ) async {
    // Première tentative
    var response = await request();

    // Si token expiré (401), essayer de le rafraîchir
    if (response.statusCode == 401) {
      try {
        final body = jsonDecode(response.body);
        if (body['code'] == 'token_not_valid' || body['detail']?.toString().contains('token') == true) {
          print('🔄 Token expiré, rafraîchissement...');

          await refreshAccessToken();
          print('✅ Token rafraîchi, nouvelle tentative...');

          // Réessayer la requête avec le nouveau token
          response = await request();
        }
      } catch (e) {
        print('❌ Impossible de rafraîchir le token: $e');
        // Déconnecter l'utilisateur
        await logout();
        throw Exception('Session expirée. Veuillez vous reconnecter.');
      }
    }

    return response;
  }

  // ===================================================================
  // GESTION DES TOKENS
  // ===================================================================

  static Future<void> saveTokens(String access, String refresh) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', access);
    await prefs.setString('refresh_token', refresh);
    accessToken = access;
    refreshToken = refresh;
    print('💾 Tokens sauvegardés');
  }

  static Future<void> removeTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    accessToken = null;
    refreshToken = null;
  }

  static Future<void> loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    accessToken = prefs.getString('access_token');
    refreshToken = prefs.getString('refresh_token');
    print('📂 Tokens chargés: ${accessToken != null ? "Oui" : "Non"}');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');
    accessToken = null;
    refreshToken = null;
    print('🚪 Déconnexion effectuée');
  }

  static Future<void> refreshAccessToken() async {
    if (refreshToken == null) {
      throw Exception('Pas de refresh token disponible');
    }

    print('🔄 Rafraîchissement du token...');

    final response = await http.post(
      Uri.parse('$baseUrl/auth/jwt/refresh/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'refresh': refreshToken}),
    );

    print('📡 Refresh status: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      accessToken = data['access'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('access_token', accessToken!);
      print('✅ Nouveau token obtenu');
    } else {
      print('❌ Erreur refresh: ${response.body}');
      throw Exception('Impossible de rafraîchir le token');
    }
  }

  // ===================================================================
  // AUTHENTIFICATION
  // ===================================================================

  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    try {

      removeTokens();

      final response = await http.post(
        Uri.parse('$baseUrl/login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await saveTokens(data['access'], data['refresh']);
        if(accessToken == null) throw Exception('Erreur de connexion');
        return data['user'];
      } else if (response.statusCode == 403) {
        throw Exception('Accès refusé: Seuls les parents et enseignants peuvent se connecter');
      } else {
        final error = jsonDecode(response.body);
        throw Exception(error['error'] ?? 'Erreur de connexion');
      }
    } catch (e) {
      print('❌ Erreur login: $e');
      rethrow;
    }
  }

  // ===================================================================
  // MESSAGERIE
  // ===================================================================

  /// Envoyer un message
  static Future<Map<String, dynamic>> createMessage({
    required int destinataireId,
    required String sujet,
    required String contenu,
    int? eleveId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/messages/'),
        headers: headers,
        body: jsonEncode({
          'destinataire_id': destinataireId,
          'sujet': sujet,
          'contenu': contenu,
          if (eleveId != null) 'eleve': eleveId,
        }),
      );

      print('📤 envoyerMessage status: ${response.statusCode}');

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      print('❌ Erreur envoyerMessage: $e');
      rethrow;
    }
  }

  /// Récupérer conversation avec un utilisateur
  static Future<List<dynamic>> getConversation(int userId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/conversation/?user_id=$userId'),
        headers: headers,
      );

      print('📡 getConversation status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Gérer les deux cas : List ou Map avec pagination
        if (data is List) {
          return data;
        } else if (data is Map) {
          if (data.containsKey('results')) {
            return data['results'] as List;
          } else if (data.containsKey('data')) {
            return data['data'] as List;
          }
          return [data];
        }
        return [];
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur getConversation: $e');
      return [];
    }
  }

  /// Récupérer toutes les conversations
  static Future<List<Object>> getMessages() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/'),
        headers: headers,
      );

      debugPrint('📡 getMessages status: ${response.statusCode}');
      debugPrint('📡 getMessages body: ${response.body}');

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => MessageModel.fromJson(e)).toList();
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Erreur getMessages: $e');
      return [];
    }
  }

  /// Messages non lus
  static Future<List<MessageModel>> getMessagesNonLus() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/messages/non_lus/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((e) => MessageModel.fromJson(e)).toList();
      } else {
        throw Exception('Erreur serveur: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Erreur getMessagesNonLus: $e');
      return [];
    }
  }


  /// Marquer message comme lu
  static Future<Map<String, dynamic>> marquerMessageLu(int messageId) async {
    final response = await http.post(
      Uri.parse('$baseUrl/messages/$messageId/marquer_lu/'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur: ${response.statusCode}');
    }
  }
  /// Supprimer messag

  static Future<void> deleteMessage(int messageId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/messages/$messageId/'),
      headers: headers,
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erreur: ${response.statusCode}');
    }
  }
// ===================================================================
// ÉLÈVES
// ===================================================================

  /// POST : Créer un élève
  static Future<Eleve> createEleve({
    required String nom,
    required String prenom,
    required String dateNaissance,
    required int parentId,
    required int mahadaraId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/eleves/'),
      headers: headers,
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'date_naissance': dateNaissance,
        'parent': parentId,
        'mahadara': mahadaraId,
      }),
    );

    if (response.statusCode == 201) {
      return Eleve.fromJson(jsonDecode(response.body));
    } else {
      throw Exception(
        'Erreur création élève: ${response.statusCode} ${response.body}',
      );
    }
  }
  // ===================================================================
  // GET : Récupérer la liste des élèves d'un parent
  // ===================================================================
  static Future<List<Eleve>> getEleves([int? parentId]) async {
    try {
      final url = parentId != null ? '$baseUrl/eleves/?parent_id=$parentId' : '$baseUrl/eleves/';
      final response = await http.get(
        Uri.parse(url),
        headers: headers,
      );

      print('📡 getEleves status: ${response.statusCode}');
      print('📡 getEleves body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        return data.map((e) => Eleve.fromJson(e)).toList();
      } else {
        throw Exception('Erreur récupération élèves: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur getEleves: $e');
      rethrow;
    }
  }

  // ===================================================================
// ÉLÈVES (ajoutez update et delete)
// ===================================================================
  static Future<Eleve> updateEleve({
    required int eleveId,
    required String nom,
    required String prenom,
    required String dateNaissance,
    required int parentId,
    required int mahadaraId,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/eleves/$eleveId/'),
      headers: headers,
      body: jsonEncode({
        'nom': nom,
        'prenom': prenom,
        'date_naissance': dateNaissance,
        'parent': parentId,
        'mahadara': mahadaraId,
      }),
    );

    if (response.statusCode == 200) {
      return Eleve.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erreur modification élève');
    }
  }

  static Future<void> deleteEleve(int eleveId) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/eleves/$eleveId/'),
      headers: headers,
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erreur suppression élève');
    }
  }

  // ===================================================================
  // PROGRESSION
  // ===================================================================

  static Future<List<ProgressionCoran>> getProgressionsCoranTyped() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/progressions/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => ProgressionCoran.fromJson(e)).toList();
      } else {
        throw Exception('Erreur récupération progressions');
      }
    } catch (e) {
      print('❌ Erreur getProgressions: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> createProgressionCoran({
    required int eleveId,
    required int sourateId,
    required int pourcentage,
    required String statut,
    required String notes,
  }) async {
    final body = {
      'eleve': eleveId,
      'sourate_id': sourateId,  // or try 'sourate': sourateId
      'pourcentage_memorisation': pourcentage,
      'statut': statut,
      'notes': notes,
    };

    print('🔵 Sending to API:');
    print('URL: $baseUrl/progressions/');
    print('Body: ${jsonEncode(body)}');
    print('Headers: $headers');

    final response = await http.post(
      Uri.parse('$baseUrl/progressions/'),
      headers: headers,
      body: jsonEncode(body),
    );

    print('🔴 Response status: ${response.statusCode}');
    print('🔴 Response body: ${response.body}');

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur création progression: ${response.body}');
    }
  }

  static Future<Map<String, dynamic>> updateProgressionCoran({
    required int id,
    required int eleveId,
    required int sourateId,
    required int pourcentage,
    required String statut,
    required String notes,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/progressions/$id/'),
      headers: headers,
      body: jsonEncode({
        'eleve': eleveId,
        'sourate_id':  sourateId,
        'pourcentage_memorisation': pourcentage,
        'statut': statut,
        'notes': notes,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur modification progression');
    }
  }

  static Future<void> deleteProgressionCoran(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/progressions/$id/'),
      headers: headers,
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erreur suppression progression');
    }
  }

  // ===================================================================
  // SADAQAS (PAIEMENTS)
  // ===================================================================

  static Future<List<Sadaqa>> getSadaqasTyped() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/sadaqas/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => Sadaqa.fromJson(e)).toList();
      } else {
        throw Exception('Erreur récupération sadaqas');
      }
    } catch (e) {
      print('❌ Erreur getSadaqas: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> createSadaqa({
    required int parentId,
    required int eleveId,
    required double montant,
    required String typePaiement,
    required String description,
    String? moisConcerne,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/sadaqas/'),
      headers: headers,
      body: jsonEncode({
        'parent': parentId,
        'eleve': eleveId,
        'montant': montant,
        'type_paiement': typePaiement,
        'description': description,
        if (moisConcerne != null) 'mois_concerne': moisConcerne,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur création sadaqa');
    }
  }

  static Future<Map<String, dynamic>> updateSadaqa({
    required int id,
    required int parentId,
    required int eleveId,
    required double montant,
    required String typePaiement,
    required String statut,
    required String description,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/sadaqas/$id/'),
      headers: headers,
      body: jsonEncode({
        'parent': parentId,
        'eleve': eleveId,
        'montant': montant,
        'type_paiement': typePaiement,
        'statut': statut,
        'description': description,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur modification sadaqa');
    }
  }

  static Future<void> deleteSadaqa(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/sadaqas/$id/'),
      headers: headers,
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erreur suppression sadaqa');
    }
  }

  static Future<Map<String, dynamic>> marquerSadaqaPaye(int id) async {
    final response = await http.post(
      Uri.parse('$baseUrl/sadaqas/$id/marquer_paye/'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur marquage paiement');
    }
  }

// ===================================================================
// NOTIFICATIONS
// ===================================================================
  // Dans api_service.dart, ajoutez cette méthode :

  static Future<Map<String, dynamic>> createNotification({
    required String type,
    required String titre,
    required String message,
    required int parentId,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/notifications/'),
      headers: headers,
      body: jsonEncode({
        'type_notification': type,
        'titre': titre,
        'message': message,
        'parent': parentId,
      }),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur création notification: ${response.statusCode}');
    }
  }
  // In your ApiService
  static Future<List<NotificationModel>> getNotifications() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/notifications/'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => NotificationModel.fromJson(json)).toList();
      } else {
        throw Exception('Erreur récupération notifications');
      }
    } catch (e) {
      print('❌ Erreur getNotifications: $e');
      rethrow;
    }
  }
  // ===================================================================
  // DASHBOARD
  // ===================================================================

  static Future<Map<String, dynamic>> getDashboardStats(int parentId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/dashboard/stats_parent/?parent_id=$parentId'),
      headers: headers,
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data =
      Map<String, dynamic>.from(jsonDecode(response.body));
      return data;
    } else {
      throw Exception('Erreur: ${response.statusCode}');
    }
  }

  // =====================================================
// 📖 SOURATES
// =====================================================

  static Future<List<Sourate>> getSourates() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/sourates/'),
        headers: headers,
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => Sourate.fromJson(e)).toList();
      } else {
        throw Exception('Erreur récupération sourates');
      }
    } catch (e) {
      print('❌ Erreur getSourates: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> createSourate({
    required int numero,
    required String nomArabe,
    required String nomFrancais,
    required int nombreVersets,
  }) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/sourates/'),
        headers: headers,
        body: jsonEncode({
          'numero': numero,
          'nom_arabe': nomArabe,
          'nom_francais': nomFrancais,
          'nombre_versets': nombreVersets,
        }),
      );

      print('🔵 Create Sourate Response: ${response.statusCode}');
      print('🔵 Body: ${response.body}');

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur création sourate: ${response.body}');
      }
    } catch (e) {
      print('❌ Erreur createSourate: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateSourate({
    required int id,
    required int numero,
    required String nomArabe,
    required String nomFrancais,
    required int nombreVersets,
  }) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/sourates/$id/'),
        headers: headers,
        body: jsonEncode({
          'numero': numero,
          'nom_arabe': nomArabe,
          'nom_francais': nomFrancais,
          'nombre_versets': nombreVersets,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur modification sourate: ${response.body}');
      }
    } catch (e) {
      print('❌ Erreur updateSourate: $e');
      rethrow;
    }
  }

  static Future<void> deleteSourate(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/sourates/$id/'),
        headers: headers,
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Erreur suppression sourate');
      }
    } catch (e) {
      print('❌ Erreur deleteSourate: $e');
      rethrow;
    }
  }

  // ===================================================================
  // FRAIS DE FONCTIONNEMENT
  // ===================================================================

  static Future<List<FraisFonctionnement>> getFraisFonctionnementTyped() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/frais/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => FraisFonctionnement.fromJson(e)).toList();
      } else {
        throw Exception('Erreur récupération frais');
      }
    } catch (e) {
      print('❌ Erreur getFrais: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> createFraisFonctionnement({
    required int mahadaraId,
    required String typeFrais,
    required double montant,
    required String date,
    required String description,
  }) async {
    try {
      print('🔄 Création frais...');
      print('URL: $baseUrl/frais/');

      final body = {
        'mahadara': mahadaraId,
        'type_frais': typeFrais,
        'montant': montant,
        'date': date,
        'description': description,
      };

      print('📤 Body: $body');

      final response = await http.post(
        Uri.parse('$baseUrl/frais/'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('📡 Status: ${response.statusCode}');
      print('📡 Response: ${response.body}');

      if (response.statusCode == 201 || response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        // Extraire le message d'erreur du backend
        String errorMessage = 'Erreur création frais';
        try {
          final errorData = jsonDecode(response.body);
          if (errorData is Map) {
            errorMessage = errorData.toString();
          }
        } catch (e) {
          errorMessage = 'Erreur ${response.statusCode}: ${response.body}';
        }
        throw Exception(errorMessage);
      }
    } catch (e) {
      print('❌ Erreur: $e');
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> updateFraisFonctionnement({
    required int id,
    required int mahadaraId,
    required String typeFrais,
    required double montant,
    required String date,
    required String description,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/frais/$id/'),
      headers: headers,
      body: jsonEncode({
        'mahadara': mahadaraId,
        'type_frais': typeFrais,
        'montant': montant,
        'date': date,
        'description': description,
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur modification frais');
    }
  }

  static Future<void> deleteFraisFonctionnement(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/frais/$id/'),
      headers: headers,
    );

    if (response.statusCode != 204 && response.statusCode != 200) {
      throw Exception('Erreur suppression frais');
    }
  }
  // ===================================================================
  // ENSEIGNANTS
  // ===================================================================
  static Future<List<Enseignant>> getEnseignants() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/enseignants/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          // Convertir chaque élément Map en objet Enseignant
          return data.map((e) => Enseignant.fromJson(e)).toList();
        }

        return [];
      } else {
        throw Exception('Erreur: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur getEnseignants: $e');
      return [];
    }
  }

  static Future<void> updateEnseignant({
    required int id,
    required int mahdharaId,
    required String telephone,
    required String specialite, required int userId,
  }) async {
    try {
      final body = jsonEncode({
        'user_id': userId,
        'mahdhara_id': mahdharaId,
        'telephone': telephone,
        'specialite': specialite,
      });

      final response = await http.put(
        Uri.parse('$baseUrl/enseignants/$id/'),
        headers: headers,
        body: body,
      );

      if (response.statusCode != 200) {
        throw Exception('Erreur updateEnseignant: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur updateEnseignant: $e');
      rethrow;
    }
  }

  static Future<void> createEnseignant({
    required int userId,
    required int mahadaraId,
    required String telephone,
    required String specialite,
  }) async {
    try {
      final body = jsonEncode({
        'user_id': userId,
        'mahadara_id': mahadaraId,
        'telephone': telephone,
        'specialite': specialite,
      });

      final response = await http.post(
        Uri.parse('$baseUrl/enseignants/'),
        headers: headers,
        body: body,
      );

      if (response.statusCode != 201) {
        throw Exception('Erreur createEnseignant: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur createEnseignant: $e');
      rethrow;
    }
  }
  static Future<void> deleteEnseignant(int id) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/enseignants/$id/'),
        headers: headers,
      );

      if (response.statusCode != 204) {
        throw Exception('Erreur deleteEnseignant: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Erreur deleteEnseignant: $e');
      rethrow;
    }
  }

  // ===================================================================
  // FIREBASE (NOTIFICATIONS PUSH)
  // ===================================================================

  static Future<void> registerDeviceToken({
    required String token,
    required String deviceType,
    required int parentId,
  }) async {
    try {
      await http.post(
        Uri.parse('$baseUrl/device-tokens/register/'),
        headers: headers,
        body: jsonEncode({
          'token': token,
          'device_type': deviceType,
          'parent_id': parentId,
        }),
      );
    } catch (e) {
      print('Erreur enregistrement token FCM: $e');
    }
  }

  // ===================================================================
  // PARENTS
  // ===================================================================
  static Future<List<Parent>> getParents() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/parents/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => Parent.fromJson(e)).toList();
      } else {
        throw Exception('Erreur récupération parents');
      }
    } catch (e) {
      print('❌ Erreur getParents: $e');
      rethrow;
    }
  }
  static Future<Map<String, dynamic>> createParent({
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String telephone,
    required String adresse,
  }) async {
    try {
      final body = {
        'username': username,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'password': password,
        'telephone': telephone,
        'adresse': adresse,
      };

      print('🔵 Creating Parent');
      print('URL: $baseUrl/parents/');
      print('Body: ${jsonEncode(body)}');
      print('Headers: $headers');

      final response = await http.post(
        Uri.parse('$baseUrl/parents/'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('🔴 Response Status: ${response.statusCode}');
      print('🔴 Response Body: ${response.body}');

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur création parent: ${response.body}');
      }
    } catch (e) {
      print('❌ Erreur createParent: $e');
      rethrow;
    }
  }
  static Future<void> updateParent({
    required int id,
    required String username,
    required String email,
    required String firstName,
    required String lastName,
    required String telephone,
    required String adresse,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/parents/$id/'),
      headers: headers,
      body: jsonEncode({
        'username': username,
        'email': email,
        'first_name': firstName,
        'last_name': lastName,
        'telephone': telephone,
        'adresse': adresse,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur modification parent');
    }
  }

  static Future<void> deleteParent(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/parents/$id/'),
      headers: headers,
    );

    if (response.statusCode != 204) {
      throw Exception('Erreur suppression parent');
    }
  }
  // ===================================================================
  // MAHADARAS
  // ===================================================================

  static Future<List<Mahdhara>> getMahadaras() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/mahadaras/'), headers: headers);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((e) => Mahdhara.fromJson(e)).toList();
      } else {
        throw Exception('Erreur récupération mahadaras');
      }
    } catch (e) {
      print('❌ Erreur getMahadaras: $e');
      rethrow;
    }
  }

  static Future<Mahdhara> createMahadara({
    required String nom,
    required String adresse,
    required String telephone,
    required String email,
    required String description,
  }) async {
    final response = await http.post(
      Uri.parse('$baseUrl/mahadaras/'),
      headers: headers,
      body: jsonEncode({
        'nom': nom,
        'adresse': adresse,
        'telephone': telephone,
        'email': email,
        'description': description,
      }),
    );
    if (response.statusCode == 201) {
      return Mahdhara.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erreur création mahadara');
    }
  }

  static Future<Mahdhara> updateMahadara({
    required int id,
    required String nom,
    required String adresse,
    required String telephone,
    required String email,
    required String description,
  }) async {
    final response = await http.put(
      Uri.parse('$baseUrl/mahadaras/$id/'),
      headers: headers,
      body: jsonEncode({
        'nom': nom,
        'adresse': adresse,
        'telephone': telephone,
        'email': email,
        'description': description,
      }),
    );
    if (response.statusCode == 200) {
      return Mahdhara.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erreur modification mahadara');
    }
  }

  static Future<void> deleteMahadara(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/mahadaras/$id/'), headers: headers);
    if (response.statusCode != 204) {
      throw Exception('Erreur suppression mahadara');
    }
  }

  static Future<void> marquerNotificationLue(int notificationId) async {}

  // static Future getNotifications(int i) async {}


// Récupérer la liste des utilisateurs
  static Future<List<Map<String, dynamic>>> getUsers() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/users/'),
        headers: headers,
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Erreur récupération utilisateurs');
      }
    } catch (e) {
      print('❌ Erreur getUsers: $e');
      rethrow;
    }
  }

// Créer un enseignant à partir d'un utilisateur existant
  static Future<Map<String, dynamic>> createEnseignantFromUser({
    required int userId,
    required int mahadaraId,
    required String telephone,
    required String specialite,
  }) async {
    try {
      final body = {
        'user_id': userId,      // ← Changé de 'user' à 'user_id'
        'mahadara_id': mahadaraId,
        'telephone': telephone,
        'specialite': specialite,
      };

      print('🔵 Creating Enseignant from User');
      print('Body: ${jsonEncode(body)}');

      final response = await http.post(
        Uri.parse('$baseUrl/enseignants/'),
        headers: headers,
        body: jsonEncode(body),
      );

      print('🔴 Response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        throw Exception('Erreur création enseignant: ${response.body}');
      }
    } catch (e) {
      print('❌ Erreur createEnseignantFromUser: $e');
      rethrow;
    }
  }
}



