import 'package:flutter/material.dart';

import '../database/entities/categoria.dart';
import '../database/entities/lancamento.dart';
import '../repositories/lancamento_repository.dart';

class LancamentoFormScreen extends StatefulWidget {
  final LancamentoRepository repository;
  final Lancamento? lancamento;

  const LancamentoFormScreen({
    super.key,
    required this.repository,
    this.lancamento,
  });

  @override
  State<LancamentoFormScreen> createState() =>
      _LancamentoFormScreenState();
}

class _LancamentoFormScreenState
    extends State<LancamentoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final descricaoController = TextEditingController();
  final valorController = TextEditingController();

  String tipo = 'receita';

  DateTime dataSelecionada = DateTime.now();

  int categoriaId = 1;

  @override
  void initState() {
    super.initState();

    if (widget.lancamento != null) {
      final l = widget.lancamento!;

      descricaoController.text = l.descricao;
      valorController.text = l.valor.toString();

      tipo = l.tipo;
      categoriaId = l.categoriaId;

      dataSelecionada = DateTime.parse(l.data);
    }
  }

  @override
  void dispose() {
    descricaoController.dispose();
    valorController.dispose();
    super.dispose();
  }

  Future<void> selecionarData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: dataSelecionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (data != null) {
      setState(() {
        dataSelecionada = data;
      });
    }
  }

  Future<void> salvar() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final lancamento = Lancamento(
      id: widget.lancamento?.id,
      descricao: descricaoController.text,
      valor: double.parse(
        valorController.text.replaceAll(',', '.'),
      ),
      tipo: tipo,
      data: dataSelecionada.toIso8601String(),
      categoriaId: categoriaId,
    );

    await widget.repository.save(lancamento);

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.lancamento != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          editando
              ? 'Editar Lançamento'
              : 'Novo Lançamento',
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: descricaoController,
                decoration: const InputDecoration(
                  labelText: 'Descrição',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe a descrição';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: valorController,
                keyboardType:
                    const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Valor',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Informe o valor';
                  }

                  if (double.tryParse(
                        value.replaceAll(',', '.'),
                      ) ==
                      null) {
                    return 'Valor inválido';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                value: tipo,
                decoration: const InputDecoration(
                  labelText: 'Tipo',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'receita',
                    child: Text('Receita'),
                  ),
                  DropdownMenuItem(
                    value: 'despesa',
                    child: Text('Despesa'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    tipo = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<int>(
                value: categoriaId,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 1,
                    child: Text('Alimentação'),
                  ),
                  DropdownMenuItem(
                    value: 2,
                    child: Text('Transporte'),
                  ),
                  DropdownMenuItem(
                    value: 3,
                    child: Text('Lazer'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    categoriaId = value!;
                  });
                },
              ),

              const SizedBox(height: 16),

              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: const BorderSide(),
                ),
                title: const Text('Data'),
                subtitle: Text(
                  '${dataSelecionada.day.toString().padLeft(2, '0')}/'
                  '${dataSelecionada.month.toString().padLeft(2, '0')}/'
                  '${dataSelecionada.year}',
                ),
                trailing: const Icon(
                  Icons.calendar_month,
                ),
                onTap: selecionarData,
              ),

              const SizedBox(height: 24),

              ElevatedButton.icon(
                onPressed: salvar,
                icon: const Icon(Icons.save),
                label: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}