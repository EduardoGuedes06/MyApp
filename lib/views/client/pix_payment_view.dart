import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/mock_service.dart';
import 'user_main_screen.dart'; // <--- IMPORTANTE: Importar a tela principal para manter o menu

class PixPaymentView extends StatefulWidget {
  const PixPaymentView({super.key});

  @override
  State<PixPaymentView> createState() => _PixPaymentViewState();
}

class _PixPaymentViewState extends State<PixPaymentView> {
  final MockService _service = MockService();
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  final String _chavePix = "pix-exclusivo-biohearth-2026-vendas";

  void _confirmarPagamento() {
    // 1. Atualiza o status de todos os pedidos no serviço
    _service.confirmarTodosPagamentosPendentes();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: surfaceDark,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Icon(Icons.check_circle_outline, color: primaryGold, size: 60),
        content: const Text(
          "PAGAMENTO EM ANÁLISE\n\nSeu pedido foi enviado para a curadoria. Aguarde a validação do administrador.",
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ElevatedButton(
                onPressed: () {
                  // 1. Fecha o Dialog
                  Navigator.of(context).pop();

                  // 2. Navega para a Tela Principal focando na aba de Pedidos (Index 2)
                  // O (route) => false limpa o histórico para o usuário não voltar ao Pix
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserMainScreen(initialIndex: 2),
                    ),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "VER MEUS PEDIDOS",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        title: const Text(
          "PAGAMENTO PIX",
          style: TextStyle(letterSpacing: 2, fontSize: 16),
        ),
        iconTheme: IconThemeData(color: primaryGold),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              const SizedBox(height: 20),
              Icon(Icons.qr_code_scanner, size: 200, color: primaryGold),
              const SizedBox(height: 32),
              const Text(
                "ESCANEE O CÓDIGO OU COPIE A CHAVE",
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surfaceDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: primaryGold.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _chavePix,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.copy, color: primaryGold),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: _chavePix));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Chave Pix copiada!")),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                "IMPORTANTE:\nO status do pedido só mudará após a nossa conferência manual do comprovante.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 50),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _confirmarPagamento,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold,
                    foregroundColor: Colors.black,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "JÁ REALIZEI O PAGAMENTO",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
