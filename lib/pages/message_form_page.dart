import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../models/eleve.dart';
import '../services/api_service.dart';

class MessageFormPage extends StatefulWidget {
  final MessageModel? replyTo;

  const MessageFormPage({Key? key, this.replyTo}) : super(key: key);

  @override
  State<MessageFormPage> createState() => _MessageFormPageState();
}

class _MessageFormPageState extends State<MessageFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _sujetController = TextEditingController();
  final _contenuController = TextEditingController();
  final _destinataireIdController = TextEditingController();

  int? _selectedEleveId;
  List<Eleve> _eleves = [];
  bool _isLoading = false;
  bool _isLoadingEleves = true;

  @override
  void initState() {
    super.initState();
    if (widget.replyTo != null) {
      _sujetController.text = 'Re: ${widget.replyTo!.sujet}';
      _destinataireIdController.text = widget.replyTo!.expediteur.id.toString();
      _selectedEleveId = widget.replyTo!.eleve?.id;
    }
    _loadEleves();
  }

  @override
  void dispose() {
    _sujetController.dispose();
    _contenuController.dispose();
    _destinataireIdController.dispose();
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
          SnackBar(content: Text('Erreur chargement élèves: $e')),
        );
      }
    }
  }

  Future<void> _sendMessage() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final destinataireId = int.parse(_destinataireIdController.text);

      await ApiService.createMessage(
        destinataireId: destinataireId,
        sujet: _sujetController.text,
        contenu: _contenuController.text,
        eleveId: _selectedEleveId,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Message envoyé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('❌ $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 5),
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
    final isReply = widget.replyTo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isReply ? 'Répondre au message' : 'Nouveau Message'),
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
                    colors: [Colors.green[700]!, Colors.green[700]!],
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
                        Icons.send,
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
                            isReply ? 'Répondre' : 'Nouveau message',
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

              // Message original (si réponse)
              if (isReply) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green[700]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.reply, size: 16, color: Colors.green[700]),
                          const SizedBox(width: 8),
                          Text(
                            'En réponse à:',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.green[700],
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.replyTo!.sujet,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.replyTo!.contenu,
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.green[700],
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
              ],

              // ID Destinataire
              TextFormField(
                controller: _destinataireIdController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'ID Destinataire *',
                  prefixIcon: Icon(Icons.person, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  helperText: 'ID de l\'utilisateur destinataire',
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

              // Élève concerné (optionnel)
              DropdownButtonFormField<int>(
                value: _selectedEleveId,
                decoration: InputDecoration(
                  labelText: 'Élève concerné (optionnel)',
                  prefixIcon: Icon(Icons.school, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Aucun élève'),
                  ),
                  ..._eleves.map((e) {
                    return DropdownMenuItem(
                      value: e.id,
                      child: Text('${e.prenom} ${e.nom}'),
                    );
                  }),
                ],
                onChanged: (value) {
                  setState(() => _selectedEleveId = value);
                },
              ),
              const SizedBox(height: 16),

              // Sujet
              TextFormField(
                controller: _sujetController,
                decoration: InputDecoration(
                  labelText: 'Sujet *',
                  prefixIcon: Icon(Icons.subject, color: Colors.green[700]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Contenu
              TextFormField(
                controller: _contenuController,
                maxLines: 8,
                decoration: InputDecoration(
                  labelText: 'Message *',
                  prefixIcon: Padding(
                    padding: const EdgeInsets.only(bottom: 120),
                    child: Icon(Icons.message, color: Colors.green[700]),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Champ obligatoire';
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
                      onPressed: _isLoading ? null : _sendMessage,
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
                          : const Text(
                        'Envoyer',
                        style: TextStyle(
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