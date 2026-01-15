import 'package:flutter/material.dart';
import '../models/sourate.dart';
import '../services/api_service.dart';

class SourateFormPage extends StatefulWidget {
  final Sourate? sourate;

  const SourateFormPage({Key? key, this.sourate}) : super(key: key);

  @override
  State<SourateFormPage> createState() => _SourateFormPageState();
}

class _SourateFormPageState extends State<SourateFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _numeroController = TextEditingController();
  final _nomArabeController = TextEditingController();
  final _nomFrancaisController = TextEditingController();
  final _nombreVersetsController = TextEditingController();

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.sourate != null) {
      _numeroController.text = widget.sourate!.numero.toString();
      _nomArabeController.text = widget.sourate!.nomArabe;
      _nomFrancaisController.text = widget.sourate!.nomFrancais;
      _nombreVersetsController.text = widget.sourate!.nombreVersets.toString();
    }
  }

  @override
  void dispose() {
    _numeroController.dispose();
    _nomArabeController.dispose();
    _nomFrancaisController.dispose();
    _nombreVersetsController.dispose();
    super.dispose();
  }

  Future<void> _saveSourate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final numero = int.parse(_numeroController.text);
      final nombreVersets = int.parse(_nombreVersetsController.text);

      if (widget.sourate == null) {
        // Création
        await ApiService.createSourate(
          numero: numero,
          nomArabe: _nomArabeController.text,
          nomFrancais: _nomFrancaisController.text,
          nombreVersets: nombreVersets,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Sourate ajoutée avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        // Modification
        await ApiService.updateSourate(
          id: widget.sourate!.id,
          numero: numero,
          nomArabe: _nomArabeController.text,
          nomFrancais: _nomFrancaisController.text,
          nombreVersets: nombreVersets,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('✅ Sourate modifiée avec succès'),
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
    final isEdit = widget.sourate != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier Sourate' : 'Ajouter Sourate'),
        backgroundColor: Colors.green[700],
      ),
      body: Form(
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
                    colors: [Colors.green [700]!, Colors.purple[500]!],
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
                        Icons.menu_book,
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
                            isEdit ? 'Modifier la sourate' : 'Nouvelle sourate',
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

              // Numéro de la sourate
              TextFormField(
                controller: _numeroController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Numéro *',
                  prefixIcon: Icon(Icons.numbers, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'Numéro de la sourate (1-114)',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
                  }
                  final numero = int.tryParse(value);
                  if (numero == null || numero < 1 || numero > 114) {
                    return 'Le numéro doit être entre 1 et 114';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nom en arabe
              TextFormField(
                controller: _nomArabeController,
                textDirection: TextDirection.rtl,
                decoration: InputDecoration(
                  labelText: 'Nom en arabe *',
                  prefixIcon: Icon(Icons.language, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'Écrivez le nom en arabe',
                ),
                style: const TextStyle(fontSize: 20),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nom en français
              TextFormField(
                controller: _nomFrancaisController,
                decoration: InputDecoration(
                  labelText: 'Nom en français *',
                  prefixIcon: Icon(Icons.translate, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'Translittération française',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Nombre de versets
              TextFormField(
                controller: _nombreVersetsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Nombre de versets *',
                  prefixIcon: Icon(Icons.format_list_numbered, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'Nombre total de versets',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
                  }
                  final nombre = int.tryParse(value);
                  if (nombre == null || nombre < 1) {
                    return 'Le nombre doit être supérieur à 0';
                  }
                  return null;
                },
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
                      onPressed: _isLoading ? null : _saveSourate,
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