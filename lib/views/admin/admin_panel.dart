import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../services/mock_service.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final MockService _service = MockService();

  // Identidade visual da Tabacaria
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    // Garante que o Admin receba os dados persistidos do disco assim que a tela abrir
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _service.atualizarStreamAdmin();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        title: Text(
          "TRIAGEM DE ACESSOS",
          style: TextStyle(
            color: primaryGold,
            letterSpacing: 2,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: primaryGold),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.solicitacoesStream,
        builder: (context, snapshot) {
          // Debug para acompanhar no console
          if (snapshot.hasData) {
            debugPrint(
              "ADMIN_PANEL: ${snapshot.data!.length} solicitações encontradas.",
            );
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "Nenhuma análise pendente no radar.",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
              ),
            );
          }

          final lista = snapshot.data!;
          // Ordenação: Os dados persistidos como String precisam ser convertidos para DateTime
          lista.sort((a, b) {
            final dataA = a['data'] is String
                ? DateTime.parse(a['data'])
                : a['data'] as DateTime;
            final dataB = b['data'] is String
                ? DateTime.parse(b['data'])
                : b['data'] as DateTime;
            return dataB.compareTo(dataA);
          });

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final s = lista[index];
              final data = s['data'] is String
                  ? DateTime.parse(s['data'])
                  : s['data'] as DateTime;

              return Card(
                color: surfaceDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  side: BorderSide(color: primaryGold.withOpacity(0.2)),
                ),
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  title: Text(
                    s['nome'] ?? "Sem nome",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      "CPF: ${s['cpf']}\nEmail: ${s['email']}\nEnviado em: ${data.day}/${data.month} às ${data.hour}:${data.minute.toString().padLeft(2, '0')}",
                      style: TextStyle(
                        color: Colors.grey.shade400,
                        height: 1.5,
                      ),
                    ),
                  ),
                  trailing: ElevatedButton(
                    onPressed: () {
                      String codigo = _service.aprovarEGerarConvite(s['id']);
                      _mostrarCodigoGerado(context, codigo, s['nome']);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGold,
                      foregroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      "APROVAR",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _mostrarCodigoGerado(BuildContext context, String codigo, String nome) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: surfaceDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: primaryGold),
        ),
        title: Text(
          "CONVITE GERADO",
          style: TextStyle(color: primaryGold, letterSpacing: 2),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Chave de acesso para $nome:",
              style: const TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                codigo,
                style: TextStyle(
                  color: primaryGold,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: codigo));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: primaryGold,
                  content: const Text(
                    "Copiado! Envie ao cliente.",
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            },
            child: Text(
              "COPIAR E FECHAR",
              style: TextStyle(color: primaryGold, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}
