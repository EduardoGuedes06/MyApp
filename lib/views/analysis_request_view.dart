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

  // NOVA VARIÁVEL
  String _perfilSolicitado = 'CLIENTE';

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  void _enviar() {
    if (_nameController.text.isNotEmpty && _cpfController.text.isNotEmpty) {
      _service.enviarParaAnalise(
        nome: _nameController.text,
        cpf: _cpfController.text,
        email: _emailController.text,
        perfil: _perfilSolicitado,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: primaryGold,
          content: Text(
            "SOLICITAÇÃO DE $_perfilSolicitado ENVIADA.",
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
      Navigator.pop(context);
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
              "JUNTE-SE À EQUIPE",
              style: TextStyle(
                color: primaryGold,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              "Selecione o tipo de conta e aguarde a curadoria.",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),

            // SELETOR DE PERFIL
            Row(
              children: [
                _buildTypeOption("CLIENTE", Icons.person),
                const SizedBox(width: 10),
                _buildTypeOption("VENDEDOR", Icons.moped),
              ],
            ),

            const SizedBox(height: 30),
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
                  "ENVIAR PARA ANÁLISE",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypeOption(String perfil, IconData icon) {
    bool isSelected = _perfilSolicitado == perfil;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _perfilSolicitado = perfil),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? primaryGold : surfaceDark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? primaryGold : Colors.white10,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected ? Colors.black : Colors.grey,
              ),
              const SizedBox(width: 8),
              Text(
                perfil == "VENDEDOR" ? "ENTREGADOR" : perfil,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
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
        labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
        prefixIcon: Icon(icon, color: primaryGold, size: 20),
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
