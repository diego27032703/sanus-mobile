import 'package:flutter/material.dart';
import '../models/produto.dart';
import '../services/loja_service.dart';

class CarrinhoPage extends StatelessWidget {
  final List<Produto> produtos;
  final Map<Produto, int> carrinho;
  final void Function(Produto) adicionar;
  final void Function(Produto) remover;
  final VoidCallback finalizar;

  const CarrinhoPage({
    super.key,
    required this.produtos,
    required this.carrinho,
    required this.adicionar,
    required this.remover,
    required this.finalizar,
  });

  @override
  Widget build(BuildContext context) {
    if (carrinho.isEmpty) {
      return const Center(child: Text('Seu carrinho está vazio.'));
    }
    final service = LojaService();
    return Column(
      children: [
        Expanded(
          child: ListView(
            children: [
              for (final item in service.montarItensCarrinho(carrinho))
                ListTile(
                  title: Text(item.produto.nome),
                  subtitle: Text(service.formatarMoeda(item.subtotal)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Remover um',
                        onPressed: () => remover(item.produto),
                        icon: const Icon(Icons.remove),
                      ),
                      Text('${item.quantidade}'),
                      IconButton(
                        tooltip: 'Adicionar um',
                        onPressed: () => adicionar(item.produto),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            onPressed: finalizar,
            child: Text(
              'FINALIZAR · '
              '${service.formatarMoeda(service.calcularValorTotal(carrinho))}',
            ),
          ),
        ),
      ],
    );
  }
}