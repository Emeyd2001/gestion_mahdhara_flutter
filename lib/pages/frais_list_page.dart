import 'package:flutter/material.dart';
import '../models/frais_fonctionnement.dart';
import '../services/api_service.dart';
import 'frais_form_page.dart';

class FraisListPage extends StatefulWidget {
  const FraisListPage({Key? key}) : super(key: key);

  @override
  State<FraisListPage> createState() => _FraisListPageState();
}

class _FraisListPageState extends State<FraisListPage> {
  List<FraisFonctionnement> _frais = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFrais();
  }

  Future<void> _loadFrais() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final frais = await ApiService.getFraisFonctionnementTyped();
      setState(() {
        _frais = frais;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteFrais(int id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ces frais ?'),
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
        await ApiService.deleteFraisFonctionnement(id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Frais supprimés avec succès')),
        );
        _loadFrais();
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  Color _getTypeFraisColor(String type) {
    switch (type) {
      case 'electricite':
        return Colors.yellow[700]!;
      case 'eau':
        return Colors.blue[700]!;
      case 'loyer':
        return Colors.brown[700]!;
      case 'salaire':
        return Colors.green[700]!;
      case 'fournitures':
        return Colors.orange[700]!;
      case 'maintenance':
        return Colors.purple[700]!;
      default:
        return Colors.grey[700]!;
    }
  }

  IconData _getTypeFraisIcon(String type) {
    switch (type) {
      case 'electricite':
        return Icons.electric_bolt;
      case 'eau':
        return Icons.water_drop;
      case 'loyer':
        return Icons.home;
      case 'salaire':
        return Icons.account_balance_wallet;
      case 'fournitures':
        return Icons.shopping_cart;
      case 'maintenance':
        return Icons.build;
      default:
        return Icons.payment;
    }
  }

  String _formatTypeFrais(String type) {
    switch (type) {
      case 'electricite':
        return 'Électricité';
      case 'eau':
        return 'Eau';
      case 'loyer':
        return 'Loyer';
      case 'salaire':
        return 'Salaire';
      case 'fournitures':
        return 'Fournitures';
      case 'maintenance':
        return 'Maintenance';
      case 'autre':
        return 'Autre';
      default:
        return type;
    }
  }

  double _getTotalFrais() {
    return _frais.fold(0, (sum, frais) => sum + frais.montant);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Frais de Fonctionnement'),
        backgroundColor: Colors.green[700],
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadFrais,
          ),
        ],
      ),
      body: _buildBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const FraisFormPage(),
            ),
          );
          if (result == true) _loadFrais();
        },
        backgroundColor: Colors.green[700],
        icon: const Icon(Icons.add),
        label: const Text('Ajouter Frais'),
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
              onPressed: _loadFrais,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      );
    }

    if (_frais.isEmpty) {
      return const Center(child: Text('Aucun frais enregistré'));
    }

    return Column(
      children: [
        // Total
        Container(
          padding: const EdgeInsets.all(16),
          color: Colors.green[700],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total des frais',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${_getTotalFrais().toStringAsFixed(2)} MRU',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        // Liste
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadFrais,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _frais.length,
              itemBuilder: (context, index) {
                return _buildFraisCard(_frais[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFraisCard(FraisFonctionnement frais) {
    final color = _getTypeFraisColor(frais.typeFrais);
    final icon = _getTypeFraisIcon(frais.typeFrais);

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
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _formatTypeFrais(frais.typeFrais),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        frais.mahadaraNom,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${frais.montant.toStringAsFixed(2)} MRU',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                    Text(
                      frais.date,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'edit') {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FraisFormPage(frais: frais),
                        ),
                      ).then((result) {
                        if (result == true) _loadFrais();
                      });
                    } else if (value == 'delete') {
                      _deleteFrais(frais.id);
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
            if (frais.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                frais.description,
                style: TextStyle(
                  fontSize: 14,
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