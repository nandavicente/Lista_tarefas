class Tarefa {
  int? id;
  String titulo;
  String? descricao;
  int concluida;
  String dataCriacao;

  Tarefa({
    this.id,
    required this.titulo,
    this.descricao,
    required this.concluida,
    required this.dataCriacao,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'descricao': descricao,
      'concluida': concluida,
      'dataCriacao': dataCriacao,
    };
  }

  factory Tarefa.fromMap(Map<String, dynamic> map) {
    return Tarefa(
      id: map['id'],
      titulo: map['titulo'],
      descricao: map['descricao'],
      concluida: map['concluida'],
      dataCriacao: map['dataCriacao'],
    );
  }
}


