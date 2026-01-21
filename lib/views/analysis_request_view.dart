import 'package:flutter/material.dart';
import '../services/mock_service.dart';

class AnalysisRequestView extends StatefulWidget {
  const AnalysisRequestView({super.key});

  @override
  State<AnalysisRequestView> createState() => _AnalysisRequestViewState();
}

class _AnalysisRequestViewState extends State<AnalysisRequestView> {
  final _nameController = TextEditingController();
  final _cpfController = TextEditingController();
  final _emailController = TextEditingController();
  final _service = MockService();

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  void _enviar() {
    if (_nameController.text.isNotEmpty && _cpfController.text.isNotEmpty) {
      // Envia para o MockService (que está na RAM)
      _service.enviarParaAnalise(
        nome: _nameController.text,
        cpf: _cpfController.text,
        email: _emailController.text,
      );

      // Feedback visual e volta para o login
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: primaryGold,
          content: const Text(
            "SOLICITAÇÃO ENVIADA. AGUARDE A ANÁLISE.",
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
        ),
      );
      Navigator.pop(context); // Fecha a página e volta pro login
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: Text(
          "SOLICITAR ACESSO",
          style: TextStyle(color: primaryGold, letterSpacing: 2, fontSize: 14),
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
              "JUNTE-SE À ELITE",
              style: TextStyle(
                color: primaryGold,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Seus dados serão analisados manualmente pela nossa curadoria.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 40),

            _buildField(_nameController, "Nome Completo", Icons.person_outline),
            const SizedBox(height: 20),
            _buildField(
              _cpfController,
              "CPF",
              Icons.badge_outlined,
              isNumber: true,
            ),
            const SizedBox(height: 20),
            _buildField(
              _emailController,
              "E-mail para Convite",
              Icons.email_outlined,
            ),

            const SizedBox(height: 50),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: _enviar,
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  "ENVIAR PARA CURADORIA",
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
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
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
