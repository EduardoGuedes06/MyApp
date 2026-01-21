import 'package:flutter/material.dart';
import '../services/mock_service.dart';
import 'client/client_home.dart';
import 'seller/seller_dashboard.dart';
import 'admin/admin_panel.dart';
import 'register_finalize_view.dart'; // Importe a tela de código que criamos

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _service = MockService();

  // Estilo de cores da Tabacaria
  final Color primaryGold = const Color(0xFFD4AF37); // Dourado Envelhecido
  final Color darkBg = const Color(0xFF121212); // Preto Grafite
  final Color surfaceDark = const Color(0xFF1E1E1E); // Cinza Elevado

  void _tentarLogar() {
    final login = _emailController.text.trim().toLowerCase();
    final senha = _passwordController.text;

    // Chamada corrigida para o novo método do MockService
    final String? perfil = _service.obterPerfil(login, senha);

    if (perfil != null) {
      Widget proximaTela;

      // Agora decidimos a tela baseada no perfil retornado
      switch (perfil) {
        case 'ADMIN':
          proximaTela = AdminPanel();
          break;
        case 'VENDEDOR':
          proximaTela = SellerDashboard();
          break;
        case 'CLIENTE':
        default:
          proximaTela = ClientHome();
          break;
      }

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => proximaTela),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Usuário ou Senha incorretos."),
          backgroundColor: Colors.red.shade900,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(40.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo Estilizada
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: primaryGold, width: 2),
                ),
                child: Icon(Icons.auto_awesome, size: 60, color: primaryGold),
              ),
              const SizedBox(height: 24),
              Text(
                "BIOHEARTH",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                  color: primaryGold,
                ),
              ),
              const Text(
                "TABACARIA EXCLUSIVA",
                style: TextStyle(
                  color: Colors.grey,
                  letterSpacing: 2,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 50),

              // Campo de Usuário
              _buildTextField(
                controller: _emailController,
                label: "Usuário ou E-mail",
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 16),

              // Campo de Senha
              _buildTextField(
                controller: _passwordController,
                label: "Senha",
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 32),

              // Botão Entrar
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _tentarLogar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 5,
                  ),
                  child: const Text(
                    "ENTRAR NO SISTEMA",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Ações de Cadastro
              TextButton(
                onPressed: () => _abrirModalAnalise(),
                child: Text(
                  "Solicitar Análise de Perfil",
                  style: TextStyle(color: primaryGold.withOpacity(0.8)),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const RegisterFinalizeView(),
                    ),
                  );
                },
                child: const Text(
                  "Já possui um código? Ativar Conta",
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey),
        prefixIcon: Icon(icon, color: primaryGold),
        filled: true,
        fillColor: surfaceDark,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryGold),
        ),
      ),
    );
  }

  void _abrirModalAnalise() {
    final nameController = TextEditingController();
    final cpfController = TextEditingController();
    final reqEmailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: surfaceDark,
        title: Text(
          "SOLICITAR ACESSO",
          style: TextStyle(color: primaryGold, letterSpacing: 2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildModalField(nameController, "Nome Completo"),
            const SizedBox(height: 12),
            _buildModalField(cpfController, "CPF", isNumber: true),
            const SizedBox(height: 12),
            _buildModalField(reqEmailController, "E-mail de Contato"),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("CANCELAR", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  cpfController.text.isNotEmpty) {
                _service.enviarParaAnalise(
                  nome: nameController.text,
                  cpf: cpfController.text,
                  email: reqEmailController.text,
                );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Análise enviada! Aguarde seu convite."),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryGold,
              foregroundColor: Colors.black,
            ),
            child: const Text("ENVIAR"),
          ),
        ],
      ),
    );
  }

  Widget _buildModalField(
    TextEditingController controller,
    String label, {
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 14),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: primaryGold),
        ),
      ),
    );
  }
}
