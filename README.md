# MACYP — Plataforma de Cursos

O **MACYP** é uma aplicação desenvolvida como projeto acadêmico do curso de Análise e Desenvolvimento de Sistemas da Universidade Municipal de São Caetano do Sul (USCS).

A plataforma tem como objetivo disponibilizar cursos e conteúdos de aprendizagem relacionados à produção de moda, fotografia, iluminação e tratamento de imagens, permitindo que os usuários acompanhem seu progresso durante os estudos.

## Funcionalidades

- **Cadastro de usuários:** criação de conta na plataforma.
- **Login:** autenticação de usuários.
- **Listagem de cursos:** visualização dos cursos disponíveis.
- **Detalhes dos cursos:** acesso às informações e às aulas de cada curso.
- **Inscrição:** possibilidade de se inscrever nos cursos.
- **Conclusão de aulas:** registro das aulas concluídas.
- **Acompanhamento de progresso:** visualização da evolução do usuário nos cursos.

## Tecnologias utilizadas

### Aplicativo
- Flutter
- Dart

### Backend
- Node.js
- Express
- JavaScript
- API REST

### Banco de dados
- MySQL

## Estrutura do projeto

```text
MACYP/
├── macyp-api/
│   ├── database/
│   │   ├── schema.sql
│   │   └── seed.sql
│   ├── src/
│   │   ├── middleware/
│   │   ├── routes/
│   │   ├── db.js
│   │   └── server.js
│   ├── .env.example
│   └── package.json
│
├── macyp_app_completo/
│   ├── lib/
│   │   ├── config.dart
│   │   ├── models/
│   │   ├── screens/
│   │   ├── services/
│   │   └── widgets/
│   └── pubspec.yaml
│
└── README.md
```

## Como executar o projeto

### 1. Pré-requisitos

Antes de iniciar, é necessário ter instalado:

- Flutter SDK
- Dart SDK
- Node.js e npm
- MySQL Server
- Um navegador compatível ou emulador Android

### 2. Configurar o banco de dados

1. Inicie o servidor MySQL.
2. Abra o MySQL Workbench.
3. Execute o arquivo `macyp-api/database/schema.sql`.
4. Em seguida, execute `macyp-api/database/seed.sql`.

O primeiro arquivo cria a estrutura do banco de dados e o segundo insere os dados iniciais dos cursos e das aulas.

### 3. Configurar a API

Abra o terminal na pasta `macyp-api` e instale as dependências:

```bash
npm install
```

Crie um arquivo chamado `.env`, utilizando o `.env.example` como referência.

Configure as informações de conexão com o MySQL e a chave secreta de autenticação.

Depois, inicie a API:

```bash
npm run dev
```

A API será iniciada na porta 3000.

### 4. Executar o aplicativo Flutter

Abra outro terminal na pasta `macyp_app_completo`.

Instale as dependências:

```bash
flutter pub get
```

Execute o aplicativo no navegador Microsoft Edge:

```bash
flutter run -d edge
```

**Importante:** mantenha a API em execução enquanto utiliza o aplicativo.

## API

A aplicação utiliza uma API REST para comunicação entre o Flutter e o backend.

Principais rotas disponíveis:

| Método | Rota | Descrição |
|---|---|---|
| POST | `/auth/register` | Cadastro de usuário |
| POST | `/auth/login` | Autenticação |
| GET | `/cursos` | Listagem de cursos |
| GET | `/cursos/:id` | Detalhes de um curso |
| POST | `/cursos/:id/inscricao` | Inscrição em curso |
| GET | `/progresso` | Consulta de progresso |
| POST | `/progresso` | Registro de aula concluída |

## Objetivo acadêmico

O MACYP foi desenvolvido com o propósito de aplicar conhecimentos de desenvolvimento mobile, integração com APIs, backend e banco de dados relacional, reunindo essas tecnologias em uma única aplicação.

---

**Projeto acadêmico — USCS | Análise e Desenvolvimento de Sistemas**