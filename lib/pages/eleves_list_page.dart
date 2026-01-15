import 'package:flutter/material.dart';
import '../models/eleve.dart';
import '../models/sourate.dart';
import '../services/api_service.dart';
import '../screens/eleve_form_screen.dart';
class ElevesListPage extends StatefulWidget {
  const ElevesListPage({Key? key}) : super(key: key);

  @override
  State<ElevesListPage> createState() => _ElevesListPageState();
}

class _ElevesListPageState extends State<ElevesListPage> {
  List<Eleve> _eleves = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadEleves();
  }

  Future<void> _loadEleves() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final eleves = await ApiService.getEleves();
      setState(() {
        _eleves = eleves;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteEleve(int eleveId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer cet élève ?'),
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
        await ApiService.deleteEleve(eleveId);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Élève supprimé avec succès')),
        );
        _loadEleves();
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
        title: const Text('Liste des Élèves'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEleves,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const EleveFormScreen(
                parentId: 1, // À adapter selon votre logique
                mahadaraId: 1,
              ),
            ),
          );
          if (result == true) _loadEleves();
        },
        backgroundColor: Colors.green[700],
        icon: const Icon(Icons.add),
        label: const Text('Ajouter Élève'),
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
              onPressed: _loadEleves,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_eleves.isEmpty) {
      return const Center(child: Text('Aucun élève trouvé'));
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _eleves.length,
      itemBuilder: (context, index) {
        return _buildEleveCard(_eleves[index]);
      },
    );
  }

  Widget _buildEleveCard(Eleve eleve) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: Colors.green[700],
          child: Text(
            '${eleve.prenom[0]}${eleve.nom[0]}',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          '${eleve.prenom} ${eleve.nom}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mahadara: ${eleve.mahadaraNom}'),
            Text('Progression: ${eleve.pourcentageTotal?.toStringAsFixed(0)}%'),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            if (value == 'edit') {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EleveFormScreen(
                    parentId: eleve.parent,
                    mahadaraId: eleve.mahadara,
                    eleve: eleve,
                  ),
                ),
              ).then((result) {
                if (result == true) _loadEleves();
              });
            } else if (value == 'delete') {
              _deleteEleve(eleve.id);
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
      ),
    );
  }
}