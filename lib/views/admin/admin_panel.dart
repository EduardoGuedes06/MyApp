import 'package:flutter/material.dart';
import '../../services/mock_service.dart';

class AdminPanel extends StatelessWidget {
  final MockService _service = MockService();

  AdminPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Controle de Acessos"),
        backgroundColor: Colors.red.shade900,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              _service.liberarAcesso("vendedor_novo@bio.com", "LINK-GERADO");
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Acesso para Vendedor liberado via link!"),
                ),
              );
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _service.solicitacoesStream,
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Text("Nenhuma solicitação de acesso pendente."),
            );
          }

          final lista = snapshot.data!;
          lista.sort(
            (a, b) => (b['data'] as DateTime).compareTo(a['data'] as DateTime),
          );

          return ListView.builder(
            itemCount: lista.length,
            itemBuilder: (context, index) {
              final solicitacao = lista[index];
              final String dataFormatada =
                  "${solicitacao['data'].day}/${solicitacao['data'].month} ${solicitacao['data'].hour}:${solicitacao['data'].minute}";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: ListTile(
                  isThreeLine: true,
                  leading: CircleAvatar(
                    backgroundColor: solicitacao['tipo'] == 'VENDEDOR'
                        ? Colors.blue
                        : Colors.green,
                    child: Icon(
                      solicitacao['tipo'] == 'VENDEDOR'
                          ? Icons.delivery_dining
                          : Icons.person,
                      color: Colors.white,
                    ),
                  ),
                  title: Text(
                    "${solicitacao['nome']} [${solicitacao['tipo']}]",
                  ),
                  subtitle: Text(
                    "E-mail: ${solicitacao['email']}\n"
                    "Dispositivo: ${solicitacao['dispositivo']}\n"
                    "Data: $dataFormatada",
                  ),
                  trailing: ElevatedButton(
                    onPressed: () => _service.liberarAcesso(
                      solicitacao['email'],
                      solicitacao['id'],
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade700,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text("LIBERAR"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
