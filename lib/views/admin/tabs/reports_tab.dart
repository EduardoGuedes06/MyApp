import 'package:app/views/admin/tabs/advanced_log_consultation.dart';
import 'package:flutter/material.dart';
import '../../../services/mock_service.dart';
import '../../../models/models.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);

    return StreamBuilder<List<Order>>(
      stream: service.ordersStream,
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        if (orders.isEmpty) {
          return const Center(
            child: Text(
              "Nenhum registro encontrado.",
              style: TextStyle(color: Colors.grey),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                height: 45,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryGold.withOpacity(0.1),
                    side: const BorderSide(color: primaryGold, width: 0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdvancedLogConsultationPage(),
                    ),
                  ),
                  icon: const Icon(
                    Icons.analytics_outlined,
                    color: primaryGold,
                    size: 18,
                  ),
                  label: const Text(
                    "ABRIR CONSULTA AVANÇADA",
                    style: TextStyle(
                      color: primaryGold,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: orders.length,
                itemBuilder: (context, index) {
                  final o = orders[index];
                  final statusNames = [
                    "PENDENTE PIX",
                    "TRIAGEM ADMIN",
                    "NA FILA",
                    "DOCS PENDENTES",
                    "EM ROTA",
                    "CHEGOU AO LOCAL",
                    "AGUARD. CLIENTE",
                    "ENTREGUE",
                    "REJEITADO",
                  ];
                  return Card(
                    color: const Color(0xFF1E1E1E),
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      title: Text(
                        "PEDIDO #${o.id.split('-').last.substring(0, 5)}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        "${statusNames[o.status.index]} | ${o.createdAt.day}/${o.createdAt.month}",
                        style: TextStyle(
                          color: o.status == OrderStatus.delivered
                              ? Colors.green
                              : (o.status == OrderStatus.rejected
                                    ? Colors.red
                                    : Colors.grey),
                          fontSize: 11,
                        ),
                      ),
                      trailing: Text(
                        "R\$ ${o.totalAmount.toStringAsFixed(2)}",
                        style: const TextStyle(
                          color: primaryGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
