import 'package:flutter/material.dart';
import '../models/progression_coran.dart';
import '../services/api_service.dart';
import 'progression_form_page.dart';


class ProgressionListPage extends StatefulWidget {
  const ProgressionListPage({Key? key}) : super(key: key);

  @override
  State<ProgressionListPage> createState() => _ProgressionListPageState();
}

class _ProgressionListPageState extends State<ProgressionListPage> {
  List<ProgressionCoran> _progressions = [];
  bool _isLoading = true;
  String? _error;
  String _filterStatut = 'all'; // all, en_cours, termine, revise

  @override
  void initState() {
    super.initState();
    _loadProgressions();
  }

  Future<void> _loadProgressions() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final progressions = await ApiService.getProgressionsCoranTyped();
      if (mounted) {
        setState(() {
          _progressions = progressions;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _deleteProgression(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer cette progression ?'),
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
        await ApiService.deleteProgressionCoran(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Progression supprimée avec succès')),
          );
          _loadProgressions();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $e')),
          );
        }
      }
    }
  }

  List<ProgressionCoran> _getFilteredProgressions() {
    if (_filterStatut == 'all') return _progressions;
    return _progressions.where((p) => p.statut == _filterStatut).toList();
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'en_cours':
        return Colors.orange;
      case 'termine':
        return Colors.green;
      case 'revise':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'en_cours':
        return 'En cours';
      case 'termine':
        return 'Terminé';
      case 'revise':
        return 'En révision';
      default:
        return statut;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Progression Coran'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadProgressions,
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() => _filterStatut = value);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'all',
                child: Row(
                  children: [
                    Icon(
                      Icons.all_inbox,
                      color: _filterStatut == 'all' ? Colors.green[700] : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('Toutes'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'en_cours',
                child: Row(
                  children: [
                    Icon(
                      Icons.timelapse,
                      color: _filterStatut == 'en_cours' ? Colors.orange : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('En cours'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'termine',
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: _filterStatut == 'termine' ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('Terminé'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'revise',
                child: Row(
                  children: [
                    Icon(
                      Icons.replay,
                      color: _filterStatut == 'revise' ? Colors.blue : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('En révision'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ProgressionFormPage(),
            ),
          );
          if (result == true && mounted) _loadProgressions();
        },
        backgroundColor: Colors.green[700],
        icon: const Icon(Icons.add),
        label: const Text('Ajouter Progression'),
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
              onPressed: _loadProgressions,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final filteredProgressions = _getFilteredProgressions();

    if (filteredProgressions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.book_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _filterStatut == 'all'
                  ? 'Aucune progression'
                  : 'Aucune progression ${_getStatutLabel(_filterStatut).toLowerCase()}',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Statistiques
        if (_filterStatut == 'all')
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.green[50],
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(
                  Icons.timelapse,
                  'En cours',
                  _progressions.where((p) => p.statut == 'en_cours').length.toString(),
                  Colors.orange,
                ),
                _buildStat(
                  Icons.check_circle,
                  'Terminé',
                  _progressions.where((p) => p.statut == 'termine').length.toString(),
                  Colors.green,
                ),
                _buildStat(
                  Icons.replay,
                  'Révision',
                  _progressions.where((p) => p.statut == 'revise').length.toString(),
                  Colors.blue,
                ),
              ],
            ),
          ),
        // Liste
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadProgressions,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredProgressions.length,
              itemBuilder: (context, index) {
                return _buildProgressionCard(filteredProgressions[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStat(IconData icon, String label, String value, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildProgressionCard(ProgressionCoran progression) {
    final statutColor = _getStatutColor(progression.statut);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar élève
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.green[100],
                  child: Text(
                    progression.eleveNom.isNotEmpty
                        ? progression.eleveNom[0].toUpperCase()
                        : 'E',
                    style: TextStyle(
                      color: Colors.green[700],
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        progression.eleveNom,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        progression.sourate.nomFrancais,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        progression.sourate.nomArabe,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.purple[700],
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                    ],
                  ),
                ),
                // Menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProgressionFormPage(progression: progression),
                        ),
                      ).then((result) {
                        if (result == true) _loadProgressions();
                      });
                    } else if (value == 'delete') {
                      _deleteProgression(progression.id);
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
              ],
            ),
            const SizedBox(height: 16),
            // Barre de progression
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Mémorisation',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      '${progression.pourcentageMemorisation}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.green[700],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: progression.pourcentageMemorisation / 100,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.green[700]!),
                    minHeight: 10,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Statut et dates
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: statutColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statutColor),
                  ),
                  child: Text(
                    _getStatutLabel(progression.statut),
                    style: TextStyle(
                      color: statutColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      progression.dateDebut,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            if (progression.notes!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.note, size: 16, color: Colors.blue[700]),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        progression.notes??'',
                        style: TextStyle(fontSize: 12, color: Colors.blue[900]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}