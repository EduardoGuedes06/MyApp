import 'package:flutter/material.dart';
import '../services/mock_service.dart';
import 'client/client_home.dart';
import 'seller/seller_dashboard.dart';
import 'admin/admin_panel.dart';
import 'register_finalize_view.dart';
import 'analysis_request_view.dart'; // Importe a nova página aqui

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

    final String? perfil = _service.obterPerfil(login, senha);

    if (perfil != null) {
      Widget proximaTela;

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

              _buildTextField(
                controller: _emailController,
                label: "Usuário ou E-mail",
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 16),

              _buildTextField(
                controller: _passwordController,
                label: "Senha",
                icon: Icons.lock_outline,
                isPassword: true,
              ),

              const SizedBox(height: 32),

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

              // AÇÕES DE CADASTRO ATUALIZADAS
              TextButton(
                onPressed: () {
                  // NAVEGAÇÃO PARA A NOVA PÁGINA EM VEZ DO MODAL
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AnalysisRequestView(),
                    ),
                  );
                },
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
}
