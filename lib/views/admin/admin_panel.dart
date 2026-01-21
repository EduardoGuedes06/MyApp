import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Para copiar o código para o clipboard
import '../../services/mock_service.dart';

class AdminPanel extends StatelessWidget {
  final MockService _service = MockService();

  AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Triagem de Perfis"),
        backgroundColor: Colors.red.shade900,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.solicitacoesStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Nenhum pedido de análise pendente."),
            );
          }

          final lista = snapshot.data!;
          // Ordenação por data: Mais recentes primeiro
          lista.sort(
            (a, b) => (b['data'] as DateTime).compareTo(a['data'] as DateTime),
          );

          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final solicitacao = lista[index];
              final DateTime data = solicitacao['data'];
              final String dataFormatada =
                  "${data.day}/${data.month} ${data.hour}:${data.minute.toString().padLeft(2, '0')}";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                elevation: 3,
                child: ListTile(
                  isThreeLine: true,
                  leading: const CircleAvatar(
                    backgroundColor: Colors.grey,
                    child: Icon(Icons.assignment_ind, color: Colors.white),
                  ),
                  title: Text(
                    solicitacao['nome'],
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    "E-mail: ${solicitacao['email']}\n"
                    "CPF: ${solicitacao['cpf']}\n"
                    "Data: $dataFormatada",
                  ),
                  trailing: ElevatedButton(
                    onPressed: () {
                      // Gera o convite e remove da fila
                      String codigo = _service.aprovarEGerarConvite(
                        solicitacao['id'],
                      );

                      // Mostra o código gerado para o Admin copiar/enviar
                      _mostrarCodigoGerado(
                        context,
                        codigo,
                        solicitacao['nome'],
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade800,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("GERAR CONVITE"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Dialog para exibir o código gerado
  void _mostrarCodigoGerado(BuildContext context, String codigo, String nome) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Convite para $nome"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Código gerado com sucesso:"),
            const SizedBox(height: 15),
            SelectableText(
              codigo,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.green,
                letterSpacing: 2,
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
                const SnackBar(
                  content: Text("Código copiado para a área de transferência!"),
                ),
              );
            },
            child: const Text("COPIAR E FECHAR"),
          ),
        ],
      ),
    );
  }
}
