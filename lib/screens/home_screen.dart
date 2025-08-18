import 'package:flutter/material.dart';
import '../models/tarefa.dart';
import '../db/database_helper.dart';
import 'add_task_screen.dart';

class HomeScreen extends StatefulWidget {
  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Tarefa> _tarefas = [];
  List<Tarefa> _tarefasFiltradas = [];

  // Filtros
  String? _filtroCategoria;
  int? _filtroPrioridade;
  bool _mostrarConcluidas = true;

  // Ordenação
  String _ordenacao = 'data'; // 'data', 'prioridade', 'categoria'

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
    _loadTarefas();
  }

  Future<void> _loadTarefas() async {
    final tarefas = await _databaseHelper.getTarefas();
    setState(() {
      _tarefas = tarefas;
      _aplicarFiltros();
    });
  }

  void _aplicarFiltros() {
    List<Tarefa> tarefasFiltradas = List.from(_tarefas);

    if (_filtroCategoria != null) {
      tarefasFiltradas = tarefasFiltradas
          .where((t) => t.categoria == _filtroCategoria)
          .toList();
    }

    if (_filtroPrioridade != null) {
      tarefasFiltradas = tarefasFiltradas
          .where((t) => t.prioridade == _filtroPrioridade)
          .toList();
    }

    if (!_mostrarConcluidas) {
      tarefasFiltradas =
          tarefasFiltradas.where((t) => t.concluida == 0).toList();
    }

    switch (_ordenacao) {
      case 'prioridade':
        tarefasFiltradas.sort((a, b) {
          if (a.prioridade == null && b.prioridade == null) return 0;
          if (a.prioridade == null) return 1;
          if (b.prioridade == null) return -1;
          return b.prioridade!.compareTo(a.prioridade!);
        });
        break;
      case 'categoria':
        tarefasFiltradas.sort((a, b) {
          if (a.categoria == null && b.categoria == null) return 0;
          if (a.categoria == null) return 1;
          if (b.categoria == null) return -1;
          return a.categoria!.compareTo(b.categoria!);
        });
        break;
      case 'data':
      default:
        tarefasFiltradas.sort((a, b) => DateTime.parse(b.dataCriacao)
            .compareTo(DateTime.parse(a.dataCriacao)));
        break;
    }

    setState(() {
      _tarefasFiltradas = tarefasFiltradas;
    });
  }

  Future<void> _toggleTarefa(Tarefa tarefa) async {
    tarefa.concluida = tarefa.concluida == 1 ? 0 : 1;
    await _databaseHelper.updateTarefa(tarefa);
    _loadTarefas();
  }

  Future<void> _deleteTarefa(int id) async {
    await _databaseHelper.deleteTarefa(id);
    _loadTarefas();
  }

  void _showDeleteDialog(Tarefa tarefa) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Excluir Tarefa'),
        content: Text('Tem certeza que deseja excluir "${tarefa.titulo}"?'),
        actions: [
          TextButton(
            child: Text('Cancelar'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          TextButton(
            child: Text('Excluir'),
            onPressed: () {
              _deleteTarefa(tarefa.id!);
              Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }

  void _showFiltrosDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: Text('Filtros e Ordenação'),
              content: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Categoria
                    Text('Categoria:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButton<String?>(
                      value: _filtroCategoria,
                      isExpanded: true,
                      hint: Text('Todas as categorias'),
                      items: [
                        DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Todas as categorias'),
                        ),
                        ..._categorias.map((c) => DropdownMenuItem<String?>(
                          value: c,
                          child: Text(c),
                        ))
                      ],
                      onChanged: (value) {
                        setStateDialog(() => _filtroCategoria = value);
                      },
                    ),
                    SizedBox(height: 16),

                    // Prioridade
                    Text('Prioridade:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButton<int?>(
                      value: _filtroPrioridade,
                      isExpanded: true,
                      hint: Text('Todas as prioridades'),
                      items: [
                        DropdownMenuItem<int?>(
                          value: null,
                          child: Text('Todas as prioridades'),
                        ),
                        ..._prioridades.map((p) => DropdownMenuItem<int?>(
                          value: p['value'],
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: p['color'],
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 8),
                              Text(p['label']),
                            ],
                          ),
                        )),
                      ],
                      onChanged: (value) {
                        setStateDialog(() => _filtroPrioridade = value);
                      },
                    ),
                    SizedBox(height: 16),

                    // Status
                    CheckboxListTile(
                      title: Text('Mostrar tarefas concluídas'),
                      value: _mostrarConcluidas,
                      onChanged: (value) {
                        setStateDialog(() => _mostrarConcluidas = value ?? true);
                      },
                    ),
                    SizedBox(height: 16),

                    // Ordenação
                    Text('Ordenar por:', style: TextStyle(fontWeight: FontWeight.bold)),
                    DropdownButton<String>(
                      value: _ordenacao,
                      isExpanded: true,
                      items: [
                        DropdownMenuItem(value: 'data', child: Text('Data de criação')),
                        DropdownMenuItem(value: 'prioridade', child: Text('Prioridade')),
                        DropdownMenuItem(value: 'categoria', child: Text('Categoria')),
                      ],
                      onChanged: (value) {
                        setStateDialog(() => _ordenacao = value ?? 'data');
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  child: Text('Limpar Filtros'),
                  onPressed: () {
                    setStateDialog(() {
                      _filtroCategoria = null;
                      _filtroPrioridade = null;
                      _mostrarConcluidas = true;
                      _ordenacao = 'data';
                    });
                  },
                ),
                TextButton(
                  child: Text('Aplicar'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    _aplicarFiltros();
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  String _getPrioridadeLabel(int? prioridade) {
    if (prioridade == null) return '';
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
        title: Text('Lista de Tarefas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list),
            onPressed: _showFiltrosDialog,
          ),
        ],
      ),
      body: _tarefasFiltradas.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.task_alt, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              _tarefas.isEmpty
                  ? 'Nenhuma tarefa encontrada'
                  : 'Nenhuma tarefa corresponde aos filtros',
              style: TextStyle(fontSize: 18, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              _tarefas.isEmpty
                  ? 'Toque no botão + para adicionar uma nova tarefa'
                  : 'Tente ajustar os filtros ou adicionar novas tarefas',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView.builder(
        itemCount: _tarefasFiltradas.length,
        itemBuilder: (context, index) {
          final tarefa = _tarefasFiltradas[index];
          return Dismissible(
            key: Key(tarefa.id.toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              color: Colors.red,
              alignment: Alignment.centerRight,
              padding: EdgeInsets.only(right: 20),
              child: Icon(Icons.delete, color: Colors.white),
            ),
            confirmDismiss: (_) async {
              _showDeleteDialog(tarefa);
              return false;
            },
            child: Card(
              margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: ListTile(
                leading: Checkbox(
                  value: tarefa.concluida == 1,
                  onChanged: (_) => _toggleTarefa(tarefa),
                ),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        tarefa.titulo,
                        style: TextStyle(
                          decoration: tarefa.concluida == 1
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: tarefa.concluida == 1
                              ? Colors.grey
                              : Colors.black,
                        ),
                      ),
                    ),
                    if (tarefa.prioridade != null)
                      Container(
                        width: 12,
                        height: 12,
                        margin: EdgeInsets.only(left: 8),
                        decoration: BoxDecoration(
                          color: _getPrioridadeColor(tarefa.prioridade),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (tarefa.descricao != null &&
                        tarefa.descricao!.isNotEmpty)
                      Text(
                        tarefa.descricao!,
                        style: TextStyle(
                          decoration: tarefa.concluida == 1
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                          color: tarefa.concluida == 1
                              ? Colors.grey
                              : Colors.black54,
                        ),
                      ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        if (tarefa.categoria != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              tarefa.categoria!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ),
                        if (tarefa.categoria != null &&
                            tarefa.prioridade != null)
                          SizedBox(width: 8),
                        if (tarefa.prioridade != null)
                          Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getPrioridadeColor(tarefa.prioridade)
                                  .withOpacity(0.2),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _getPrioridadeLabel(tarefa.prioridade),
                              style: TextStyle(
                                fontSize: 12,
                                color: _getPrioridadeColor(tarefa.prioridade),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTaskScreen()),
          );
          if (result == true) {
            _loadTarefas();
          }
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
