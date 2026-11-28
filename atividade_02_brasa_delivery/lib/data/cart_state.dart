import 'package:flutter/foundation.dart';

import 'mock_data.dart';

/// Carrinho local compartilhado entre Home e Busca.
/// Não persiste dados e não acessa rede nem serviços externos.
class CarrinhoDemo extends ChangeNotifier {
  CarrinhoDemo._();

  static final CarrinhoDemo instancia = CarrinhoDemo._();

  final _itens = <String, ({Produto produto, int quantidade})>{};

  Iterable<Produto> get produtos => _itens.values.map((item) => item.produto);

  int quantidadeDo(String produtoId) => _itens[produtoId]?.quantidade ?? 0;

  int get quantidade =>
      _itens.values.fold<int>(0, (total, item) => total + item.quantidade);

  double get subtotal => _itens.values.fold<double>(
    0,
    (total, item) => total + item.produto.preco * item.quantidade,
  );

  void adicionar(Produto produto) {
    _itens[produto.id] = (
      produto: produto,
      quantidade: quantidadeDo(produto.id) + 1,
    );
    notifyListeners();
  }

  void remover(Produto produto) {
    final item = _itens[produto.id];
    if (item == null) return;
    if (item.quantidade == 1) {
      _itens.remove(produto.id);
    } else {
      _itens[produto.id] = (
        produto: item.produto,
        quantidade: item.quantidade - 1,
      );
    }
    notifyListeners();
  }
}
