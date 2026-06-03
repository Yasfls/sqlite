import 'package:floor/floor.dart';

@Entity(tableName: 'Categoria')
class Categoria {
  @PrimaryKey(autoGenerate: true)
  final int? id;

  final String nome;

  final String cor;

  Categoria({
    this.id,
    required this.nome,
    required this.cor,
  });

  @override
  String toString() {
    return nome;
  }
}