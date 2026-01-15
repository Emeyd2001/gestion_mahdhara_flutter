import 'package:flutter/material.dart';
import '../models/frais_fonctionnement.dart';
import '../models/mahadara.dart';
import '../services/api_service.dart';

class FraisFormPage extends StatefulWidget {
  final FraisFonctionnement? frais;

  const FraisFormPage({Key? key, this.frais}) : super(key: key);

  @override
  State<FraisFormPage> createState() => _FraisFormPageState();
}

class _FraisFormPageState extends State<FraisFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _montantController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dateController = TextEditingController();

  int? _selectedMahadaraId;
  String? _selectedTypeFrais;
  List<Mahdhara> _mahadaras = [];
  bool _isLoading = false;
  bool _isLoadingMahadaras = true;

  final List<Map<String, dynamic>> _typesFrais = [
    {'value': 'electricite', 'label': 'Électricité', 'icon': Icons.electric_bolt},
    {'value': 'eau', 'label': 'Eau', 'icon': Icons.water_drop},
    {'value': 'loyer', 'label': 'Loyer', 'icon': Icons.home},
    {'value': 'salaire', 'label': 'Salaire', 'icon': Icons.account_balance_wallet},
    {'value': 'fournitures', 'label': 'Fournitures', 'icon': Icons.shopping_cart},
    {'value': 'maintenance', 'label': 'Maintenance', 'icon': Icons.build},
    {'value': 'autre', 'label': 'Autre', 'icon': Icons.payment},
  ];

  @override
  void initState() {
    super.initState();
    _montantController.text = widget.frais?.montant.toString() ?? '';
    _descriptionController.text = widget.frais?.description ?? '';
    _dateController.text = widget.frais?.date ?? '';
    _selectedMahadaraId = widget.frais?.mahadaraId;
    _selectedTypeFrais = widget.frais?.typeFrais;
    _loadMahadaras();
  }

  @override
  void dispose() {
    _montantController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _loadMahadaras() async {
    try {
      final mahadaras = await ApiService.getMahadaras();
      if (mounted) {
        setState(() {
          _mahadaras = mahadaras;
          _isLoadingMahadaras = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingMahadaras = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
        );
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.frais != null
          ? DateTime.parse(widget.frais!.date)
          : DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _dateController.text = picked.toIso8601String().split('T')[0];
    }
  }

  Future<void> _saveFrais() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMahadaraId == null || _selectedTypeFrais == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final montant = double.parse(_montantController.text);

      if (widget.frais == null) {
        await ApiService.createFraisFonctionnement(
          mahadaraId: _selectedMahadaraId!,
          typeFrais: _selectedTypeFrais!,
          montant: montant,
          date: _dateController.text,
          description: _descriptionController.text,

        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Frais ajoutés avec succès')),
          );
        }
      } else {
        await ApiService.updateFraisFonctionnement(
          id: widget.frais!.id,
          mahadaraId: _selectedMahadaraId!,
          typeFrais: _selectedTypeFrais!,
          montant: montant,
          date: _dateController.text,
          description: _descriptionController.text,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Frais modifiés avec succès')),
          );
        }
      }
      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e')),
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
    final isEdit = widget.frais != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier Frais' : 'Ajouter Frais'),
        backgroundColor: Colors.green[700],
      ),
      body: _isLoadingMahadaras
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Mahadara
              DropdownButtonFormField<int>(
                value: _selectedMahadaraId,
                decoration: InputDecoration(
                  labelText: 'Mahadara *',
                  prefixIcon: Icon(Icons.mosque, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _mahadaras.map((m) {
                  return DropdownMenuItem(
                    value: m.id,
                    child: Text(m.nom),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedMahadaraId = value);
                },
                validator: (value) =>
                value == null ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),

              // Type de frais
              DropdownButtonFormField<String>(
                value: _selectedTypeFrais,
                decoration: InputDecoration(
                  labelText: 'Type de frais *',
                  prefixIcon: Icon(Icons.category, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: _typesFrais.map((type) {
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
                  setState(() => _selectedTypeFrais = value);
                },
                validator: (value) =>
                value == null ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),

              // Montant
              TextFormField(
                controller: _montantController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Montant (MRU) *',
                  prefixIcon: const Icon(Icons.attach_money),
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

              // Date
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: 'Date *',
                  prefixIcon: const Icon(Icons.calendar_today),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) =>
                value == null || value.isEmpty ? 'Champ obligatoire' : null,
              ),
              const SizedBox(height: 16),

              // Description
              TextFormField(
                controller: _descriptionController,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Description',
                  prefixIcon: const Icon(Icons.description),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Bouton
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveFrais,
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