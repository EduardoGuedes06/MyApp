import 'package:flutter/material.dart';
import '../services/mock_service.dart';

class RegisterFinalizeView extends StatefulWidget {
  const RegisterFinalizeView({super.key});

  @override
  State<RegisterFinalizeView> createState() => _RegisterFinalizeViewState();
}

class _RegisterFinalizeViewState extends State<RegisterFinalizeView> {
  final _codeController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _service = MockService();

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  @override
  void dispose() {
    _codeController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _finalizar() {
    final codigo = _codeController.text.trim();
    final email = _emailController.text.trim().toLowerCase();
    final senha = _passwordController.text;

    if (email.isEmpty || senha.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Preencha todos os campos.")),
      );
      return;
    }

    if (_service.validarCodigo(codigo)) {
      _service.finalizarCadastro(email, senha, codigo);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Conta ativada com sucesso! Bem-vindo."),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context); // Volta para o login
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Código de convite inválido ou expirado."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: Text(
          "ATIVAR CONTA",
          style: TextStyle(color: primaryGold, fontSize: 16, letterSpacing: 2),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryGold),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Insira sua chave de acesso",
              style: TextStyle(
                color: primaryGold,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Utilize o código enviado pelo administrador após a análise do seu CPF.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),
            _buildField(
              _codeController,
              "Código de Convite (CONV-XXX)",
              Icons.vpn_key_outlined,
            ),
            const SizedBox(height: 16),
            _buildField(
              _emailController,
              "Confirme seu E-mail",
              Icons.email_outlined,
            ),
            const SizedBox(height: 16),
            _buildField(
              _passwordController,
              "Crie sua Senha",
              Icons.lock_outline,
              isPassword: true,
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _finalizar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "ATIVAR AGORA",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField(
    TextEditingController controller,
    String label,
    IconData icon, {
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
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: primaryGold),
        ),
      ),
    );
  }
}
