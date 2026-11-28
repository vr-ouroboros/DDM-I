# Atividade 2 — Brasa Delivery

Protótipo Flutter com catálogo de produtos armazenado em um banco SQLite local. No Android, o aplicativo acessa o banco pelo plugin `sqflite_android`. O login é demonstrativo.

## Organização
- `lib/main.dart` — inicialização e rotas (`/login`, `/home`, `/search` e `/orders`)
- `lib/screens/login_screen.dart` — login demonstrativo
- `lib/screens/home_screen.dart` — Home e catálogo
- `lib/screens/search_screen.dart` — Busca, filtros, carrossel e resultados
- `lib/data/catalogo_local.dart` — criação do banco e consulta à tabela `produtos`
- `lib/data/mock_data.dart` — oito produtos para a carga inicial e seis categorias fictícias
- `lib/data/cart_state.dart` — carrinho compartilhado em memória
- `lib/theme/brasa_theme.dart` — tema Material 3
- `assets/images/` — sete ilustrações PNG locais

## Executar
Use uma versão do Flutter com Dart 3.13 ou superior e execute os comandos dentro de `atividade_02_brasa_delivery`.

Para executar no Android, conecte um dispositivo ou inicie um emulador. Gere a pasta da plataforma com `flutter create --platforms=android .` se ela estiver ausente. Em seguida, use `flutter run -d <id-do-dispositivo>`. O comando `flutter devices` lista os dispositivos disponíveis.

Para executar no Windows ou no Edge, use `flutter pub get` e escolha o comando da plataforma:

```bash
flutter run -d windows
flutter run -d edge --web-port=8080
```

Para compilar no Windows, o Flutter precisa de permissão para criar links simbólicos.

O catálogo é preenchido com oito produtos na criação do banco. No Android e no Windows, o arquivo `brasa_catalogo.sqlite` fica na pasta de suporte do aplicativo. Na Web, o SQLite usa WebAssembly e persiste o banco no IndexedDB do navegador. Use o mesmo endereço e porta para acessar o mesmo banco.

Ao atualizar as dependências do SQLite para Web, regenere os arquivos em `web/` com `dart run sqflite_common_ffi_web:setup --force`.

## Telas

**Login:** validação visual/local de e-mail e senha; ações de login, Google, recuperação e cadastro apenas demonstrativas. O link **Explorar como visitante** leva à Home sem autenticação.

Na **Home**, os produtos do SQLite aparecem no catálogo com filtros por texto e categoria. A aba **Buscar** abre a tela de busca.

**Busca:** pesquisa instantânea por nome, categoria, descrição ou restaurante; chips **Todos**, **Próximos**, **Entrega rápida** e **Melhor avaliação**; contagem de resultados; imagens locais dos produtos; cards com preço, avaliação e tempo fictícios; botão **Adicionar** e **carrossel horizontal** (PageView) com três produtos em destaque.

Os filtros são **simulados**: "Próximos" usa uma lista de restaurantes fictícios pré-selecionados, sem GPS; "Entrega rápida" usa o limite fictício de 20 minutos; "Melhor avaliação" seleciona notas a partir de 4,8. O carrinho é compartilhado entre Home e Busca na memória do processo, mas não é persistido.

Nenhuma ação aciona serviços externos. Dados, preços, avaliações e entregas são inteiramente fictícios.
