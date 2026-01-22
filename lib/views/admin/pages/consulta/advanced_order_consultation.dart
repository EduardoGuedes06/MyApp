import 'package:flutter/material.dart';
import '../../../../services/mock_service.dart';
import '../../../../models/models.dart';
import '../unified_detail_page.dart';

class AdvancedOrderConsultationPage extends StatefulWidget {
  const AdvancedOrderConsultationPage({super.key});

  @override
  State<AdvancedOrderConsultationPage> createState() =>
      _AdvancedOrderConsultationPageState();
}

class _AdvancedOrderConsultationPageState
    extends State<AdvancedOrderConsultationPage> {
  final MockService _service = MockService();
  String _filtroStatus = 'TODOS';
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        title: Text(
          "AUDITORIA DE PEDIDOS",
          style: TextStyle(
              color: primaryGold,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2),
        ),
      ),
      body: Column(
        children: [
          _buildFilterChips(),
          Expanded(child: _buildOrderList()),
        ],
      ),
    );
  }

  Widget _buildFilterChips() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(vertical: 10),
      color: surfaceDark.withOpacity(0.5),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          _statusChip("TODOS"),
          _statusChip("DELIVERED"),
          _statusChip("REJECTED"),
          _statusChip("INTRANSIT"),
        ],
      ),
    );
  }

  Widget _statusChip(String label) {
    bool isSelected = _filtroStatus == label;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label,
            style: TextStyle(
                color: isSelected ? Colors.black : Colors.grey,
                fontSize: 10,
                fontWeight: FontWeight.bold)),
        selected: isSelected,
        selectedColor: primaryGold,
        backgroundColor: Colors.transparent,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
            side: BorderSide(color: isSelected ? primaryGold : Colors.white10)),
        onSelected: (val) => setState(() => _filtroStatus = label),
      ),
    );
  }

  Widget _buildOrderList() {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      builder: (context, snapshot) {
        final orders = snapshot.data ?? [];
        final filtered = orders.where((o) {
          if (_filtroStatus == 'TODOS') return true;
          return o.status.name.toUpperCase() == _filtroStatus;
        }).toList();

        if (filtered.isEmpty) {
          return const Center(
              child: Text("NENHUM PEDIDO NESTE FILTRO",
                  style: TextStyle(color: Colors.grey, fontSize: 11)));
        }

        return ListView.builder(
          itemCount: filtered.length,
          itemBuilder: (context, index) {
            final o = filtered[index];
            return _buildOrderTile(o);
          },
        );
      },
    );
  }

  Widget _buildOrderTile(Order o) {
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UnifiedDetailPage(userRole: "ADMIN", order: o),
        ),
      ),
      leading: CircleAvatar(
        backgroundColor: Colors.white.withOpacity(0.05),
        child: Icon(Icons.receipt_long, color: primaryGold, size: 18),
      ),
      title: Text("ORD-${o.id.split('-').last.substring(0, 5)}",
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
      subtitle: Text(
          "CLIENTE: ${o.userId}\nDATA: ${o.createdAt.day}/${o.createdAt.month}",
          style: const TextStyle(color: Colors.grey, fontSize: 10)),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text("R\$ ${o.totalAmount.toStringAsFixed(2)}",
              style: TextStyle(
                  color: primaryGold,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(o.status.name.toUpperCase(),
              style: TextStyle(
                  color: _getStatusColor(o.status),
                  fontSize: 8,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.delivered:
        return Colors.green;
      case OrderStatus.rejected:
        return Colors.red;
      case OrderStatus.inTransit:
        return Colors.blueAccent;
      default:
        return Colors.grey;
    }
  }
}
