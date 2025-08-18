import 'package:flutter/material.dart';
import '../models/tarefa.dart';
import '../db/database_helper.dart';

class AddTaskScreen extends StatefulWidget {
  final Tarefa? tarefa;

  AddTaskScreen({this.tarefa});

  @override
  _AddTaskScreenState createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloController = TextEditingController();
  final _descricaoController = TextEditingController();
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  bool _isEditing = false;

  // Novos campos para categoria e prioridade
  String? _selectedCategoria;
  int? _selectedPrioridade;

  // Listas de opções
  final List<String> _categorias = [
    'Trabalho',
    'Pessoal',
    'Estudos',
    'Compras',
    'Saúde',
    'Casa',
    'Lazer',
    'Outros',
  ];

  final List<Map<String, dynamic>> _prioridades = [
    {'value': 0, 'label': 'Baixa', 'color': Colors.green},
    {'value': 1, 'label': 'Média', 'color': Colors.orange},
    {'value': 2, 'label': 'Alta', 'color': Colors.red},
  ];

  @override
  void initState() {
    super.initState();
    if (widget.tarefa != null) {
      _isEditing = true;
      _tituloController.text = widget.tarefa!.titulo;
      _descricaoController.text = widget.tarefa!.descricao ?? '';
      _selectedCategoria = widget.tarefa!.categoria;
      _selectedPrioridade = widget.tarefa!.prioridade;
    }
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _descricaoController.dispose();
    super.dispose();
  }

  Future<void> _saveTarefa() async {
    if (_formKey.currentState!.validate()) {
      final tarefa = Tarefa(
        id: _isEditing ? widget.tarefa!.id : null,
        titulo: _tituloController.text.trim(),
        descricao: _descricaoController.text.trim().isEmpty
            ? null
            : _descricaoController.text.trim(),
        concluida: _isEditing ? widget.tarefa!.concluida : 0,
        dataCriacao: _isEditing
            ? widget.tarefa!.dataCriacao
            : DateTime.now().toIso8601String(),
        categoria: _selectedCategoria, // Novo campo
        prioridade: _selectedPrioridade, // Novo campo
      );

      try {
        if (_isEditing) {
          await _databaseHelper.updateTarefa(tarefa);
        } else {
          await _databaseHelper.insertTarefa(tarefa);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing
                ? 'Tarefa atualizada com sucesso!'
                : 'Tarefa criada com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );

        Navigator.pop(context, true);
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao salvar tarefa: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _getPrioridadeLabel(int? prioridade) {
    if (prioridade == null) return 'Não definida';
    return _prioridades.firstWhere((p) => p['value'] == prioridade)['label'];
  }

  Color _getPrioridadeColor(int? prioridade) {
    if (prioridade == null) return Colors.grey;
    return _prioridades.firstWhere((p) => p['value'] == prioridade)['color'];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar Tarefa' : 'Nova Tarefa'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.save),
            onPressed: _saveTarefa,
          ),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Título da Tarefa',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _tituloController,
                        decoration: InputDecoration(
                          hintText: 'Digite o título da tarefa',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Por favor, digite um título para a tarefa';
                          }
                          return null;
                        },
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Descrição (Opcional)',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                      SizedBox(height: 8),
                      TextFormField(
                        controller: _descricaoController,
                        decoration: InputDecoration(
                          hintText: 'Digite uma descrição para a tarefa',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Nova seção para Categoria
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Categoria',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                      SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: _selectedCategoria,
                        decoration: InputDecoration(
                          hintText: 'Selecione uma categoria',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.category),
                        ),
                        items: _categorias.map((String categoria) {
                          return DropdownMenuItem<String>(
                            value: categoria,
                            child: Text(categoria),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCategoria = newValue;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Nova seção para Prioridade
              Card(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Prioridade',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange,
                        ),
                      ),
                      SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        value: _selectedPrioridade,
                        decoration: InputDecoration(
                          hintText: 'Selecione a prioridade',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.priority_high),
                        ),
                        items: _prioridades.map((Map<String, dynamic> prioridade) {
                          return DropdownMenuItem<int>(
                            value: prioridade['value'],
                            child: Row(
                              children: [
                                Container(
                                  width: 12,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: prioridade['color'],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Text(prioridade['label']),
                              ],
                            ),
                          );
                        }).toList(),
                        onChanged: (int? newValue) {
                          setState(() {
                            _selectedPrioridade = newValue;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveTarefa,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  _isEditing ? 'Atualizar Tarefa' : 'Criar Tarefa',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (_isEditing) ...[
                SizedBox(height: 16),
                OutlinedButton(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.grey,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Cancelar',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}