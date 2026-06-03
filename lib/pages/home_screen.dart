import 'package:flutter/material.dart';

import '../database/entities/lancamento.dart';
import '../repositories/lancamento_repository.dart';
import 'lancamento_form_screen.dart';

class HomeScreen extends StatefulWidget {
  final LancamentoRepository repository;

  const HomeScreen({
    super.key,
    required this.repository,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String filtro = 'Todos';

  Future<double> calcularSaldo(List<Lancamento> lancamentos) async {
    double receitas = 0;
    double despesas = 0;

    for (final l in lancamentos) {
      if (l.tipo == 'receita') {
        receitas += l.valor;
      } else {
        despesas += l.valor;
      }
    }

    return receitas - despesas;
  }

  List<Lancamento> aplicarFiltro(List<Lancamento> lista) {
    if (filtro == 'Receitas') {
      return lista.where((l) => l.tipo == 'receita').toList();
    }

    if (filtro == 'Despesas') {
      return lista.where((l) => l.tipo == 'despesa').toList();
    }

    return lista;
  }

  Future<void> excluirLancamento(Lancamento lancamento) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Excluir lançamento'),
          content: const Text(
            'Deseja realmente excluir este lançamento?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await widget.repository.remove(lancamento);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle Financeiro'),
      ),
      body: StreamBuilder<List<Lancamento>>(
        stream: widget.repository.watchAll(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final todosLancamentos = snapshot.data!;
          final lancamentos = aplicarFiltro(todosLancamentos);

          return FutureBuilder<double>(
            future: calcularSaldo(todosLancamentos),
            builder: (context, saldoSnapshot) {
              final saldo = saldoSnapshot.data ?? 0;

              return Column(
                children: [
                  Card(
                    margin: const EdgeInsets.all(12),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text(
                            'Saldo Total',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'R\$ ${saldo.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 24,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: DropdownButtonFormField<String>(
                      value: filtro,
                      decoration: const InputDecoration(
                        labelText: 'Filtrar',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'Todos',
                          child: Text('Todos'),
                        ),
                        DropdownMenuItem(
                          value: 'Receitas',
                          child: Text('Receitas'),
                        ),
                        DropdownMenuItem(
                          value: 'Despesas',
                          child: Text('Despesas'),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          filtro = value!;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 10),

                  Expanded(
                    child: lancamentos.isEmpty
                        ? const Center(
                            child: Text(
                              'Nenhum lançamento cadastrado',
                            ),
                          )
                        : ListView.builder(
                            itemCount: lancamentos.length,
                            itemBuilder: (context, index) {
                              final lancamento =
                                  lancamentos[index];

                              return Card(
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                child: ListTile(
                                  title: Text(
                                    lancamento.descricao,
                                  ),
                                  subtitle: Text(
                                    '${lancamento.tipo.toUpperCase()} • ${lancamento.data}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'R\$ ${lancamento.valor.toStringAsFixed(2)}',
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.edit),
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  LancamentoFormScreen(
                                                repository:
                                                    widget.repository,
                                                lancamento:
                                                    lancamento,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.delete,
                                        ),
                                        onPressed: () =>
                                            excluirLancamento(
                                          lancamento,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => LancamentoFormScreen(
                repository: widget.repository,
              ),
            ),
          );
        },
      ),
    );
  }
}