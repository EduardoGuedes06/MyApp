import 'package:app/views/admin/pages/consulta/advanced_log_consultation.dart';
import 'package:app/views/admin/pages/consulta/advanced_access_history.dart';
import 'package:app/views/admin/pages/unified_detail_page.dart';
import 'package:flutter/material.dart';
import '../../../services/mock_service.dart';
import '../../../models/models.dart';

class ReportsTab extends StatelessWidget {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final MockService service = MockService();
    const Color primaryGold = Color(0xFFD4AF37);

    return StreamBuilder<void>(
      stream: service.userDataStream,
      builder: (context, _) {
        final List<Map<String, dynamic>> mixedData =
            service.obterRelatorioMisto();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  _buildHeaderButton(
                    context,
                    label: "CONSULTA AVANÇADA PEDIDOS",
                    icon: Icons.analytics_outlined,
                    color: primaryGold,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdvancedLogConsultationPage()),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _buildHeaderButton(
                    context,
                    label: "HISTÓRICO AVANÇADO ACESSOS",
                    icon: Icons.manage_accounts_outlined,
                    color: Colors.blueAccent,
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const AdvancedAccessHistoryPage()),
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Icon(Icons.swap_vert, color: Colors.grey, size: 14),
                  SizedBox(width: 8),
                  Text("FLUXO RECENTE (MISTO)",
                      style: TextStyle(
                          color: Colors.grey, fontSize: 10, letterSpacing: 1)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: mixedData.isEmpty
                  ? const Center(
                      child: Text("Nenhum registro encontrado.",
                          style: TextStyle(color: Colors.grey)))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: mixedData.length,
                      itemBuilder: (context, index) {
                        final item = mixedData[index];
                        final bool isPedido = item['tipo'] == 'PEDIDO';

                        return _buildMixedCard(
                            context, item, isPedido, primaryGold);
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeaderButton(BuildContext context,
      {required String label,
      required IconData icon,
      required Color color,
      required VoidCallback onPressed}) {
    return SizedBox(
      width: double.infinity,
      height: 40,
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: color.withOpacity(0.05),
          side: BorderSide(color: color.withOpacity(0.5), width: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          elevation: 0,
        ),
        onPressed: onPressed,
        icon: Icon(icon, color: color, size: 16),
        label: Text(label,
            style: TextStyle(
                color: color, fontSize: 10, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildMixedCard(BuildContext context, Map<String, dynamic> data,
      bool isPedido, Color primaryGold) {
    final DateTime date = data['data'] ?? DateTime.now();

    return Card(
      color: const Color(0xFF1E1E1E),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => UnifiedDetailPage(
                userRole: "ADMIN",
                order: isPedido ? data['item'] as Order : null,
                accessData:
                    !isPedido ? data['item'] as Map<String, dynamic> : null,
              ),
            ),
          );
        },
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isPedido
                ? primaryGold.withOpacity(0.1)
                : Colors.blueAccent.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isPedido ? Icons.shopping_bag_outlined : Icons.vpn_key_outlined,
            color: isPedido ? primaryGold : Colors.blueAccent,
            size: 18,
          ),
        ),
        title: Text(
          data['titulo']?.toString() ?? "REGISTRO SEM TÍTULO",
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          "${data['subtitulo'] ?? 'Sem informações'} | ${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}",
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.white10),
            borderRadius: BorderRadius.circular(4),
          ),
          child:
              const Icon(Icons.chevron_right, color: Colors.white24, size: 14),
        ),
      ),
    );
  }
}
