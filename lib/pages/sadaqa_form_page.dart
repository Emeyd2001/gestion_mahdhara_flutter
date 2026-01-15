import 'package:flutter/material.dart';
import '../models/sadaqa.dart';
import '../models/eleve.dart';
import '../services/api_service.dart';

class SadaqaFormPage extends StatefulWidget {
  final Sadaqa? sadaqa;

  const SadaqaFormPage({Key? key, this.sadaqa}) : super(key: key);

  @override
  State<SadaqaFormPage> createState() => _SadaqaFormPageState();
}

class _SadaqaFormPageState extends State<SadaqaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _moisConcerneController = TextEditingController();
  final _parentIdController = TextEditingController();

  int? _selectedEleveId;
  String? _selectedTypePaiement;
  String? _selectedStatut;

  List<Eleve> _eleves = [];
  bool _isLoading = false;
  bool _isLoadingEleves = true;

  final List<Map<String, dynamic>> _typesPaiement = [
    {'value': 'mensuel', 'label': 'Contribution mensuelle', 'icon': Icons.calendar_month},
    {'value': 'ponctuel', 'label': 'Don ponctuel', 'icon': Icons.volunteer_activism},
    {'value': 'inscription', 'label': 'Frais d\'inscription', 'icon': Icons.app_registration},
  ];

  final List<Map<String, dynamic>> _statuts = [
    {'value': 'en_attente', 'label': 'En attente', 'icon': Icons.hourglass_empty, 'color': Colors.orange},
    {'value': 'paye', 'label': 'Payé', 'icon': Icons.check_circle, 'color': Colors.green},
    {'value': 'en_retard', 'label': 'En retard', 'icon': Icons.warning, 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    _montantController.text = widget.sadaqa?.montant.toString() ?? '';
    _descriptionController.text = widget.sadaqa?.description ?? '';
    _moisConcerneController.text = widget.sadaqa?.moisConcerne ?? '';
    _parentIdController.text = widget.sadaqa?.parent.toString() ?? '';
    _selectedEleveId = widget.sadaqa?.eleve as int?;
    _selectedTypePaiement = widget.sadaqa?.typePaiement ?? 'mensuel';
    _selectedStatut = widget.sadaqa?.statut ?? 'en_attente';
    _loadEleves();
  }

  @override
  void dispose() {
    _montantController.dispose();
    _descriptionController.dispose();
    _moisConcerneController.dispose();
    _parentIdController.dispose();
    super.dispose();
  }

  Future<void> _loadEleves() async {
    try {
      final eleves = await ApiService.getEleves();
      if (mounted) {
        setState(() {
          _eleves = eleves;
          _isLoadingEleves = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingEleves = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  Future<void> _pickMois() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.sadaqa?.moisConcerne != null && widget.sadaqa!.moisConcerne!.isNotEmpty
          ? DateTime.parse(widget.sadaqa!.moisConcerne!)
          : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      _moisConcerneController.text = picked.toIso8601String().split('T')[0];
    }
  }

  Future<void> _saveSadaqa() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedEleveId == null || _selectedTypePaiement == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs obligatoires')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final parentId = int.parse(_parentIdController.text);
      final montant = double.parse(_montantController.text);

      if (widget.sadaqa == null) {
        await ApiService.createSadaqa(
          parentId: parentId,
          eleveId: _selectedEleveId!,
          montant: montant,
          typePaiement: _selectedTypePaiement!,
          description: _descriptionController.text,
          moisConcerne: _moisConcerneController.text.isNotEmpty
              ? _moisConcerneController.text
              : null,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Paiement ajouté avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await ApiService.updateSadaqa(
          id: widget.sadaqa!.id,
          parentId: parentId,
          eleveId: _selectedEleveId!,
          montant: montant,
          typePaiement: _selectedTypePaiement!,
          statut: _selectedStatut!,
          description: _descriptionController.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Paiement modifié avec succès'),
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
    final isEdit = widget.sadaqa != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier Paiement' : 'Ajouter Paiement'),
        backgroundColor: Colors.green[700],
      ),
      body: _isLoadingEleves
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green[700]!, Colors.green[500]!],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.payment,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isEdit ? 'Modifier le paiement' : 'Nouveau paiement',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Remplissez tous les champs',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Parent ID
              TextFormField(
                controller: _parentIdController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'ID Parent *',
                  prefixIcon: Icon(Icons.person, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'ID du parent responsable du paiement',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
                  }
                  if (int.tryParse(value) == null) {
                    return 'ID invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Élève
              DropdownButtonFormField<int>(
                value: _selectedEleveId,
                decoration: InputDecoration(
                  labelText: 'Élève *',
                  prefixIcon: Icon(Icons.school, color: Colors.green[700]),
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
                value == null ? 'Veuillez sélectionner un élève' : null,
              ),
              const SizedBox(height: 16),

              // Montant
              TextFormField(
                controller: _montantController,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Montant (MRU) *',
                  prefixIcon: Icon(Icons.attach_money, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Montant invalide';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Type de paiement
              DropdownButtonFormField<String>(
                value: _selectedTypePaiement,
                decoration: InputDecoration(
                  labelText: 'Type de paiement *',
                  prefixIcon: Icon(Icons.category, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _typesPaiement.map((type) {
                  return DropdownMenuItem<String>(
                    value: type['value'],
                    child: Row(
                      children: [
                        Icon(type['icon'], size: 20),
                        const SizedBox(width: 8),
                        Text(type['label']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedTypePaiement = value);
                },
                validator: (value) =>
                value == null ? 'Veuillez sélectionner un type' : null,
              ),
              const SizedBox(height: 16),

              // Statut (si modification)
              if (isEdit)
                DropdownButtonFormField<String>(
                  value: _selectedStatut,
                  decoration: InputDecoration(
                    labelText: 'Statut *',
                    prefixIcon: Icon(Icons.info, color: Colors.green[700]),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  items: _statuts.map((statut) {
                    return DropdownMenuItem<String>(
                      value: statut['value'],
                      child: Row(
                        children: [
                          Icon(statut['icon'], color: statut['color'], size: 20),
                          const SizedBox(width: 8),
                          Text(statut['label']),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() => _selectedStatut = value);
                  },
                ),
              if (isEdit) const SizedBox(height: 16),

              // Mois concerné
              TextFormField(
                controller: _moisConcerneController,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'Mois concerné',
                  prefixIcon: Icon(Icons.calendar_today, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () {
                      _moisConcerneController.clear();
                    },
                  ),
                ),
                onTap: _pickMois,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description / Notes',
                  prefixIcon: Icon(Icons.note, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 32),

              // Boutons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isLoading ? null : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Annuler',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveSadaqa,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green[700],
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                          : Text(
                        isEdit ? 'Modifier' : 'Enregistrer',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}