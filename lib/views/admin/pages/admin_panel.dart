import 'package:flutter/material.dart';
import '../../../services/mock_service.dart';
import '../tabs/operation_tab.dart';
import '../tabs/dashboard_tab.dart';
import '../tabs/reports_tab.dart';
import '../components/database_inspector.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  final MockService _service = MockService();
  int _selectedTabIndex = 0;

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _service.atualizarStreamAdmin();
    });
  }

  void _confirmarResetGeral(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: surfaceDark,
        title: const Text(
          "RESET TOTAL",
          style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
        ),
        content: const Text(
          "Isso apagará todos os pedidos, endereços e históricos do sistema. Esta ação não pode ser desfeita.",
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("CANCELAR"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              await _service.resetarBancoCompleto();
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text("Banco de dados limpo com sucesso!"),
                ),
              );
            },
            child: const Text(
              "LIMPAR TUDO",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: darkBg,
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: true,
        leadingWidth: 100,
        leading: StreamBuilder<void>(
          stream: _service.userDataStream,
          builder: (context, _) {
            final contadores = _service.obterContadoresAdmin();
            final int total =
                (contadores['acessos'] ?? 0) + (contadores['pedidos'] ?? 0);

            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.storage, size: 18),
                  color: primaryGold,
                  onPressed: () => DatabaseInspector.show(context, _service),
                ),
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_none, size: 20),
                      color: primaryGold,
                      onPressed: () {},
                    ),
                    if (total > 0)
                      Positioned(
                        right: 8,
                        top: 10,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            "$total",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 7,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
        title: Text(
          "CONTROL CENTER",
          style: TextStyle(
            color: primaryGold,
            letterSpacing: 2,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: primaryGold),
            onPressed: () => Navigator.pushReplacementNamed(context, '/'),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selectedTabIndex,
        children: const [OperationTab(), DashboardTab(), ReportsTab()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedTabIndex,
        onTap: (index) => setState(() => _selectedTabIndex = index),
        backgroundColor: surfaceDark,
        selectedItemColor: primaryGold,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: "Operação",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics_outlined),
            label: "Dashboard",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_edu),
            label: "Relatórios",
          ),
        ],
      ),
    );
  }
}
