import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../services/mock_service.dart';
import '../../../models/models.dart';

class UnifiedDetailPage extends StatelessWidget {
  final Order? order;
  final Map<String, dynamic>? accessData;
  final String userRole; // ADMIN, VENDEDOR, CLIENTE

  const UnifiedDetailPage({
    super.key,
    this.order,
    this.accessData,
    required this.userRole,
  });

  @override
  Widget build(BuildContext context) {
    const Color primaryGold = Color(0xFFD4AF37);
    final bool isOrder = order != null;

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        title: Text(
          isOrder ? "DETALHES DO PEDIDO" : "DETALHES DO ACESSO",
          style: const TextStyle(
              color: primaryGold,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusHeader(isOrder, primaryGold),
            const SizedBox(height: 25),
            if (isOrder)
              ..._buildOrderSections(primaryGold)
            else
              ..._buildAccessSections(primaryGold),
            const SizedBox(height: 30),
            _buildBottomAction(context, isOrder, primaryGold),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusHeader(bool isOrder, Color gold) {
    String status =
        isOrder ? order!.status.name.toUpperCase() : accessData!['status'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: gold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: gold.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Text("STATUS ATUAL",
              style: TextStyle(
                  color: Colors.grey,
                  fontSize: 9,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          Text(status,
              style: TextStyle(
                  color: gold, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  List<Widget> _buildOrderSections(Color gold) {
    return [
      _sectionTitle("ITENS DO PEDIDO"),
      ...order!.items.map((i) => ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(i.product.realName,
                style: const TextStyle(color: Colors.white, fontSize: 13)),
            trailing: Text("${i.quantity}x",
                style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
          )),
      const Divider(color: Colors.white10),
      _infoRow("TOTAL", "R\$ ${order!.totalAmount.toStringAsFixed(2)}",
          isBold: true, color: gold),
      const SizedBox(height: 20),
      _sectionTitle("LOGÍSTICA"),
      _infoRow("ENTREGA PARA", order!.userId),
      _infoRow("LOCAL", order!.userLocation),
      _infoRow("CÓD. SEGURANÇA", order!.securityCode, color: gold),
    ];
  }

  List<Widget> _buildAccessSections(Color gold) {
    return [
      _sectionTitle("DADOS DO USUÁRIO"),
      _infoRow("NOME", accessData!['nome'].toUpperCase()),
      _infoRow("CPF", accessData!['cpf']),
      _infoRow("E-MAIL", accessData!['email']),
      _infoRow("PERFIL ATRIBUÍDO", accessData!['perfil'],
          color: Colors.blueAccent),
      const SizedBox(height: 20),
      _sectionTitle("SEGURANÇA"),
      _infoRow("CÓDIGO GERADO", accessData!['codigoGerado'],
          isBold: true, color: gold),
      _infoRow("DATA APROVAÇÃO", accessData!['dataHistorico'].substring(0, 10)),
    ];
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 10, bottom: 15),
      child: Text(title,
          style: const TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1)),
    );
  }

  Widget _infoRow(String label, String value,
      {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 11)),
          Text(value,
              style: TextStyle(
                  color: color ?? Colors.white,
                  fontSize: 11,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  Widget _buildBottomAction(BuildContext context, bool isOrder, Color gold) {
    if (!isOrder && userRole == "ADMIN") {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF25D366)),
          onPressed: () =>
              Share.share("Convite BIOHEARTH: ${accessData!['codigoGerado']}"),
          icon: const Icon(Icons.share, color: Colors.white, size: 18),
          label: const Text("REENVIAR CÓDIGO",
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ),
      );
    }
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(side: BorderSide(color: gold)),
        onPressed: () => Navigator.pop(context),
        child: Text("VOLTAR",
            style: TextStyle(color: gold, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
