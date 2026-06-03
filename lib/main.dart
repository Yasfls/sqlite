import 'package:flutter/material.dart';
import 'package:floor/floor.dart';
import 'database/app_database.dart';
import 'repositories/lancamento_repository.dart';
import 'pages/home_screen.dart';
 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
 
  final database = await $FloorAppDatabase

      .databaseBuilder('controle_financeiro.db')
      .addCallback(Callback(
        onCreate: (database, version) async {
          await database.execute(
            "INSERT INTO Categoria (id, nome, cor) VALUES (1, 'Alimentação', 'Vermelho')",
          );
          await database.execute(
            "INSERT INTO Categoria (id, nome, cor) VALUES (2, 'Transporte', 'Azul')",
          );
          await database.execute(
            "INSERT INTO Categoria (id, nome, cor) VALUES (3, 'Lazer', 'Verde')",
          );
        },
      ))
      .build();
 
  final lancamentoRepository = LancamentoRepository(
    database.lancamentoDao,
  );
 
  runApp(
    MyApp(
      repository: lancamentoRepository,
    ),
  );
}
 
class MyApp extends StatelessWidget {
  final LancamentoRepository repository;
 
  const MyApp({
    super.key,
    required this.repository,
  });
 
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controle Financeiro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green,
      ),
      home: HomeScreen(
        repository: repository,
      ),
    );
  }
}