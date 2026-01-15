import 'package:flutter/material.dart';
import '../models/progression_coran.dart';
import '../models/eleve.dart';
import '../models/sourate.dart';
import '../services/api_service.dart';

class ProgressionFormPage extends StatefulWidget {
  final ProgressionCoran? progression;

  const ProgressionFormPage({Key? key, this.progression}) : super(key: key);

  @override
  State<ProgressionFormPage> createState() => _ProgressionFormPageState();
}

class _ProgressionFormPageState extends State<ProgressionFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();

  int? _selectedEleveId;
  int? _selectedSourateId;
  String? _selectedStatut;
  double _pourcentage = 0;

  List<Eleve> _eleves = [];
  List<Sourate> _sourates = [];
  bool _isLoading = false;
  bool _isLoadingData = true;

  final List<Map<String, dynamic>> _statuts = [
    {'value': 'en_cours', 'label': 'En cours', 'icon': Icons.timelapse, 'color': Colors.orange},
    {'value': 'termine', 'label': 'Terminé', 'icon': Icons.check_circle, 'color': Colors.green},
    {'value': 'revise', 'label': 'En révision', 'icon': Icons.replay, 'color': Colors.blue},
  ];

  @override
  void initState() {
    super.initState();
    _notesController.text = widget.progression?.notes ?? '';
    _selectedEleveId = widget.progression?.eleve;
    _selectedSourateId = widget.progression?.sourate.id;
    _selectedStatut = widget.progression?.statut ?? 'en_cours';
    _pourcentage = widget.progression?.pourcentageMemorisation.toDouble() ?? 0;
    _loadData();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final eleves = await ApiService.getEleves();
      final sourates = await ApiService.getSourates();
      if (mounted) {
        setState(() {
          _eleves = eleves;
          _sourates = sourates;
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingData = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  Future<void> _saveProgression() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEleveId == null || _selectedSourateId == null || _selectedStatut == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      if (widget.progression == null) {
        await ApiService.createProgressionCoran(
          eleveId: _selectedEleveId!,
          sourateId: _selectedSourateId!,
          pourcentage: _pourcentage.toInt(),
          statut: _selectedStatut!,
          notes: _notesController.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Progression ajoutée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await ApiService.updateProgressionCoran(
          id: widget.progression!.id,
          eleveId: _selectedEleveId!,
          sourateId: _selectedSourateId!,
          pourcentage: _pourcentage.toInt(),
          statut: _selectedStatut!,
          notes: _notesController.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Progression modifiée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
      if (mounted) {
        Navigator.pop(context, true);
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
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.progression != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier Progression' : 'Ajouter Progression'),
        backgroundColor: Colors.green[700],
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Élève
              DropdownButtonFormField<int>(
                value: _selectedEleveId,
                decoration: InputDecoration(
                  labelText: 'Élève *',
                  prefixIcon: Icon(Icons.person, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _eleves.map((e) {
                  return DropdownMenuItem(
                    value: e.id,
                    child: Text('${e.prenom} ${e.nom}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedEleveId = value);
                },
                validator: (value) =>
                value == null ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),

              // Sourate
              DropdownButtonFormField<int>(
                value: _selectedSourateId,
                decoration: InputDecoration(
                  labelText: 'Sourate *',
                  prefixIcon: Icon(Icons.book, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _sourates.map((s) {
                  return DropdownMenuItem(
                    value: s.id,
                    child: Text('${s.numero}. ${s.nomFrancais}'),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedSourateId = value);
                },
                validator: (value) =>
                value == null ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),

              // Statut
              DropdownButtonFormField<String>(
                value: _selectedStatut,
                decoration: InputDecoration(
                  labelText: 'Statut *',
                  prefixIcon: Icon(Icons.flag, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _statuts.map((statut) {
                  return DropdownMenuItem<String>(
                    value: statut['value'],
                    child: Row(
                      children: [
                        Icon(
                          statut['icon'],
                          size: 20,
                          color: statut['color'],
                        ),
                        const SizedBox(width: 8),
                        Text(statut['label']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedStatut = value);
                },
                validator: (value) =>
                value == null ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 24),

              // Pourcentage de mémorisation
              Text(
                'Pourcentage de mémorisation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Slider(
                      value: _pourcentage,
                      min: 0,
                      max: 100,
                      divisions: 20,
                      label: '${_pourcentage.toInt()}%',
                      activeColor: Colors.green[700],
                      onChanged: (value) {
                        setState(() => _pourcentage = value);
                      },
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green[700],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${_pourcentage.toInt()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Barre de progression visuelle
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _pourcentage / 100,
                  backgroundColor: Colors.grey[200],
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Colors.green[700]!,
                  ),
                  minHeight: 20,
                ),
              ),
              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 4,
                decoration: InputDecoration(
                  labelText: 'Notes',
                  prefixIcon: const Padding(
                    padding: EdgeInsets.only(bottom: 60),
                    child: Icon(Icons.note),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'Observations, remarques...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Bouton
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveProgression,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                    isEdit ? 'MODIFIER' : 'ENREGISTRER',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}