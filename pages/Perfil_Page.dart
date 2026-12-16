import 'package:flutter/material.dart';

import '../models/pedido.dart';
import '../models/usuario.dart';

const _azul = Color(0xFF003D7A);

class PerfilPage extends StatelessWidget {
  final Usuario usuario;
  final List<Pedido> pedidos;
  final String Function(double) formatarMoeda;

  const PerfilPage({
    super.key,
    required this.usuario,
    required this.pedidos,
    required this.formatarMoeda,
  });

  String _data(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _mostrarPedidos(BuildContext context) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (_) {
        if (pedidos.isEmpty) {
          return const SizedBox(
            height: 160,
            child: Center(child: Text('Você ainda não fez pedidos.')),
          );
        }
        return ListView(
          children: [
            for (final pedido in pedidos)
              ListTile(
                title: Text(
                  '${_data(pedido.criadoEm)} · ${formatarMoeda(pedido.total)}',
                ),
                subtitle: Text(
                  pedido.itens
                      .map((i) => '${i.quantidade}x ${i.produto.nome}')
                      .join(', '),
                ),
              ),
          ],
        );
      },
    );
  }

  void _emBreve(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Disponível em breve.')));
  }

  Widget _opcao(IconData icone, String titulo, VoidCallback onTap) {
    return Card(
      color: Colors.white,
      child: ListTile(
        leading: Icon(icone, color: _azul),
        title: Text(titulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Meu perfil',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: _azul,
          ),
        ),
        const SizedBox(height: 30),
        const Center(
          child: CircleAvatar(
            radius: 50,
            backgroundColor: _azul,
            child: Icon(Icons.person, size: 55, color: Colors.white),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          usuario.nome,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        Text(usuario.email, textAlign: TextAlign.center),
        const SizedBox(height: 30),
        _opcao(
          Icons.shopping_bag_outlined,
          'Meus pedidos',
          () => _mostrarPedidos(context),
        ),
        _opcao(
          Icons.location_on_outlined,
          'Endereço de entrega',
          () => _emBreve(context),
        ),
        _opcao(
          Icons.payment,
          'Formas de pagamento',
          () => _emBreve(context),
        ),
      ],
    );
  }
}