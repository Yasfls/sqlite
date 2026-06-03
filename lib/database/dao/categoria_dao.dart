import 'package:floor/floor.dart';

import '../entities/categoria.dart';

@dao
abstract class CategoriaDao {
  @Query('SELECT * FROM Categoria ORDER BY nome')
  Future<List<Categoria>> findAll();

  @insert
  Future<void> insertCategoria(Categoria categoria);

  @update
  Future<void> updateCategoria(Categoria categoria);

  @delete
  Future<void> deleteCategoria(Categoria categoria);
}