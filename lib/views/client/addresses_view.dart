import 'package:flutter/material.dart';
import '../../services/mock_service.dart';

class AddressesView extends StatefulWidget {
  const AddressesView({super.key});

  @override
  State<AddressesView> createState() => _AddressesViewState();
}

class _AddressesViewState extends State<AddressesView> {
  final MockService _service = MockService();

  // Identidade Visual
  final Color primaryGold = const Color(0xFFD4AF37);
  final Color darkBg = const Color(0xFF121212);
  final Color surfaceDark = const Color(0xFF1E1E1E);

  // Controladores para o formulário de novo endereço
  final TextEditingController _tituloController = TextEditingController();
  final TextEditingController _ruaController = TextEditingController();
  final TextEditingController _compController = TextEditingController();

  @override
  void dispose() {
    _tituloController.dispose();
    _ruaController.dispose();
    _compController.dispose();
    super.dispose();
  }

  void _selecionarEndereco(int index, String nome) {
    _service.selecionarEndereco(index);

    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          "Endereço alterado para: $nome",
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

  void _salvarNovoEndereco() {
    if (_tituloController.text.isEmpty || _ruaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Preencha o título e o endereço!")),
      );
      return;
    }

    _service.adicionarEndereco(
      _tituloController.text,
      _ruaController.text,
      _compController.text,
    );

    // Limpa os campos para o próximo uso
    _tituloController.clear();
    _ruaController.clear();
    _compController.clear();

    Navigator.pop(context); // Fecha o modal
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
            _buildInput(_tituloController, "Nome (ex: Casa da Namorada)"),
            const SizedBox(height: 10),
            _buildInput(_ruaController, "Endereço Completo"),
            const SizedBox(height: 10),
            _buildInput(_compController, "Complemento"),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _salvarNovoEndereco,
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

  Widget _buildInput(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade600),
        filled: true,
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
      body: StreamBuilder<void>(
        stream: _service.userDataStream,
        builder: (context, snapshot) {
          final enderecos = _service.obterMeusEnderecos();

          if (enderecos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.location_off,
                    size: 64,
                    color: Colors.grey.shade800,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    "Nenhum endereço cadastrado.",
                    style: TextStyle(color: Colors.grey, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Adicione um local para entrega.",
                    style: TextStyle(
                      color: primaryGold.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: enderecos.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final end = enderecos[index];
              final bool isSelected = end['selecionado'] ?? false;

              return GestureDetector(
                onTap: () => _selecionarEndereco(index, end['titulo']),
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
                            ? Icons.check_circle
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
                            if (end['comp'].toString().isNotEmpty)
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
                        onPressed: () {}, // Futura edição
                      ),
                    ],
                  ),
                ),
              );
            },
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
