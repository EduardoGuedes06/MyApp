import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../services/mock_service.dart';

class AdvancedAccessConsultationPage extends StatefulWidget {
  const AdvancedAccessConsultationPage({super.key});

  @override
  State<AdvancedAccessConsultationPage> createState() =>
      _AdvancedAccessConsultationPageState();
}

class _AdvancedAccessConsultationPageState
    extends State<AdvancedAccessConsultationPage> {
  final MockService _service = MockService();
  final TextEditingController _searchController = TextEditingController();
  String _filter = "";

  final Color primaryGold = const Color(0xFFD4AF37);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: surfaceDark,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "AUDITORIA DE ACESSOS",
          style: TextStyle(
            color: primaryGold,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 2,
          ),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          _buildStatsOverview(),
          Expanded(child: _buildAuditList()),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: surfaceDark,
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _filter = val.toLowerCase()),
        style: const TextStyle(color: Colors.white, fontSize: 13),
        decoration: InputDecoration(
          hintText: "BUSCAR POR NOME, CPF OU CÓDIGO...",
          hintStyle: const TextStyle(color: Colors.white24, fontSize: 11),
          prefixIcon: Icon(Icons.search, color: primaryGold, size: 18),
          filled: true,
          fillColor: Colors.black,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 0),
        ),
      ),
    );
  }

  Widget _buildStatsOverview() {
    final all = _service
        .obterRelatorioMisto()
        .where((e) => e['tipo'] == 'ACESSO')
        .toList();

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        children: [
          _statItem("TOTAL", "${all.length}"),
          const SizedBox(width: 10),
          _statItem("HOJE",
              "${all.where((e) => (e['data'] as DateTime).day == DateTime.now().day).length}"),
          const SizedBox(width: 10),
          _statItem("VIP",
              "${all.where((e) => e['original']['perfil'] == 'ADMIN').length}"),
        ],
      ),
    );
  }

  Widget _statItem(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: surfaceDark,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white10),
        ),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 8,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(value,
                style: TextStyle(
                    color: primaryGold,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildAuditList() {
    final rawData = _service
        .obterRelatorioMisto()
        .where((e) => e['tipo'] == 'ACESSO')
        .toList();

    final filtered = rawData.where((e) {
      final item = e['original'];
      final searchString =
          "${item['nome']} ${item['cpf']} ${item['codigoGerado']}"
              .toLowerCase();
      return searchString.contains(_filter);
    }).toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final data = filtered[index]['original'];
        final DateTime date = DateTime.parse(data['dataHistorico']);
        final bool isVendedor = data['perfil'] == "VENDEDOR";

        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: surfaceDark,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withOpacity(0.05)),
          ),
          child: ListTile(
            onTap: () => _showAccessDetails(context, data),
            leading: Icon(
              isVendedor ? Icons.storefront : Icons.person_outline,
              color: isVendedor ? Colors.blueAccent : primaryGold,
            ),
            title: Text(
              data['nome'].toUpperCase(),
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              "CÓDIGO: ${data['codigoGerado']}\n${date.day}/${date.month} às ${date.hour}:${date.minute.toString().padLeft(2, '0')}",
              style: const TextStyle(color: Colors.grey, fontSize: 10),
            ),
            trailing: IconButton(
              icon: const Icon(Icons.share, color: Colors.green, size: 18),
              onPressed: () {
                Share.share(
                    "Olá ${data['nome']}! Use o código ${data['codigoGerado']} para ativar seu perfil no BIOHEARTH.");
              },
            ),
          ),
        );
      },
    );
  }

  void _showAccessDetails(BuildContext context, Map<String, dynamic> data) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: surfaceDark,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("DETALHES DA AUDITORIA",
                style: TextStyle(
                    color: Colors.grey,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            _detailRow("NOME", data['nome']),
            _detailRow("E-MAIL", data['email']),
            _detailRow("CPF/ID", data['cpf']),
            _detailRow("PERFIL", data['perfil']),
            _detailRow("STATUS", "APROVADO", color: Colors.green),
            _detailRow("CÓDIGO", data['codigoGerado'], color: primaryGold),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryGold),
                onPressed: () => Navigator.pop(context),
                child: const Text("FECHAR",
                    style: TextStyle(
                        color: Colors.black, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: const TextStyle(color: Colors.white38, fontSize: 10)),
          Text(value,
              style: TextStyle(
                  color: color ?? Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
