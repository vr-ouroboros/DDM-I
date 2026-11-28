import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite_common/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWeb;

import 'mock_data.dart';

class CatalogoLocal {
  CatalogoLocal({DatabaseFactory? fabrica, String? caminho})
    : _fabrica = fabrica ?? _fabricaPadrao(),
      _caminho = caminho;

  static final instancia = CatalogoLocal();

  final DatabaseFactory _fabrica;
  final String? _caminho;
  Future<Database>? _abertura;

  static DatabaseFactory _fabricaPadrao() {
    if (kIsWeb) return databaseFactoryFfiWeb;
    if (defaultTargetPlatform == TargetPlatform.android) {
      return databaseFactory;
    }
    sqfliteFfiInit();
    return databaseFactoryFfi;
  }

  Future<Database> _abrir() async {
    try {
      const nome = 'brasa_catalogo.sqlite';
      final caminho =
          _caminho ??
          (kIsWeb
              ? nome
              : p.join((await getApplicationSupportDirectory()).path, nome));
      return await _fabrica.openDatabase(
        caminho,
        options: OpenDatabaseOptions(version: 1, onCreate: _criarCatalogo),
      );
    } catch (_) {
      _abertura = null;
      rethrow;
    }
  }

  Future<void> _criarCatalogo(Database banco, int versao) async {
    await banco.execute('''
      CREATE TABLE produtos (
        ordem INTEGER PRIMARY KEY,
        id TEXT NOT NULL UNIQUE,
        nome TEXT NOT NULL,
        restaurante TEXT NOT NULL,
        categoria_id TEXT NOT NULL,
        imagem TEXT NOT NULL,
        descricao TEXT NOT NULL,
        preco REAL NOT NULL,
        avaliacao REAL NOT NULL,
        tempo_entrega TEXT NOT NULL
      )
    ''');

    final lote = banco.batch();
    for (final produto in CatalogoFicticio.produtosIniciais) {
      lote.insert('produtos', {
        'id': produto.id,
        'nome': produto.nome,
        'restaurante': produto.restaurante,
        'categoria_id': produto.categoriaId,
        'imagem': produto.imagem,
        'descricao': produto.descricao,
        'preco': produto.preco,
        'avaliacao': produto.avaliacao,
        'tempo_entrega': produto.tempoEntrega,
      });
    }
    await lote.commit(noResult: true);
  }

  Future<List<Produto>> listarProdutos() async {
    final banco = await (_abertura ??= _abrir());
    final registros = await banco.query('produtos', orderBy: 'ordem');
    return [
      for (final registro in registros)
        Produto(
          id: registro['id'] as String,
          nome: registro['nome'] as String,
          restaurante: registro['restaurante'] as String,
          categoriaId: registro['categoria_id'] as String,
          imagem: registro['imagem'] as String,
          descricao: registro['descricao'] as String,
          preco: (registro['preco'] as num).toDouble(),
          avaliacao: (registro['avaliacao'] as num).toDouble(),
          tempoEntrega: registro['tempo_entrega'] as String,
        ),
    ];
  }
}
