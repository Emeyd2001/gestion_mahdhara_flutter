import 'package:flutter/material.dart';
import '../models/enseignant.dart';
import '../models/mahadara.dart';
import '../services/api_service.dart';

class EnseignantFormPage extends StatefulWidget {
  final Enseignant? enseignant;

  const EnseignantFormPage({Key? key, this.enseignant}) : super(key: key);

  @override
  State<EnseignantFormPage> createState() => _EnseignantFormPageState();
}

class _EnseignantFormPageState extends State<EnseignantFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _userIdController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _specialiteController = TextEditingController();

  int? _selectedMahadaraId;
  List<Mahdhara> _mahdharas = [];
  bool _isLoading = false;
  bool _isLoadingData = true;

  @override
  void initState() {
    super.initState();
    _userIdController.text = widget.enseignant?.user.id.toString() ?? '';
    _telephoneController.text = widget.enseignant?.telephone ?? '';
    _specialiteController.text = widget.enseignant?.specialite ?? '';
    _selectedMahadaraId = widget.enseignant?.mahadara.id;
    _loadMahadaras();
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _telephoneController.dispose();
    _specialiteController.dispose();
    super.dispose();
  }

  Future<void> _loadMahadaras() async {
    try {
      print('🔵 Loading mahadaras...');
      final mahadaras = await ApiService.getMahadaras();
      print('✅ Loaded ${mahadaras.length} mahadaras');

      if (mounted) {
        setState(() {
          _mahdharas = mahadaras;
          _isLoadingData = false;
        });
      }
    } catch (e) {
      print('❌ Error loading mahadaras: $e');
      if (mounted) {
        setState(() => _isLoadingData = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur chargement mahadaras: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveEnseignant() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedMahadaraId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez sélectionner une mahadara')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final userId = int.parse(_userIdController.text);

      if (widget.enseignant == null) {
        // CRÉATION
        await ApiService.createEnseignantFromUser(
          userId: userId,
          mahadaraId: _selectedMahadaraId!,
          telephone: _telephoneController.text,
          specialite: _specialiteController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Enseignant créé avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // MODIFICATION
        await ApiService.updateEnseignant(
          id: widget.enseignant!.id,
          userId: userId,
          mahdharaId: _selectedMahadaraId!,
          telephone: _telephoneController.text,
          specialite: _specialiteController.text,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Enseignant modifié avec succès'),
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
    final isEdit = widget.enseignant != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier Enseignant' : 'Ajouter Enseignant'),
        backgroundColor: Colors.green[700],
      ),
      body: _isLoadingData
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Chargement...'),
          ],
        ),
      )
          : _mahdharas.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red[300]),
            const SizedBox(height: 16),
            const Text(
              'Aucune mahadara disponible',
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadMahadaras,
              child: const Text('Réessayer'),
            ),
          ],
        ),
      )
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
                        Icons.school,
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
                            isEdit ? 'Modifier l\'enseignant' : 'Nouvel enseignant',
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

              // ID Utilisateur
              TextFormField(
                controller: _userIdController,
                keyboardType: TextInputType.number,
                enabled: !isEdit,
                decoration: InputDecoration(
                  labelText: 'ID Utilisateur *',
                  prefixIcon: Icon(Icons.person, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'Entrez l\'ID de l\'utilisateur',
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
                items: _mahdharas.map((mahadara) {
                  return DropdownMenuItem<int>(
                    value: mahadara.id,
                    child: Text(mahadara.nom),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedMahadaraId = value);
                },
                validator: (value) {
                  if (value == null) {
                    return 'Veuillez sélectionner une mahadara';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Téléphone
              TextFormField(
                controller: _telephoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Téléphone *',
                  prefixIcon: Icon(Icons.phone, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le téléphone est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Spécialité
              TextFormField(
                controller: _specialiteController,
                decoration: InputDecoration(
                  labelText: 'Spécialité',
                  prefixIcon: Icon(Icons.star, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  hintText: 'Ex: Tajweed, Tahfiz, Fiqh...',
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
                      onPressed: _isLoading ? null : _saveEnseignant,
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
                          fontWeight: FontWeight.bold,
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