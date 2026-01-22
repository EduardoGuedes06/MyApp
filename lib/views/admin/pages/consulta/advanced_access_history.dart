import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../services/mock_service.dart';

class AdvancedAccessHistoryPage extends StatefulWidget {
  const AdvancedAccessHistoryPage({super.key});

  @override
  State<AdvancedAccessHistoryPage> createState() =>
      _AdvancedAccessHistoryPageState();
}

class _AdvancedAccessHistoryPageState extends State<AdvancedAccessHistoryPage> {
  final MockService _service = MockService();
  String _filtroPerfil = 'TODOS';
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
          "AUDITORIA DE ACESSOS",
          style: TextStyle(
              color: primaryGold,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2),
        ),
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildAccessList()),
          _buildPaginationControl(),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      color: surfaceDark.withOpacity(0.5),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _filterChip("TODOS"),
            const SizedBox(width: 8),
            _filterChip("CLIENTE"),
            const SizedBox(width: 8),
            _filterChip("VENDEDOR"),
            const SizedBox(width: 8),
            _filterChip("ADMIN"),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String label) {
    bool isSelected = _filtroPerfil == label;
    return GestureDetector(
      onTap: () => setState(() {
        _filtroPerfil = label;
        _paginaAtual = 1;
      }),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryGold.withOpacity(0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isSelected ? primaryGold : Colors.white10),
        ),
        child: Text(
          label,
          style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildAccessList() {
    final allData = _service.obterRelatorioMisto();
    // Filtra apenas tipos ACESSO e garante que 'original' não seja nulo
    final accessOnly = allData
        .where((e) => e['tipo'] == 'ACESSO' && e['original'] != null)
        .toList();

    List<Map<String, dynamic>> filtered = accessOnly.where((a) {
      if (_filtroPerfil == 'TODOS') return true;
      final original = a['original'] as Map<String, dynamic>?;
      return original?['perfil'] == _filtroPerfil;
    }).toList();

    int total = filtered.length;
    int inicio = (_paginaAtual - 1) * _itensPorPagina;
    int fim =
        (inicio + _itensPorPagina > total) ? total : inicio + _itensPorPagina;

    List<Map<String, dynamic>> paginated =
        (inicio < total) ? filtered.sublist(inicio, fim) : [];

    if (paginated.isEmpty) {
      return const Center(
          child: Text("NENHUM ACESSO REGISTRADO",
              style: TextStyle(color: Colors.grey, fontSize: 11)));
    }

    return ListView.builder(
      itemCount: paginated.length,
      itemBuilder: (context, index) {
        // Pega o mapa com segurança
        final access =
            paginated[index]['original'] as Map<String, dynamic>? ?? {};
        return _buildAccessEntry(access);
      },
    );
  }

  Widget _buildAccessEntry(Map<String, dynamic> access) {
    final String perfil = access['perfil']?.toString() ?? "CLIENTE";
    final bool isVendedor = perfil == 'VENDEDOR';

    // Tratamento seguro da data para evitar erro de String
    DateTime data;
    try {
      data = DateTime.parse(access['dataHistorico']?.toString() ??
          DateTime.now().toIso8601String());
    } catch (_) {
      data = DateTime.now();
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white10, width: 0.5)),
      ),
      child: Row(
        children: [
          Icon(
            isVendedor ? Icons.storefront : Icons.person_outline,
            color: isVendedor ? Colors.blueAccent : primaryGold,
            size: 20,
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Uso do operador ?. e ?? para evitar erro de String nula
                Text(
                    (access['nome']?.toString() ?? "NOME NÃO INFORMADO")
                        .toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                    "CÓDIGO: ${access['codigoGerado'] ?? '---'} | CPF: ${access['cpf'] ?? '---'}",
                    style: const TextStyle(color: Colors.grey, fontSize: 9)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("${data.hour}:${data.minute.toString().padLeft(2, '0')}",
                  style: const TextStyle(color: Colors.white24, fontSize: 10)),
              const SizedBox(height: 5),
              GestureDetector(
                onTap: () {
                  final nome = access['nome'] ?? "Usuário";
                  final codigo = access['codigoGerado'] ?? "";
                  if (codigo.isNotEmpty) {
                    Share.share("Convite BIOHEARTH para $nome: $codigo");
                  }
                },
                child: const Icon(Icons.share, color: Colors.green, size: 14),
              )
            ],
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
            onPressed:
                _paginaAtual > 1 ? () => setState(() => _paginaAtual--) : null,
            child: const Text("ANTERIOR", style: TextStyle(fontSize: 10)),
          ),
          Text("PÁGINA $_paginaAtual",
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold)),
          TextButton(
            onPressed: () =>
                setState(() => _paginaAtual++), // Em protótipo, deixamos livre
            child: const Text("PRÓXIMA", style: TextStyle(fontSize: 10)),
          ),
        ],
      ),
    );
  }
}
