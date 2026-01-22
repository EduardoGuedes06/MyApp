import 'package:app/models/models.dart';
import 'package:app/services/mock_service.dart';
import 'package:flutter/material.dart';

class AdvancedLogConsultationPage extends StatefulWidget {
  const AdvancedLogConsultationPage({super.key});

  @override
  State<AdvancedLogConsultationPage> createState() =>
      _AdvancedLogConsultationPageState();
}

class _AdvancedLogConsultationPageState
    extends State<AdvancedLogConsultationPage> {
  final MockService _service = MockService();
  String _filtroStatus = 'TODOS'; // TODOS, SUCESSO, FALHA
  int _paginaAtual = 1;
  final int _itensPorPagina = 8;

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "AUDITORIA DO SISTEMA",
          style: TextStyle(
            color: primaryGold,
            fontSize: 13,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildLogTable()),
          _buildPaginationControl(),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      color: surfaceDark.withOpacity(0.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _filterChip("TODOS"),
          _filterChip("SUCESSO", color: Colors.green),
          _filterChip("FALHA", color: Colors.red),
        ],
      ),
    );
  }

  Widget _filterChip(String label, {Color? color}) {
    bool isSelected = _filtroStatus == label;
    return GestureDetector(
      onTap: () => setState(() => _filtroStatus = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (color ?? primaryGold).withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? (color ?? primaryGold) : Colors.white10,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildLogTable() {
    return StreamBuilder<List<Order>>(
      stream: _service.ordersStream,
      initialData: _service.obterTodosPedidosParaAdmin(),
      builder: (context, snapshot) {
        final allOrders = snapshot.data ?? [];

        // Lógica de Filtragem
        List<Order> filtered = allOrders.where((o) {
          if (_filtroStatus == 'SUCESSO')
            return o.status == OrderStatus.delivered;
          if (_filtroStatus == 'FALHA') return o.status == OrderStatus.rejected;
          return true;
        }).toList();

        // Lógica de Paginação
        int total = filtered.length;
        int inicio = (_paginaAtual - 1) * _itensPorPagina;
        int fim = inicio + _itensPorPagina;
        if (fim > total) fim = total;

        List<Order> paginated = (inicio < total)
            ? filtered.sublist(inicio, fim)
            : [];

        if (paginated.isEmpty) {
          return const Center(
            child: Text(
              "NENHUM REGISTRO NESTE FILTRO",
              style: TextStyle(color: Colors.grey, fontSize: 11),
            ),
          );
        }

        return ListView.builder(
          itemCount: paginated.length,
          itemBuilder: (context, index) {
            final order = paginated[index];
            return _buildLogEntry(order);
          },
        );
      },
    );
  }

  Widget _buildLogEntry(Order order) {
    bool isError = order.status == OrderStatus.rejected;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10, width: 0.5)),
      ),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            color: isError
                ? Colors.red
                : (order.status == OrderStatus.delivered
                      ? Colors.green
                      : primaryGold),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "EVENTO: ${order.id}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "ORIGEM: ${order.userId} | STATUS: ${order.status.name.toUpperCase()}",
                  style: const TextStyle(color: Colors.grey, fontSize: 9),
                ),
              ],
            ),
          ),
          Text(
            "${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}",
            style: const TextStyle(
              color: Colors.white24,
              fontSize: 10,
              fontFamily: 'monospace',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControl() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: surfaceDark,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: _paginaAtual > 1
                ? () => setState(() => _paginaAtual--)
                : null,
            child: const Text("ANTERIOR", style: TextStyle(fontSize: 10)),
          ),
          Text(
            "PÁGINA $_paginaAtual",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          TextButton(
            onPressed: () => setState(() => _paginaAtual++),
            child: const Text("PRÓXIMA", style: TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }
}
