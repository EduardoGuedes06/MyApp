import 'package:app/views/shared/SharedProfilePage.dart';
import 'package:flutter/material.dart';
import '../../services/mock_service.dart';
import '../../models/models.dart';
import 'tabs/available_orders_tab.dart';
import 'tabs/my_active_orders_tab.dart';
import 'pages/active_delivery_detail.dart';

class SellerDashboard extends StatefulWidget {
  const SellerDashboard({super.key});

  @override
  State<SellerDashboard> createState() => _SellerDashboardState();
}

class _SellerDashboardState extends State<SellerDashboard>
    with SingleTickerProviderStateMixin {
  final MockService _service = MockService();
  int _selectedIndex = 0;
  Order? _orderEmDetalhe;

  late AnimationController _animController;
  late Animation<double> _opacityAnim;

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  Widget _buildBadge(int count, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        "+$count",
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
    _opacityAnim = Tween<double>(begin: 0.2, end: 1.0).animate(_animController);
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _abrirDetalhes(Order order) {
    setState(() {
      _orderEmDetalhe = order;
      _selectedIndex = 0;
    });
  }

  Widget _buildBody(String id) {
    if (_selectedIndex == 0 && _orderEmDetalhe != null) {
      return ActiveDeliveryDetail(
        order: _orderEmDetalhe!,
        onVoltar: () => setState(() => _orderEmDetalhe = null),
      );
    }

    switch (_selectedIndex) {
      case 0:
        return _buildLogisticsHub(id);
      case 1:
        return StreamBuilder<List<Order>>(
          stream: _service.ordersStream,
          // ADICIONADO: initialData para carregar o que já existe no JSON
          initialData: _service.obterTodosPedidosParaAdmin(),
          builder: (context, snapshot) {
            final allOrders = snapshot.data ?? [];
            final history = allOrders
                .where((o) => o.sellerId == id && o.status.index >= 7)
                .toList();
            history.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            // CÁLCULO DE RESUMO
            double ganhosTotais = history
                .where((o) => o.status == OrderStatus.delivered)
                .fold(0.0, (prev, element) => prev + element.totalAmount);

            if (history.isEmpty) {
              return const Center(
                child: Text(
                  "NENHUM PEDIDO NO HISTÓRICO",
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            return Column(
              children: [
                // NOVO: CARD DE PERFORMANCE
                _buildPerformanceHeader(history.length, ganhosTotais),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: history.length,
                    itemBuilder: (context, index) {
                      final order = history[index];
                      bool isSuccess = order.status == OrderStatus.delivered;
                      Color statusColor = isSuccess ? Colors.green : Colors.red;

                      return Card(
                        color: surfaceDark,
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(color: statusColor.withOpacity(0.2)),
                        ),
                        child: ListTile(
                          onTap: () =>
                              _abrirDetalhes(order), // Agora abre o recibo
                          title: Text(
                            "PEDIDO #${order.id.split('-').last.substring(0, 5).toUpperCase()}",
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            "R\$ ${order.totalAmount.toStringAsFixed(2)} • ${order.createdAt.day}/${order.createdAt.month}",
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 11,
                            ),
                          ),
                          trailing: Icon(
                            Icons.arrow_forward_ios,
                            color: statusColor,
                            size: 14,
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
      case 2:
        return const UserProfilePage();
      case 3:
        return const Center(
          child: Text("SUPORTE", style: TextStyle(color: Colors.white)),
        );
      default:
        return _buildLogisticsHub(id);
    }
  }

  Widget _buildPerformanceHeader(int total, double ganhos) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryGold.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: primaryGold.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildStatItem("CONCLUÍDOS", total.toString()),
          Container(width: 1, height: 30, color: Colors.white10),
          _buildStatItem("MEUS GANHOS", "R\$ ${ganhos.toStringAsFixed(2)}"),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 9,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: primaryGold,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildLogisticsHub(String id) {
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          TabBar(
            indicatorColor: primaryGold,
            labelColor: primaryGold,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(
                child: StreamBuilder<List<Order>>(
                  stream: _service.ordersStream,
                  builder: (context, snapshot) {
                    // Pedidos Disponíveis na Central (Aguardando Entregador)
                    final count = (snapshot.data ?? [])
                        .where((o) => o.status == OrderStatus.waitingSeller)
                        .length;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("DISPONÍVEIS"),
                        if (count > 0) ...[
                          const SizedBox(width: 8),
                          _buildBadge(count, Colors.red),
                        ],
                      ],
                    );
                  },
                ),
              ),
              Tab(
                child: StreamBuilder<List<Order>>(
                  stream: _service.ordersStream,
                  builder: (context, snapshot) {
                    final count = (snapshot.data ?? [])
                        .where(
                          (o) =>
                              o.sellerId == id &&
                              o.status.index >= 3 &&
                              o.status.index <= 6,
                        )
                        .length;
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("MINHAS ATIVAS"),
                        if (count > 0) ...[
                          const SizedBox(width: 8),
                          _buildBadge(count, primaryGold),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                AvailableOrdersTab(
                  entregadorId: id,
                  onPedidoAceito: (order) => _abrirDetalhes(order),
                ),
                MyActiveOrdersTab(
                  entregadorId: id,
                  onPedidoSelecionado: (order) => _abrirDetalhes(order),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String entregadorId = _service.usuarioLogadoId ?? "anonimo";
    String appBarTitle = "PAINEL LOGÍSTICO";
    if (_orderEmDetalhe != null) {
      appBarTitle = "DETALHES DA ENTREGA";
    } else if (_selectedIndex == 1) {
      appBarTitle = "HISTÓRICO DE PEDIDOS";
    }

    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        leading: _orderEmDetalhe != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => setState(() => _orderEmDetalhe = null),
              )
            : null,
        title: Text(
          appBarTitle,
          style: TextStyle(
            color: primaryGold,
            letterSpacing: 2,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none, color: Colors.white),
                onPressed: () => _showNotifications(context),
              ),
              StreamBuilder<void>(
                stream: _service.userDataStream,
                builder: (context, snapshot) {
                  if (_service.obterMinhasNotificacoes().isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Positioned(
                    right: 12,
                    top: 13,
                    child: FadeTransition(
                      opacity: _opacityAnim,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: Colors.redAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _buildBody(entregadorId),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
            _orderEmDetalhe = null; // Reseta o detalhe ao trocar de aba
          });
        },
        backgroundColor: surfaceDark,
        selectedItemColor: primaryGold,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.local_shipping_outlined),
            label: "Operação",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            label: "Relatórios",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Conta",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.support_agent),
            label: "Suporte",
          ),
        ],
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    final notificacoes = _service.obterMinhasNotificacoes();
    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceDark,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        children: [
          const SizedBox(height: 15),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(20),
            child: Text(
              "NOTIFICAÇÕES",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
          ),
          Expanded(
            child: notificacoes.isEmpty
                ? const Center(
                    child: Text(
                      "Nenhuma notificação",
                      style: TextStyle(color: Colors.grey),
                    ),
                  )
                : ListView.builder(
                    itemCount: notificacoes.length,
                    itemBuilder: (c, i) => ListTile(
                      leading: const Icon(
                        Icons.info_outline,
                        color: Color(0xFFD4AF37),
                      ),
                      title: Text(
                        notificacoes[i]['titulo'],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        notificacoes[i]['corpo'],
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 11,
                        ),
                      ),
                      trailing: Text(
                        notificacoes[i]['hora'],
                        style: const TextStyle(
                          color: Colors.white24,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
