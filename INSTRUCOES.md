# 📋 Instruções para Executar o App Lista de Tarefas

## 🔧 Pré-requisitos

1. **Flutter SDK** instalado (versão 3.0.0 ou superior)
2. **Android Studio** ou **VS Code** com extensões Flutter
3. **Emulador Android** ou **dispositivo físico** conectado

## 🚀 Passos para Execução

### 1. Preparar o Ambiente
```bash
# Verificar se o Flutter está instalado
flutter doctor

# Verificar dispositivos disponíveis
flutter devices
```

### 2. Instalar Dependências
```bash
# Navegar para o diretório do projeto
cd lista_de_tarefas

# Instalar as dependências
flutter pub get
```

### 3. Executar o App
```bash
# Executar no emulador/dispositivo conectado
flutter run

# Ou executar em modo debug
flutter run --debug

# Ou executar em modo release
flutter run --release
```

## 📱 Como Usar o App

### Tela Principal
1. **Visualizar Tarefas**: Todas as tarefas aparecem em uma lista
2. **Marcar como Concluída**: Toque no checkbox ao lado da tarefa
3. **Editar Tarefa**: Toque no ícone de lápis
4. **Excluir Tarefa**: Toque no ícone de lixeira ou deslize para a esquerda
5. **Adicionar Nova Tarefa**: Toque no botão flutuante (+)

### Tela de Cadastro/Edição
1. **Título**: Campo obrigatório para o nome da tarefa
2. **Descrição**: Campo opcional para detalhes adicionais
3. **Salvar**: Toque no ícone de salvar no AppBar ou no botão principal
4. **Cancelar**: Use o botão voltar ou cancelar (modo edição)

## 🗂️ Estrutura de Arquivos Criados

```
lista_de_tarefas/
├── pubspec.yaml                    # Configurações e dependências
├── README.md                       # Documentação do projeto
├── INSTRUCOES.md                   # Este arquivo
└── lib/
    ├── main.dart                   # Ponto de entrada do app
    ├── models/
    │   └── tarefa.dart            # Modelo de dados
    ├── db/
    │   └── database_helper.dart   # Operações do banco SQLite
    └── screens/
        ├── home_screen.dart       # Tela principal
        └── add_task_screen.dart   # Tela de cadastro/edição
```

## 🔍 Funcionalidades Implementadas

✅ **CRUD Completo**
- Create (Criar tarefas)
- Read (Listar tarefas)
- Update (Editar tarefas e marcar como concluída)
- Delete (Excluir tarefas)

✅ **Interface Intuitiva**
- Material Design
- Feedback visual
- Confirmação para exclusão
- Estados vazios
- Validação de formulários

✅ **Persistência de Dados**
- Banco SQLite local
- Dados mantidos entre sessões
- Operações assíncronas

## 🐛 Solução de Problemas

### Erro de Dependências
```bash
flutter clean
flutter pub get
```

### Erro de Build
```bash
flutter clean
flutter pub get
flutter run
```

### Problemas com Emulador
```bash
# Listar emuladores
flutter emulators

# Iniciar emulador específico
flutter emulators --launch <emulator_id>
```

## 📝 Próximos Passos (Melhorias Futuras)

- [ ] Adicionar categorias para tarefas
- [ ] Implementar filtros (concluídas/pendentes)
- [ ] Adicionar data de vencimento
- [ ] Notificações push
- [ ] Sincronização na nuvem
- [ ] Temas escuro/claro
- [ ] Backup e restauração

