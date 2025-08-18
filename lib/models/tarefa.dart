class Tarefa {
  int? id;
  String titulo;
  String? descricao;
  int concluida;
  String dataCriacao;
  String? categoria;
  int? prioridade;

  Tarefa({
    this.id,
    required this.titulo,
    this.descricao,
    required this.concluida,
    required this.dataCriacao,
    this.categoria,
    this.prioridade,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'concluida': concluida,
      'dataCriacao': dataCriacao,
      'categoria': categoria,
      'prioridade': prioridade,
    };
  }

  factory Tarefa.fromMap(Map<String, dynamic> map) {
    return Tarefa(
      id: map['id'],
      titulo: map['titulo'],
      descricao: map['descricao'],
      concluida: map['concluida'],
      dataCriacao: map['dataCriacao'],
      categoria: map['categoria'],
      prioridade: map['prioridade'],
    );
  }
}