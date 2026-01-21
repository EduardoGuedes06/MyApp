import 'package:flutter/material.dart';
import '../../services/mock_service.dart';
import '../login_view.dart';
import 'tabs/available_orders_tab.dart';
import 'tabs/my_active_orders_tab.dart';

class SellerDashboard extends StatelessWidget {
  final MockService _service = MockService();
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  SellerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    final String entregadorId = _service.usuarioLogadoId ?? "anonimo";

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: darkBg,
        appBar: AppBar(
          backgroundColor: surfaceDark,
          elevation: 0,
          title: Text(
            "PAINEL LOGÍSTICO",
            style: TextStyle(
              color: primaryGold,
              letterSpacing: 2,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.logout, color: Colors.redAccent.withOpacity(0.8)),
            onPressed: () {
              _service.setSessao("");
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginView()),
                (route) => false,
              );
            },
          ),
          bottom: TabBar(
            indicatorColor: primaryGold,
            labelColor: primaryGold,
            unselectedLabelColor: Colors.grey,
            tabs: const [
              Tab(text: "DISPONÍVEIS", icon: Icon(Icons.radar)),
              Tab(text: "MINHAS ATIVAS", icon: Icon(Icons.local_shipping)),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            AvailableOrdersTab(entregadorId: entregadorId),
            MyActiveOrdersTab(entregadorId: entregadorId),
          ],
        ),
      ),
    );
  }
}
