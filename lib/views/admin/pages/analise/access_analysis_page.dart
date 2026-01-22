import 'package:app/services/mock_service.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class AccessAnalysisPage extends StatelessWidget {
  final Map<String, dynamic> solicitacao;

  const AccessAnalysisPage({super.key, required this.solicitacao});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);
    final String perfil = solicitacao['perfil'] ?? "CLIENTE";

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: const Text(
          "ANÁLISE DE CADASTRO",
          style: TextStyle(
              color: primaryGold,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Card de Identidade do Usuário
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF1E1E1E),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.white10),
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white10,
                    child: Icon(Icons.person, color: primaryGold, size: 30),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    solicitacao['nome'].toString().toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16),
                  ),
                  Text(
                    perfil,
                    style: const TextStyle(
                        color: Colors.blueAccent,
                        fontSize: 10,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Detalhes Técnicos
            _buildInfoTile("CPF", solicitacao['cpf']),
            _buildInfoTile("E-MAIL", solicitacao['email']),
            _buildInfoTile("SOLICITADO EM", "22/01/2026"), // Exemplo estático

            const SizedBox(height: 40),

            // Botões de Ação
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onPressed: () {
                      // Lógica de rejeição pode vir aqui futuramente
                      Navigator.pop(context);
                    },
                    child: const Text("REJEITAR",
                        style: TextStyle(
                            color: Colors.redAccent,
                            fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGold,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                    ),
                    onPressed: () => _confirmarAprovacao(context, service),
                    child: const Text("APROVAR",
                        style: TextStyle(
                            color: Colors.black, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          Text(value,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _confirmarAprovacao(BuildContext context, MockService service) {
    final String nome = solicitacao['nome'];
    final String codigo = service.aprovarEGerarConvite(solicitacao['id']);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFD4AF37), width: 0.5)),
        title: const Text("ACESSO LIBERADO",
            style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("CÓDIGO GERADO:",
                style: TextStyle(color: Colors.grey, fontSize: 10)),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                  color: Colors.black, borderRadius: BorderRadius.circular(10)),
              child: Text(codigo,
                  style: const TextStyle(
                      color: Color(0xFFD4AF37),
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text("FECHAR", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF25D366)),
            onPressed: () => Share.share(
                "Olá $nome! Seu acesso foi aprovado. Código: $codigo"),
            icon: const Icon(Icons.share, color: Colors.white, size: 16),
            label: const Text("ENVIAR",
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
