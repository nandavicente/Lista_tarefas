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

  @override
  void initState() {
    super.initState();
    _loadTarefas();
  }

  Future<void> _loadTarefas() async {
    final tarefas = await _databaseHelper.getTarefas();
    setState(() {
      _tarefas = tarefas;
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
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Excluir Tarefa'),
          content: Text('Tem certeza que deseja excluir "${tarefa.titulo}"?'),
          actions: [
            TextButton(
              child: Text('Cancelar'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Excluir'),
              onPressed: () {
                _deleteTarefa(tarefa.id!);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Lista de Tarefas'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: _tarefas.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.task_alt,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Nenhuma tarefa encontrada',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Toque no botão + para adicionar uma nova tarefa',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _tarefas.length,
              itemBuilder: (context, index) {
                final tarefa = _tarefas[index];
                return Dismissible(
                  key: Key(tarefa.id.toString()),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: EdgeInsets.only(right: 20),
                    child: Icon(
                      Icons.delete,
                      color: Colors.white,
                    ),
                  ),
                  confirmDismiss: (direction) async {
                    _showDeleteDialog(tarefa);
                    return false;
                  },
                  child: Card(
                    margin: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: ListTile(
                      leading: Checkbox(
                        value: tarefa.concluida == 1,
                        onChanged: (bool? value) {
                          _toggleTarefa(tarefa);
                        },
                      ),
                      title: Text(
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
                      subtitle: tarefa.descricao != null && tarefa.descricao!.isNotEmpty
                          ? Text(
                              tarefa.descricao!,
                              style: TextStyle(
                                decoration: tarefa.concluida == 1
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                                color: tarefa.concluida == 1
                                    ? Colors.grey
                                    : Colors.black54,
                              ),
                            )
                          : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit),
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddTaskScreen(tarefa: tarefa),
                                ),
                              );
                              if (result == true) {
                                _loadTarefas();
                              }
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              _showDeleteDialog(tarefa);
                            },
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
            MaterialPageRoute(builder: (context) => AddTaskScreen()),
          );
          if (result == true) {
            _loadTarefas();
          }
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
    );
  }
}

