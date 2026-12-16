import 'package:flutter/material.dart';

import '../models/produto.dart';
import '../services/loja_service.dart';

class ProdutoCard extends StatelessWidget {
  final Produto produto;
  final VoidCallback onAdicionar;

  const ProdutoCard({
    super.key,
    required this.produto,
    required this.onAdicionar,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // A imagem ocupa o espaço que sobra, evitando "overflow".
          Expanded(
            child: Image.network(
              produto.imagemUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0xFFEAF2F8),
                child: Icon(Icons.image_not_supported_outlined),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  produto.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Color(0xFF003D7A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  produto.descricao,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Text(
                  LojaService().formatarMoeda(produto.preco),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 6),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: onAdicionar,
                    child: const Text('ADICIONAR'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}