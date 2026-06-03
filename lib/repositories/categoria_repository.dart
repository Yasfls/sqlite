import '../database/dao/categoria_dao.dart';
import '../database/entities/categoria.dart';

class CategoriaRepository {
  final CategoriaDao dao;

  CategoriaRepository(this.dao);

  Future<List<Categoria>> getAll() {
    return dao.findAll();
  }

  Future<void> save(Categoria categoria) async {
    if (categoria.id == null) {
      await dao.insertCategoria(categoria);
    } else {
      await dao.updateCategoria(categoria);
    }
  }

  Future<void> remove(Categoria categoria) async {
    await dao.deleteCategoria(categoria);
  }
}