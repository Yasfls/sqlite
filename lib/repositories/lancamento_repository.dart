import '../database/dao/lancamento_dao.dart';
import '../database/entities/lancamento.dart';

class LancamentoRepository {
  final LancamentoDao dao;

  LancamentoRepository(this.dao);

  Future<List<Lancamento>> getAll() {
    return dao.findAll();
  }

  Stream<List<Lancamento>> watchAll() {
    return dao.watchAll();
  }

  Future<List<Lancamento>> getByTipo(String tipo) {
    return dao.findByTipo(tipo);
  }

  Future<void> save(Lancamento lancamento) async {
    if (lancamento.id == null) {
      await dao.insertLancamento(lancamento);
    } else {
      await dao.updateLancamento(lancamento);
    }
  }

  Future<void> remove(Lancamento lancamento) async {
    await dao.deleteLancamento(lancamento);
  }
}