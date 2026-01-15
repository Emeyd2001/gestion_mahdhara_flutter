import 'package:flutter/material.dart';
import '../models/eleve.dart';
import '../services/api_service.dart';

class EleveFormScreen extends StatefulWidget {
  final int parentId;
  final int mahadaraId;
  final Eleve? eleve;

  const EleveFormScreen({
    super.key,
    required this.parentId,
    required this.mahadaraId,
    this.eleve,
  });

  @override
  State<EleveFormScreen> createState() => _EleveFormScreenState();
}

class _EleveFormScreenState extends State<EleveFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _dateNaissanceController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.eleve?.nom ?? '');
    _prenomController = TextEditingController(text: widget.eleve?.prenom ?? '');
    _dateNaissanceController =
        TextEditingController(text: widget.eleve?.dateNaissance ?? '');
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _dateNaissanceController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    DateTime initialDate = widget.eleve != null
        ? DateTime.parse(widget.eleve!.dateNaissance)
        : DateTime(2015);
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1990),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      _dateNaissanceController.text =
      picked.toIso8601String().split('T')[0];
    }
  }

  Future<void> _saveEleve() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      if (widget.eleve == null) {
        await ApiService.createEleve(
          nom: _nomController.text,
          prenom: _prenomController.text,
          dateNaissance: _dateNaissanceController.text,
          parentId: widget.parentId,
          mahadaraId: widget.mahadaraId,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Élève ajouté avec succès')),
        );
      } else {
        await ApiService.updateEleve(
          eleveId: widget.eleve!.id,
          nom: _nomController.text,
          prenom: _prenomController.text,
          dateNaissance: _dateNaissanceController.text,
          parentId: widget.parentId,
          mahadaraId: widget.mahadaraId,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Élève modifié avec succès')),
        );
      }
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.eleve != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier Élève' : 'Ajouter Élève'),
        backgroundColor: Colors.green[700],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              TextFormField(
                controller: _nomController,
                decoration: InputDecoration(
                  labelText: 'Nom *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le nom est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _prenomController,
                decoration: InputDecoration(
                  labelText: 'Prénom *',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Le prénom est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _dateNaissanceController,
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: 'Date de naissance *',
                  hintText: 'YYYY-MM-DD',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  prefixIcon: const Icon(Icons.calendar_today),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'La date de naissance est obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _saveEleve,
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