import 'package:flutter/material.dart';
import '../models/sadaqa.dart';
import '../services/api_service.dart';
import 'sadaqa_form_page.dart';

class SadaqaListPage extends StatefulWidget {
  const SadaqaListPage({Key? key}) : super(key: key);

  @override
  State<SadaqaListPage> createState() => _SadaqaListPageState();
}

class _SadaqaListPageState extends State<SadaqaListPage> {
  List<Sadaqa> _sadaqas = [];
  bool _isLoading = true;
  String? _error;
  String _filterStatut = 'all'; // all, en_attente, paye, en_retard

  @override
  void initState() {
    super.initState();
    _loadSadaqas();
  }

  Future<void> _loadSadaqas() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final sadaqas = await ApiService.getSadaqasTyped();
      if (mounted) {
        setState(() {
          _sadaqas = sadaqas;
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

  Future<void> _deleteSadaqa(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce paiement ?'),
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
        await ApiService.deleteSadaqa(id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Paiement supprimé avec succès')),
          );
          _loadSadaqas();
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

  Future<void> _marquerPaye(int id) async {
    try {
      await ApiService.marquerSadaqaPaye(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Paiement marqué comme payé'),
            backgroundColor: Colors.green,
          ),
        );
        _loadSadaqas();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  List<Sadaqa> _getFilteredSadaqas() {
    if (_filterStatut == 'all') return _sadaqas;
    return _sadaqas.where((s) => s.statut == _filterStatut).toList();
  }

  Color _getStatutColor(String statut) {
    switch (statut) {
      case 'en_attente':
        return Colors.orange;
      case 'paye':
        return Colors.green;
      case 'en_retard':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatutLabel(String statut) {
    switch (statut) {
      case 'en_attente':
        return 'En attente';
      case 'paye':
        return 'Payé';
      case 'en_retard':
        return 'En retard';
      default:
        return statut;
    }
  }

  IconData _getStatutIcon(String statut) {
    switch (statut) {
      case 'en_attente':
        return Icons.hourglass_empty;
      case 'paye':
        return Icons.check_circle;
      case 'en_retard':
        return Icons.warning;
      default:
        return Icons.payment;
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'mensuel':
        return 'Contribution mensuelle';
      case 'ponctuel':
        return 'Don ponctuel';
      case 'inscription':
        return 'Frais d\'inscription';
      default:
        return type;
    }
  }

  double _getTotalMontant() {
    return _sadaqas.fold(0, (sum, sadaqa) => sum + sadaqa.montant);
  }

  double _getTotalPaye() {
    return _sadaqas
        .where((s) => s.statut == 'paye')
        .fold(0, (sum, sadaqa) => sum + sadaqa.montant);
  }

  double _getTotalEnAttente() {
    return _sadaqas
        .where((s) => s.statut == 'en_attente' || s.statut == 'en_retard')
        .fold(0, (sum, sadaqa) => sum + sadaqa.montant);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Paiements'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSadaqas,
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
                    const Text('Tous'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'en_attente',
                child: Row(
                  children: [
                    Icon(
                      Icons.hourglass_empty,
                      color: _filterStatut == 'en_attente' ? Colors.orange : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('En attente'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'paye',
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: _filterStatut == 'paye' ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('Payé'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'en_retard',
                child: Row(
                  children: [
                    Icon(
                      Icons.warning,
                      color: _filterStatut == 'en_retard' ? Colors.red : Colors.grey,
                    ),
                    const SizedBox(width: 8),
                    const Text('En retard'),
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
              builder: (_) => const SadaqaFormPage(),
            ),
          );
          if (result == true && mounted) _loadSadaqas();
        },
        backgroundColor: Colors.green[700],
        icon: const Icon(Icons.add),
        label: const Text('Ajouter Paiement'),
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
              onPressed: _loadSadaqas,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    final filteredSadaqas = _getFilteredSadaqas();

    if (filteredSadaqas.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.payment_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              _filterStatut == 'all'
                  ? 'Aucun paiement'
                  : 'Aucun paiement ${_getStatutLabel(_filterStatut).toLowerCase()}',
              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        // Statistiques financières
        if (_filterStatut == 'all')
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.green[700]!, Colors.green[500]!],
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildFinanceStat(
                      'Total',
                      '${_getTotalMontant().toStringAsFixed(2)} MRU',
                      Icons.account_balance_wallet,
                      Colors.white,
                    ),
                    Container(
                      height: 50,
                      width: 1,
                      color: Colors.white30,
                    ),
                    _buildFinanceStat(
                      'Payé',
                      '${_getTotalPaye().toStringAsFixed(2)} MRU',
                      Icons.check_circle,
                      Colors.white,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.pending_actions, color: Colors.white, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'En attente: ${_getTotalEnAttente().toStringAsFixed(2)} MRU',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        // Liste
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadSadaqas,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredSadaqas.length,
              itemBuilder: (context, index) {
                return _buildSadaqaCard(filteredSadaqas[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFinanceStat(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 32),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            color: color.withOpacity(0.9),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildSadaqaCard(Sadaqa sadaqa) {
    final statutColor = _getStatutColor(sadaqa.statut);
    final statutIcon = _getStatutIcon(sadaqa.statut);

    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: sadaqa.statut == 'en_retard'
            ? BorderSide(color: Colors.red.withOpacity(0.5), width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Avatar parent
                CircleAvatar(
                  radius: 25,
                  backgroundColor: Colors.blue[100],
                  child: Text(
                    sadaqa.parentNom != null && sadaqa.parentNom!.isNotEmpty
                        ? sadaqa.parentNom![0].toUpperCase()
                        : 'P',
                    style: TextStyle(
                      color: Colors.blue[700],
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
                        sadaqa.parentNom ?? 'Parent inconnu',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Élève: ${sadaqa.eleveNom ?? "Inconnu"}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      Text(
                        _getTypeLabel(sadaqa.typePaiement),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                // Montant
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${sadaqa.montant.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: statutColor,
                      ),
                    ),
                    Text(
                      'MRU',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                // Menu
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SadaqaFormPage(sadaqa: sadaqa),
                        ),
                      ).then((result) {
                        if (result == true) _loadSadaqas();
                      });
                    } else if (value == 'pay') {
                      _marquerPaye(sadaqa.id);
                    } else if (value == 'delete') {
                      _deleteSadaqa(sadaqa.id);
                    }
                  },
                  itemBuilder: (context) => [
                    if (sadaqa.statut != 'paye')
                      const PopupMenuItem(
                        value: 'pay',
                        child: Row(
                          children: [
                            Icon(Icons.check_circle, color: Colors.green),
                            SizedBox(width: 8),
                            Text('Marquer comme payé'),
                          ],
                        ),
                      ),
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
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statutIcon, size: 16, color: statutColor),
                      const SizedBox(width: 6),
                      Text(
                        _getStatutLabel(sadaqa.statut),
                        style: TextStyle(
                          color: statutColor,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Text(
                      sadaqa.datePaiement ?? '',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
            if (sadaqa.moisConcerne != null && sadaqa.moisConcerne!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.purple[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.event, size: 16, color: Colors.purple[700]),
                    const SizedBox(width: 8),
                    Text(
                      'Mois concerné: ${sadaqa.moisConcerne}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.purple[900],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (sadaqa.description != null && sadaqa.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                sadaqa.description!,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}