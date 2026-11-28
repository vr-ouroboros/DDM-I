import 'dart:io';

import 'package:brasa_delivery/data/catalogo_local.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_android/sqflite_android.dart';
import 'package:sqflite_common/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('abre o catálogo com o plugin sqflite no Android', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    SqfliteAndroid.registerWith();
    const canal = MethodChannel('com.tekartik.sqflite');
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(canal, (chamada) async {
      expect(chamada.method, 'openDatabase');
      expect(chamada.arguments['path'], inMemoryDatabasePath);
      throw PlatformException(code: 'abertura_interceptada');
    });
    addTearDown(() {
      mensageiro.setMockMethodCallHandler(canal, null);
      sqflite.databaseFactory = null;
      debugDefaultTargetPlatformOverride = null;
    });

    final catalogo = CatalogoLocal(caminho: inMemoryDatabasePath);
    await expectLater(
      catalogo.listarProdutos(),
      throwsA(
        isA<PlatformException>().having(
          (erro) => erro.code,
          'código',
          'abertura_interceptada',
        ),
      ),
    );
  });

  test(
    'cria o catálogo e lê as alterações persistidas após reabrir o banco',
    () async {
      sqfliteFfiInit();
      final pasta = await Directory.systemTemp.createTemp('brasa_catalogo_');
      final caminho = p.join(pasta.path, 'catalogo.sqlite');
      final fabrica = databaseFactoryFfi;
      addTearDown(() async {
        await fabrica.deleteDatabase(caminho);
        await pasta.delete();
      });
      final catalogo = CatalogoLocal(fabrica: fabrica, caminho: caminho);

      final iniciais = await catalogo.listarProdutos();
      final banco = await fabrica.openDatabase(caminho);
      addTearDown(() async {
        if (banco.isOpen) await banco.close();
      });

      expect(iniciais, hasLength(8));
      expect(iniciais.first.nome, 'Smash da Brasa');
      expect(iniciais.first.preco, closeTo(29.90, 0.001));
      await banco.update(
        'produtos',
        {'nome': 'Smash especial', 'preco': 32.50},
        where: 'id = ?',
        whereArgs: ['burger-brasa'],
      );
      await banco.delete(
        'produtos',
        where: 'id = ?',
        whereArgs: ['pizza-pepperoni'],
      );
      await banco.close();

      final reaberto = CatalogoLocal(fabrica: fabrica, caminho: caminho);
      final produtos = await reaberto.listarProdutos();
      final bancoReaberto = await fabrica.openDatabase(caminho);
      addTearDown(bancoReaberto.close);

      expect(produtos, hasLength(7));
      expect(produtos.first.nome, 'Smash especial');
      expect(produtos.first.preco, 32.50);
      expect(
        produtos.map((produto) => produto.id),
        isNot(contains('pizza-pepperoni')),
      );
    },
  );
}
