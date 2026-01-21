import 'package:flutter/material.dart';

class AddressesView extends StatefulWidget {
  const AddressesView({super.key});

  @override
  State<AddressesView> createState() => _AddressesViewState();
}

class _AddressesViewState extends State<AddressesView> {
  // Identidade Visual
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  // Lista Mockada de Endereços
  final List<Map<String, dynamic>> _enderecos = [
    {
      "titulo": "Casa",
      "rua": "Sudoeste, Quadra 102, Bloco A",
      "comp": "Apt 204",
      "selecionado": true,
    },
    {
      "titulo": "Trabalho",
      "rua": "SIG, Quadra 4, Lote 200",
      "comp": "Sala 101",
      "selecionado": false,
    },
  ];

  void _selecionarEndereco(int index) {
    setState(() {
      for (var e in _enderecos) {
        e['selecionado'] = false;
      }
      _enderecos[index]['selecionado'] = true;
    });

    final nomeEndereco = _enderecos[index]['titulo'];

    // Captura o messenger antes de fechar a tela para evitar erro de contexto
    final messenger = ScaffoldMessenger.of(context);

    Navigator.pop(context); // Volta para a tela anterior

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          "Endereço alterado para: $nomeEndereco",
          style: const TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryGold,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _adicionarNovoEndereco() {
    showModalBottomSheet(
      context: context,
      backgroundColor: surfaceDark,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        // Ajuste para o teclado não cobrir o conteúdo
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 20,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "NOVO ENDEREÇO",
              style: TextStyle(
                color: primaryGold,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 20),
            _buildInput("Nome (ex: Casa da Namorada)"),
            const SizedBox(height: 10),
            _buildInput("Endereço Completo"),
            const SizedBox(height: 10),
            _buildInput("Complemento"),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() {
                    _enderecos.add({
                      "titulo": "Novo Local",
                      "rua": "Endereço recém adicionado...",
                      "comp": "",
                      "selecionado": false,
                    });
                  });

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        "Novo endereço adicionado!",
                        style: TextStyle(color: Colors.black),
                      ),
                      backgroundColor: primaryGold,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryGold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: const Text(
                  "SALVAR ENDEREÇO",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInput(String hint) {
    return TextField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade600),
        filled: true,
        // Cor ajustada para melhor contraste no tema escuro
        fillColor: Colors.white.withOpacity(0.05),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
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
        title: Text(
          "MEUS ENDEREÇOS",
          style: TextStyle(color: primaryGold, letterSpacing: 2, fontSize: 16),
        ),
        iconTheme: IconThemeData(color: primaryGold),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(20),
        itemCount: _enderecos.length,
        separatorBuilder: (_, __) => const SizedBox(height: 16),
        itemBuilder: (context, index) {
          final end = _enderecos[index];
          final bool isSelected = end['selecionado'];

          return GestureDetector(
            onTap: () => _selecionarEndereco(index),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: surfaceDark,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: isSelected ? primaryGold : Colors.transparent,
                  width: 1.5,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: primaryGold.withOpacity(0.1),
                          blurRadius: 10,
                        ),
                      ]
                    : [],
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                    color: isSelected ? primaryGold : Colors.grey,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          end['titulo'],
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          end['rua'],
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 13,
                          ),
                        ),
                        if (end['comp'].isNotEmpty)
                          Text(
                            end['comp'],
                            style: TextStyle(
                              color: Colors.grey.shade600,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.edit,
                      color: Colors.grey.shade700,
                      size: 20,
                    ),
                    onPressed: () {}, // Editar futuro
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryGold,
        onPressed: _adicionarNovoEndereco,
        icon: const Icon(Icons.add_location_alt, color: Colors.black),
        label: const Text(
          "ADICIONAR",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
