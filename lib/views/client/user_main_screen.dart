import 'package:flutter/material.dart';
import '../../services/mock_service.dart';
import '../../models/models.dart';
import 'client_home.dart';
import 'cart_view.dart';
import 'order_history_view.dart';
import 'user_profile_page.dart';
import 'addresses_view.dart';

class UserMainScreen extends StatefulWidget {
  final int initialIndex;

  const UserMainScreen({super.key, this.initialIndex = 0});

  @override
  State<UserMainScreen> createState() => _UserMainScreenState();
}

class _UserMainScreenState extends State<UserMainScreen>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  final MockService _service = MockService();

  late AnimationController _animController;
  late Animation<double> _opacityAnim;

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  final List<Widget> _pages = [
    const ClientHome(),
    const CartView(),
    const OrderHistoryView(),
    const UserProfilePage(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,

        // --- ENDEREÇO DINÂMICO (LIGADO AO MOCK) ---
        title: StreamBuilder<void>(
          stream: _service.userDataStream,
          builder: (context, snapshot) {
            final ends = _service.obterMeusEnderecos();
            String displayAddress = "Cadastre endereço";

            if (ends.isNotEmpty) {
              final selected = ends.firstWhere(
                (e) => e['selecionado'] == true,
                orElse: () => ends.first,
              );
              displayAddress = selected['titulo'];
            }

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AddressesView()),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.location_on, color: primaryGold, size: 14),
                    const SizedBox(width: 6),
                    Text(
                      displayAddress,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: primaryGold,
                      size: 16,
                    ),
                  ],
                ),
              ),
            );
          },
        ),

        actions: [
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_none),
                color: Colors.white,
                onPressed: () => _showNotifications(context),
              ),
              // --- PONTO VERMELHO SÓ APARECE SE HOUVER NOTIFICAÇÕES ---
              StreamBuilder<void>(
                stream: _service.userDataStream,
                builder: (context, snapshot) {
                  if (_service.obterMinhasNotificacoes().isEmpty)
                    return const SizedBox.shrink();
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
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red,
                              blurRadius: 4,
                              spreadRadius: 1,
                            ),
                          ],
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

      body: IndexedStack(index: _currentIndex, children: _pages),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: Colors.white.withOpacity(0.05)),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          backgroundColor: surfaceDark,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: primaryGold,
          unselectedItemColor: Colors.grey,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          showUnselectedLabels: true,
          elevation: 0,
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home_filled),
              label: "Início",
            ),

            BottomNavigationBarItem(
              icon: StreamBuilder<List<Order>>(
                stream: _service.ordersStream,
                builder: (context, snapshot) {
                  final count = _service.carrinhoTemporario.length;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      const Icon(Icons.shopping_bag_outlined),
                      if (count > 0)
                        Positioned(
                          right: -8,
                          top: -5,
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              color: primaryGold,
                              shape: BoxShape.circle,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 16,
                              minHeight: 16,
                            ),
                            child: Text(
                              "+$count",
                              style: const TextStyle(
                                color: Colors.black,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              label: "Carrinho",
            ),

            const BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long),
              label: "Pedidos",
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: "Perfil",
            ),
          ],
        ),
      ),
    );
  }

  void _showNotifications(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (_, controller) => StreamBuilder<void>(
          stream: _service.userDataStream,
          builder: (context, snapshot) {
            final notifs = _service.obterMinhasNotificacoes();

            return Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    "CENTRAL DE NOTIFICAÇÕES",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                const Divider(color: Colors.white10, height: 1),
                Expanded(
                  child: notifs.isEmpty
                      ? const Center(
                          child: Text(
                            "Nenhuma notificação.",
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          controller: controller,
                          padding: const EdgeInsets.all(16),
                          itemCount: notifs.length,
                          itemBuilder: (ctx, i) {
                            final n = notifs[i];
                            IconData iconData = Icons.notifications;
                            if (n['icone'] == 'pix') iconData = Icons.pix;
                            if (n['icone'] == 'timer') iconData = Icons.timer;
                            if (n['icone'] == 'check')
                              iconData = Icons.check_circle;
                            if (n['icone'] == 'promo') iconData = Icons.star;

                            return _buildNotifItem(
                              iconData,
                              n['titulo'],
                              n['corpo'],
                              n['hora'],
                            );
                          },
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildNotifItem(
    IconData icon,
    String title,
    String body,
    String time,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: primaryGold.withOpacity(0.1),
            child: Icon(icon, color: primaryGold, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      time,
                      style: const TextStyle(color: Colors.grey, fontSize: 10),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
