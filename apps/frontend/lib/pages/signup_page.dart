import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../models/user.dart';

/// Page d'inscription (séparée pour la clarté du projet)
class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  final RegExp _namePattern = RegExp(r'^[A-Za-z0-9]+_[A-Za-z]+\.[A-Za-z]+$');

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final email = _emailController.text.trim();
    final nom = _nameController.text.trim();
    final pwd = _passwordController.text;

    final parts = nom.split('_');
    final level = parts[0];
    final rest = parts.sublist(1).join('_');
    final dotIndex = rest.indexOf('.');

    final rawLast = rest.substring(0, dotIndex);
    final rawFirst = rest.substring(dotIndex + 1);

    final lastUpper = rawLast.toUpperCase();
    final firstCap = rawFirst.isEmpty
        ? rawFirst
        : (rawFirst[0].toUpperCase() + rawFirst.substring(1).toLowerCase());

    final normalizedNom = '${level}_$lastUpper.$firstCap';

    try {
      final result = await ApiService.register(email, normalizedNom, 'utilisateur', pwd);

      if (!mounted) return;

      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inscription réussie !')),
        );

        Navigator.pushReplacementNamed(
          context, 
          '/home',
          arguments: User(email: email, role: UserRole.utilisateur),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? "Erreur lors de l'inscription.")),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Une erreur est survenue : $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inscription"),
        backgroundColor: Colors.redAccent.shade700,
      ),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(24.0),
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Form(
            key: _formKey, // La clé globale est maintenant bien rattachée au Form
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.person_add, size: 48, color: Colors.redAccent.shade700),
                  const SizedBox(height: 16),
                  const Text(
                    'Créer un compte',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),

                  // Champ : Nom
                  TextFormField(
                    controller: _nameController,
                    keyboardType: TextInputType.name,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      hintText: 'Niveau_NOM.Prenom',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez remplir ce champ.';
                      }
                      if (!_namePattern.hasMatch(value.trim())) {
                        return 'Format requis: "Niveau_NOM.Prenom" (ex: B2ipi_DIOURI.Reda).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Champ : Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Veuillez entrer un email.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Champ : Mot de passe
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Mot de passe',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Veuillez entrer un mot de passe.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Bouton de validation
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.shade700,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    onPressed: _isLoading ? null : _handleSignup,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text('S\'inscrire'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}