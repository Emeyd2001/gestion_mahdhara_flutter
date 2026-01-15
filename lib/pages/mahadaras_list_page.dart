import 'package:flutter/material.dart';
import '../models/mahadara.dart';
import '../services/api_service.dart';
import 'mahadara_form_screen.dart';

class MahadarasListPage extends StatefulWidget {
  const MahadarasListPage({Key? key}) : super(key: key);

  @override
  State<MahadarasListPage> createState() => _MahadarasListPageState();
}

class _MahadarasListPageState extends State<MahadarasListPage> {
  List<Mahdhara> _mahadaras = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMahadaras();
  }

  Future<void> _loadMahadaras() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final mahadaras = await ApiService.getMahadaras();
      setState(() {
        _mahadaras = mahadaras;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteMahadara(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer cette mahadara ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await ApiService.deleteMahadara(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mahadara supprimée avec succès')),
        );
        _loadMahadaras();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Liste des Mahadaras'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMahadaras,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const MahadaraFormScreen(),
            ),
          );
          if (result == true) _loadMahadaras();
        },
        backgroundColor: Colors.green[700],
        icon: const Icon(Icons.add),
        label: const Text('Ajouter Mahadara'),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text('Erreur: $_error'),
            ElevatedButton(
              onPressed: _loadMahadaras,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_mahadaras.isEmpty) {
      return const Center(child: Text('Aucune mahadara trouvée'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _mahadaras.length,
      itemBuilder: (context, index) {
        return _buildMahadaraCard(_mahadaras[index]);
      },
    );
  }

  Widget _buildMahadaraCard(Mahdhara mahadara) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: Colors.green[700],
          child: const Icon(Icons.mosque, color: Colors.white),
        ),
        title: Text(
          mahadara.nom,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        subtitle: Text('${mahadara.nombreEleves} élèves'),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MahadaraFormScreen(mahadara: mahadara),
                ),
              ).then((result) {
                if (result == true) _loadMahadaras();
              });
            } else if (value == 'delete') {
              _deleteMahadara(mahadara.id);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Colors.blue),
                  SizedBox(width: 8),
                  Text('Modifier'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Supprimer'),
                ],
              ),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow(Icons.location_on, 'Adresse', mahadara.adresse),
                _buildDetailRow(Icons.phone, 'Téléphone', mahadara.telephone),
                _buildDetailRow(Icons.email, 'Email', mahadara.email),
                _buildDetailRow(Icons.description, 'Description', mahadara.description),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: Colors.green[700]),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(value.isEmpty ? 'Non défini' : value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}