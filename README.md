# DDM-I — Desenvolvimento Mobile

Este repositório reúne **atividades independentes** da disciplina de Desenvolvimento Mobile. Cada atividade tem sua própria pasta, seu próprio `lib/main.dart` e, quando necessário, seu próprio `pubspec.yaml`.

| Atividade | Pasta | Descrição |
| --- | --- | --- |
| 1 | [atividade_01_layouts](atividade_01_layouts/) | Exercício anterior de layouts Flutter (seis telas, navegação por drawer). |
| 2 | [atividade_02_brasa_delivery](atividade_02_brasa_delivery/) | Protótipo Brasa Delivery com imagens locais e catálogo fictício de produtos em SQLite. |

## Como executar

Tenha o [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e execute os comandos **dentro da pasta da atividade desejada**.

### Atividade 1
```bash
cd atividade_01_layouts
flutter create .
flutter pub get
flutter run
```

### Atividade 2 — Brasa Delivery
```bash
cd atividade_02_brasa_delivery
flutter create --platforms=android .
flutter pub get
flutter run
```

O comando `flutter create --platforms=android .` gera a pasta `android/` para executar a demonstração em um dispositivo ou emulador.

> A Home e a Busca consultam o catálogo SQLite local. No Android, o aplicativo usa o plugin `sqflite_android`. Os dados de `lib/data/mock_data.dart` preenchem a tabela de produtos quando o banco é criado. As instruções por plataforma estão no [README do Brasa Delivery](atividade_02_brasa_delivery/README.md).
