import 'package:flutter/material.dart';

import 'data/catalogo_local.dart';
import 'data/mock_data.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/search_screen.dart';
import 'theme/brasa_theme.dart';

void main() => runApp(const BrasaApp());

class BrasaApp extends StatelessWidget {
  const BrasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brasa | Delivery',
      theme: BrasaTheme.claro,
      initialRoute: '/login',
      routes: {
        '/login': (_) => const LoginScreen(),
        '/home': (_) =>
            _ComCatalogo(builder: (produtos) => HomeScreen(produtos: produtos)),
        '/search': (_) => _ComCatalogo(
          builder: (produtos) => SearchScreen(produtos: produtos),
        ),
        '/orders': (_) => const OrdersScreen(),
      },
    );
  }
}

class _ComCatalogo extends StatefulWidget {
  const _ComCatalogo({required this.builder});

  final Widget Function(List<Produto>) builder;

  @override
  State<_ComCatalogo> createState() => _ComCatalogoState();
}

class _ComCatalogoState extends State<_ComCatalogo> {
  late Future<List<Produto>> _produtos = CatalogoLocal.instancia
      .listarProdutos();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Produto>>(
      future: _produtos,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                semanticsLabel: 'Carregando produtos',
              ),
            ),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Não foi possível carregar os produtos.'),
                  TextButton(
                    onPressed: () => setState(() {
                      _produtos = CatalogoLocal.instancia.listarProdutos();
                    }),
                    child: const Text('Tentar novamente'),
                  ),
                ],
              ),
            ),
          );
        }
        return widget.builder(snapshot.requireData);
      },
    );
  }
}
