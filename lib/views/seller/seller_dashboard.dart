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
          builder: (context, snapshot) {
            final allOrders = snapshot.data ?? [];
            final history = allOrders.where((o) => o.sellerId == id).toList();
            history.sort((a, b) => b.createdAt.compareTo(a.createdAt));

            if (history.isEmpty) {
              return const Center(
                child: Text(
                  "NENHUM PEDIDO NO HISTÓRICO",
                  style: TextStyle(color: Colors.grey),
                ),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: history.length,
              itemBuilder: (context, index) {
                final order = history[index];
                Color statusColor = Colors.cyan;
                String statusText = "EM ROTA";

                if (order.status == OrderStatus.rejected) {
                  statusColor = Colors.red;
                  statusText = "REJEITADO";
                } else if (order.userConfirmed) {
                  statusColor = Colors.green;
                  statusText = "CONCLUÍDO";
                } else if (order.sellerConfirmed) {
                  statusColor = Colors.purpleAccent;
                  statusText = "AGUARDANDO CLIENTE";
                }

                return Card(
                  color: surfaceDark,
                  margin: const EdgeInsets.only(bottom: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: statusColor.withOpacity(0.2)),
                  ),
                  child: ListTile(
                    onTap: () => _abrirDetalhes(order),
                    title: Text(
                      "PEDIDO #${order.id.split('-').last.substring(0, 5).toUpperCase()}",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      "Total: R\$ ${order.totalAmount.toStringAsFixed(2)}\n${order.createdAt.day}/${order.createdAt.month} às ${order.createdAt.hour}:${order.createdAt.minute.toString().padLeft(2, '0')}",
                      style: const TextStyle(color: Colors.grey, fontSize: 11),
                    ),
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: statusColor.withOpacity(0.5)),
                      ),
                      child: Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 9,
                          color: statusColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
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
                    final count = (snapshot.data ?? [])
                        .where(
                          (o) =>
                              o.sellerId == id &&
                              o.userConfirmed == false &&
                              (o.status == OrderStatus.waitingAdminDoc ||
                                  o.status == OrderStatus.inTransit ||
                                  o.status == OrderStatus.delivered),
                        )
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
                    // Conta pedidos em rota OU entregues aguardando cliente
                    final count = (snapshot.data ?? [])
                        .where(
                          (o) =>
                              (o.status == OrderStatus.waitingAdminDoc ||
                                  o.status == OrderStatus.inTransit ||
                                  o.status == OrderStatus.delivered) &&
                              o.sellerId == id,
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

  void _showNotifications(BuildContext context) {}
}
