# Lista de Tarefas - Flutter App

Um aplicativo Flutter completo para gerenciamento de tarefas com banco de dados SQLite.

## 📱 Funcionalidades

- ✅ Adicionar novas tarefas
- ✏️ Editar tarefas existentes
- ☑️ Marcar tarefas como concluídas/não concluídas
- 🗑️ Deletar tarefas (com confirmação)
- 💾 Persistência de dados com SQLite
- 📱 Interface responsiva e intuitiva

## 🏗️ Estrutura do Projeto

```
lib/
├── main.dart                 # Arquivo principal do app
├── models/
│   └── tarefa.dart          # Modelo de dados da Tarefa
├── db/
│   └── database_helper.dart # Helper para operações do banco SQLite
└── screens/
    ├── home_screen.dart     # Tela principal (lista de tarefas)
    └── add_task_screen.dart # Tela de cadastro/edição
```

## 🗄️ Modelo de Dados

### Tarefa
- `id` (int, chave primária)
- `titulo` (String)
- `descricao` (String opcional)
- `concluida` (int: 0 = não, 1 = sim)
- `dataCriacao` (String - timestamp ISO8601)

## 🚀 Como Executar

1. Certifique-se de ter o Flutter instalado
2. Clone o projeto
3. Execute `flutter pub get` para instalar as dependências
4. Execute `flutter run` para rodar o app

## 📦 Dependências

- `sqflite: ^2.3.0` - Banco de dados SQLite
- `path: ^1.8.3` - Manipulação de caminhos de arquivos

## 🎨 Interface

### Tela Principal (Home)
- Lista todas as tarefas
- Checkbox para marcar como concluída
- Botão de edição para cada tarefa
- Botão de exclusão para cada tarefa
- Swipe para deletar (com confirmação)
- Botão flutuante (+) para adicionar nova tarefa
- Estado vazio com ícone e mensagem quando não há tarefas

### Tela de Cadastro/Edição
- Formulário com campos de título (obrigatório) e descrição (opcional)
- Validação de campos
- Botão de salvar no AppBar
- Botão principal para criar/atualizar tarefa
- Feedback visual com SnackBar

## 🔧 Funcionalidades Técnicas

- Padrão Singleton para DatabaseHelper
- Operações assíncronas com Future/async-await
- Validação de formulários
- Navegação entre telas com retorno de dados
- Gerenciamento de estado com setState
- Tratamento de erros
- Interface Material Design

