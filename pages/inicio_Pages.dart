import 'package:flutter/material.dart';
import '../services/loja_service.dart';
import 'home_page.dart';

class InicioPage extends StatefulWidget {
  const InicioPage({super.key});

  @override
  State<InicioPage> createState() => _InicioPageState();
}

class _InicioPageState extends State<InicioPage> {
  final nomeController = TextEditingController();
  final emailController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final service = LojaService();

  void comecar() {
    if (!formKey.currentState!.validate()) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(
          nome: nomeController.text.trim(),
          email: emailController.text.trim(),
        ),
      ),
    );
  }

  @override
  void dispose() {
    nomeController.dispose();
    emailController.dispose();
    super.dispose();
  }

  InputDecoration _campo(String rotulo, IconData icone) => InputDecoration(
        labelText: rotulo,
        prefixIcon: Icon(icone),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );

  @override
  Widget build(BuildContext context) {
    const azul = Color(0xFF003D7A);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(25),
            child: Form(
              key: formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.health_and_safety, size: 85, color: azul),
                  const SizedBox(height: 15),
                  const Text(
                    'SANUS',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: azul,
                      letterSpacing: 3,
                    ),
                  ),
                  const Text(
                    'Sua saúde e bem-estar em primeiro lugar.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  const Text(
                    'Seja bem-vindo!',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                      color: azul,
                    ),
                  ),
                  const Text('Antes de começar, queremos conhecer você.'),
                  const SizedBox(height: 25),
                  TextFormField(
                    controller: nomeController,
                    decoration: _campo('Seu nome', Icons.person_outline),
                    validator: service.validarNome,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: _campo('Seu e-mail', Icons.email_outlined),
                    validator: service.validarEmail,
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    height: 55,
                    child: FilledButton.icon(
                      onPressed: comecar,
                      icon: const Icon(Icons.arrow_forward),
                      label: const Text('COMEÇAR'),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'É rápido e fácil começar sua experiência!',
                    textAlign: TextAlign.center,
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