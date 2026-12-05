# Projeto OO — Sistema de Gerenciamento de Biblioteca

Aplicação web em Python para cadastrar usuários e livros, controlar empréstimos e devoluções e trocar mensagens em tempo real. O projeto parte da estrutura BMVC e organiza o código em modelos, controladores, templates e arquivos estáticos, com persistência local em JSON.

> **Contexto:** projeto acadêmico desenvolvido no terceiro semestre, utilizado como base para uma evolução na disciplina de Grafos. Os fluxos principais foram verificados com dados fictícios: cadastro, login, perfil, livros, empréstimos, devoluções e comunicação do chat. A proposta atual é execução local para estudo e apresentação.

## Sumário

- [Funcionalidades](#funcionalidades)
- [Tecnologias](#tecnologias)
- [Arquitetura e orientação a objetos](#arquitetura-e-orientação-a-objetos)
- [Estrutura do projeto](#estrutura-do-projeto)
- [Execução local](#execução-local)
- [Como utilizar](#como-utilizar)
- [Rotas HTTP](#rotas-http)
- [Chat em tempo real](#chat-em-tempo-real)
- [Persistência e regras de negócio](#persistência-e-regras-de-negócio)
- [Docker](#docker)
- [Problemas conhecidos](#problemas-conhecidos)
- [Verificação manual](#verificação-manual)
- [Publicação no GitHub](#publicação-no-github)
- [Contribuições](#contribuições)
- [Licença e créditos](#licença-e-créditos)

## Interface

A interface **Estante** usa HTML, CSS e JavaScript, integrada aos templates Bottle, sem etapa de build. Inclui menu compartilhado, painel com contadores reais, busca nas listagens, estados vazios e formulários com feedback. Empréstimos e devoluções usam seletores de livros e leitores, sem necessidade de copiar IDs.

O visual se adapta a telas pequenas; no celular, as linhas das tabelas viram cartões com rótulos. O chat mostra seu estado de conexão e utiliza o mesmo endereço do navegador para conectar à porta 5000.

Arquivos principais: `app/views/html/layout.tpl`, `app/static/css/app.css`, `app/static/js/app.js` e `app/static/js/chat.js`. As páginas de ajuda legadas do BMVC são mantidas separadamente.

## Funcionalidades

| Área | Implementação existente |
| --- | --- |
| Usuários | Cadastro com nome, e-mail, senha e confirmação; listagem de usuários |
| Autenticação | Login por e-mail e senha, cookie de sessão e logout |
| Perfil | Consulta, atualização dos dados e exclusão da própria conta |
| Livros | Cadastro de título, autor, editora, ano e ISBN; listagem do acervo |
| Empréstimos | Registro por e-mail e ID do livro; consulta de empréstimos ativos |
| Devoluções | Registro de devolução e consulta do histórico |
| Chat | Mensagens em tempo real, histórico persistido e lista de conectados |

Não há implementação de reservas, multas, prazo de devolução, edição/exclusão de livros ou gestão de múltiplos exemplares de um mesmo registro.

## Tecnologias

| Tecnologia | Utilização |
| --- | --- |
| Python 3 | Backend e regras de negócio |
| Bottle | Rotas HTTP, cookies e templates `.tpl` |
| python-socketio | Eventos e comunicação do chat |
| Eventlet | Servidor WSGI do Socket.IO |
| HTML, CSS e JavaScript | Interface e requisições ao backend |
| JSON | Persistência local |
| Docker | Configuração inicial de contêiner, com pendências |

Os testes locais foram executados com Python 3.9. As dependências diretas e o Engine.IO estão fixados em `requirements.txt`. O Dockerfile declara Python 3.12; a imagem Docker ainda não foi validada em execução.

As dependências externas importadas pelo backend são `bottle`, `eventlet` e `python-socketio`. A tela de gerenciamento carrega o cliente Socket.IO 4.5.4 via CDN, exigindo internet para esse recurso.

## Arquitetura e orientação a objetos

Fluxo principal: navegador → `route.py` → `Application` → classes de persistência → JSON. As respostas da interface utilizam templates Bottle. O servidor do chat é iniciado em uma thread separada pelo ponto de entrada.

| Componente | Responsabilidade |
| --- | --- |
| `route.py` | Receber requisições, obter campos, definir respostas e iniciar os servidores |
| `Application` | Coordenar autenticação, usuários, livros, empréstimos e renderização |
| `DataRecord` | Carregar/salvar usuários e manter sessões em memória |
| `BookDataRecord` | Carregar/salvar livros e empréstimos, validar cadastros e registrar devoluções |
| `UserAccount` | Representar nome, e-mail e senha de um usuário |
| `SuperAccount` | Especialização de usuário com permissões; não integrada ao fluxo da interface |
| `websocket_server.py` | Gerenciar conexões, mensagens e eventos do chat |
| `app/views/html/` | Definir as páginas da interface |

O projeto demonstra composição em `Application`, que utiliza instâncias de `DataRecord` e `BookDataRecord`, encapsulamento por atributos com prefixo `__` e herança em `SuperAccount`. A separação MVC é parcial: classes de persistência também implementam regras de negócio e algumas rotas renderizam templates diretamente.

## Estrutura do projeto

```text
Projeto_OO/
├── README.md
├── .gitignore
├── Dockerfile
├── .dockerignore
├── requirements.txt
├── tests/test_fluxos.py
├── bmvc_setup.sh
├── docker_install.sh
├── route.py
└── app/
    ├── controllers/
    │   ├── __init__.py
    │   ├── application.py
    │   ├── data_record.py
    │   ├── books_data_record.py
    │   ├── websocket_server.py
    │   └── db/
    │       ├── README
    │       ├── user_accounts.json  # Local, ignorado pelo Git
    │       ├── books.json          # Local, ignorado pelo Git
    │       ├── loans.json          # Local, ignorado pelo Git
    │       └── websocket.json      # Local, ignorado pelo Git
    ├── models/
    │   ├── __init__.py
    │   └── user_account.py
    ├── static/
    │   ├── css/
    │   ├── img/
    │   └── js/
    └── views/
        └── html/
            ├── portal.tpl
            ├── register.tpl
            ├── gerenciamento.tpl
            ├── perfil.tpl
            ├── cadastrar_livro.tpl
            ├── ver_livros.tpl
            ├── ver_usuarios.tpl
            ├── emprestar_livro.tpl
            ├── emprestimos.tpl
            ├── devolucao.tpl
            ├── historico_devolucoes.tpl
            ├── helper.tpl
            └── pagina.tpl
```

## Execução local

Os comandos abaixo são para Linux/Bash. É necessário ter Python 3, `pip` e `venv`. Os comandos abaixo partem da raiz do projeto. O ponto de entrada ajusta o diretório de trabalho para localizar templates e dados mesmo quando chamado por caminho absoluto.

### 1. Preparar o ambiente

```bash
cd /caminho/para/Projeto_OO
python3 -m venv .venv
source .venv/bin/activate
python -m pip install --upgrade pip
python -m pip install -r requirements.txt
```

### 2. Preparar os dados

Os JSON locais não são versionados. Em uma cópia nova, execute este comando para criar listas vazias. Arquivos existentes serão preservados.

```bash
python - <<'PY'
from pathlib import Path

folder = Path("app/controllers/db")
folder.mkdir(parents=True, exist_ok=True)
for name in ("user_accounts.json", "books.json", "loans.json", "websocket.json"):
    path = folder / name
    if not path.exists():
        path.write_text("[]\n", encoding="utf-8")
PY
```

Use `[]`, não arquivos vazios. JSON inválido em `books.json` não é tratado pelo carregamento atual. Uma instalação nova começa sem usuários; utilize `/register` para criar sua conta.

### 3. Iniciar

```bash
python route.py
```

| Serviço | Endereço configurado |
| --- | --- |
| Interface web | `http://127.0.0.1:8080` |
| Socket.IO | `http://localhost:5000` |

A raiz `/` redireciona para `/portal`. O chat inicia automaticamente; não execute seu servidor separadamente. Encerre com `Ctrl+C` e use `deactivate` para sair do ambiente virtual.

O servidor HTTP utiliza `debug=True`. As portas são 8080 e 5000. `APP_HOST` permite configurar o endereço de escuta; por padrão é `localhost`, e no Docker é `0.0.0.0`. O cookie funciona em HTTP local e recebe a opção `Secure` em requisições HTTPS. Não há carregamento automático de `.env`.

## Como utilizar

Com a aplicação iniciada:

1. Acesse `/register` e cadastre um usuário com dados fictícios.
2. Entre em `/portal` com e-mail e senha.
3. No gerenciamento, cadastre livros e consulte sua disponibilidade no acervo.
4. Registre um empréstimo selecionando o leitor e um livro disponível.
5. Consulte os empréstimos ativos e registre uma devolução.
6. Confira o histórico de devoluções.
7. Utilize o chat; abra outra sessão de navegador para verificar a comunicação.
8. Acesse o perfil para atualizar os dados ou excluir a conta.

## Rotas HTTP

| Método | Rota | Finalidade / entrada |
| --- | --- | --- |
| GET | `/` | Redirecionar ao portal |
| GET | `/static/<filepath:path>` | Servir arquivos de `app/static` |
| GET | `/helper` | Exibir ajuda do BMVC |
| GET | `/register` | Exibir cadastro de usuário |
| POST | `/register` | Formulário: `username`, `email`, `password`, `confirm_password` |
| GET | `/portal` | Exibir login |
| POST | `/portal` | Formulário: `email`, `password`; criar cookie de sessão |
| POST | `/logout` | Remover sessão e redirecionar ao portal |
| GET | `/gerenciamento` | Exibir painel; exige sessão válida |
| GET | `/cadastrar_livro` | Exibir cadastro de livro |
| POST | `/cadastrar_livro` | Formulário: `title`, `author`, `publisher`, `year`, `isbn` |
| GET | `/ver_livros` | Listar livros |
| GET | `/ver_usuarios` | Listar nomes e e-mails |
| GET | `/emprestar_livro` | Exibir formulário de empréstimo |
| POST | `/emprestar_livro` | JSON: `email`, `book_id`; ou formulário: `user_email`, `book_id` |
| GET | `/ver_emprestimos` | Listar empréstimos ativos |
| GET | `/devolucao` | Exibir tela de devolução |
| POST | `/devolver_livro` | JSON: `loan_id`, `return_date` |
| GET | `/historico_devolucoes` | Listar empréstimos devolvidos |
| GET | `/perfil` | Exibir perfil da sessão atual |
| POST | `/perfil` | Formulário: `username`, `email`, `password`, `confirm_password` |
| POST | `/perfil/excluir` | Excluir conta da sessão atual |
| GET | `/get_username` | Consultar nome do usuário da sessão |
| GET | `/get_messages` | Retornar histórico do chat em JSON |

As respostas misturam HTML, redirecionamentos e strings JSON. Operações JSON normalmente retornam `success` e `message` ou `redirect`, mas o cabeçalho `Content-Type` não é padronizado. Falhas de validação geralmente usam status 400; login inválido usa 401. Nem todas as rotas exigem autenticação.

## Chat em tempo real

O chat usa Socket.IO; um cliente WebSocket genérico não substitui diretamente seu cliente de protocolo.

| Evento | Direção | Dados / comportamento |
| --- | --- | --- |
| `connect` | Cliente → servidor | Adiciona conexão inicialmente como “Anônimo” |
| `set_username` | Cliente → servidor | Recebe uma string com o nome exibido |
| `send_message` | Cliente → servidor | Recebe `{"user": "Nome", "message": "Olá!"}` |
| `receive_message` | Servidor → clientes | Envia `id`, `user`, `message` e `timestamp` |
| `update_users` | Servidor → clientes | Envia lista de nomes conectados |
| `disconnect` | Cliente → servidor | Remove conexão e atualiza a lista |

Mensagens ficam em `websocket.json`; conexões ficam em memória. O histórico é carregado por `GET /get_messages`. O servidor não valida a identidade enviada pelo cliente contra a sessão HTTP e aceita qualquer origem com `cors_allowed_origins="*"`.

## Persistência e regras de negócio

Os arquivos em `app/controllers/db/` contêm listas JSON.

| Arquivo | Campos por registro |
| --- | --- |
| `user_accounts.json` | `username`, `email`, `password` |
| `books.json` | `id`, `title`, `author`, `publisher`, `year`, `isbn` |
| `loans.json` | `loan_id`, `user_email`, `book_id`, `loan_date`, `return_date` |
| `websocket.json` | `id`, `user`, `message`, `timestamp` |

- Cadastro de usuários verifica duplicidade por comparação exata de e-mail, sem normalização.
- Livros, empréstimos, mensagens e sessões recebem identificadores UUID.
- Título e autor aceitam apenas letras e espaços; números e pontuação são rejeitados.
- O ano deve ser inteiro positivo e não pode ultrapassar o ano atual.
- ISBN não tem validação de formato ou unicidade.
- Empréstimos exigem livro existente e sem outro empréstimo ativo. O backend não confirma se o e-mail pertence a um usuário cadastrado.
- `return_date: null` indica empréstimo ativo. Preencher esse campo registra a devolução e libera o livro.
- A data de devolução recebida não tem validação cronológica no backend.
- Datas geradas pelo servidor usam horário local do processo e formato `YYYY-MM-DD HH:MM:SS`, sem fuso explícito.
- Sessões ficam em memória e desaparecem ao reiniciar. O cookie dura uma hora; não há expiração equivalente no armazenamento das sessões.

Os JSON são regravados integralmente, sem transações ou bloqueio de concorrência. Para backup, pare a aplicação e copie a pasta de dados para um local privado. Não publique usuários reais, senhas ou conversas no repositório.

## Docker

O Dockerfile instala `requirements.txt`, copia o código e executa `route.py`. Os servidores escutam em `0.0.0.0` dentro do contêiner. Os JSON locais ficam fora da imagem e são disponibilizados por volume:

```bash
docker build -t projeto-oo .
docker run --rm --name projeto-oo \
  -p 127.0.0.1:8080:8080 \
  -p 127.0.0.1:5000:5000 \
  -v "$PWD/app/controllers/db:/bmeta/app/controllers/db" \
  projeto-oo
```

Também é possível executar `bash bmvc_setup.sh`. As portas publicadas ficam restritas à máquina local. A configuração foi corrigida, mas o build e a execução Docker ainda não foram testados; a execução Python local foi verificada.

`docker_install.sh` é um script antigo para Ubuntu 20.04 e não é necessário para executar o projeto com Python.

## Problemas conhecidos

As correções desta revisão abrangem o template de login, cookie local, preservação da senha ao editar o perfil, consulta de nome da sessão, inicialização do chat, referências de CSS e configuração de entrada do Docker. A classe `SuperAccount` também recebeu correção no construtor.

Limitações que permanecem no escopo acadêmico:

- Senhas continuam em texto puro nos JSON; use dados fictícios. Os logs de senhas foram removidos.
- Não há controle completo de acesso por perfil ou proteção CSRF; o chat utiliza o nome informado pelo cliente.
- Persistência JSON e sessões em memória são voltadas a uma instância local, sem transações ou bloqueio de concorrência.
- Títulos e autores ainda aceitam apenas letras e espaços; ISBN e data de devolução têm validação limitada.
- Um `books.json` inválido impede o carregamento; faça backup e corrija o conteúdo para uma lista JSON válida.
- O chat da interface depende do carregamento do cliente Socket.IO pela CDN e conecta à porta 5000 no mesmo host usado pelo navegador.

### Diagnóstico rápido

- **`ModuleNotFoundError`:** ative `.venv` e execute `python -m pip install -r requirements.txt`.
- **Porta ocupada:** encerre uma instância anterior antes de iniciar outra.
- **Chat desconectado:** verifique a saída do servidor, porta 5000, carregamento do CDN e console do navegador.

### Testes automatizados

```bash
python -m unittest discover -s tests -v
```

Os testes usam uma cópia temporária com dados fictícios, sem alterar os JSON do projeto. Cobrem rotas e templates, login/logout, edição de perfil sem troca de senha, livros, empréstimo duplicado, devolução, recarga dos dados, exclusão de conta e eventos do chat. Não há pipeline de integração contínua configurado.

Também foi realizada uma verificação local dos servidores em execução: acesso HTTP ao portal e entrega de uma mensagem entre dois clientes Socket.IO via WebSocket, com persistência do histórico. Essa verificação não substitui a conferência visual das telas no navegador.

## Verificação manual

Para conferir a experiência na interface, utilize dados fictícios:

1. Cadastro com senhas diferentes e e-mail duplicado deve falhar.
2. Login inválido deve retornar 401; login válido deve permitir abrir o gerenciamento.
3. Livro com ano futuro ou título rejeitado pela regra deve falhar.
4. Primeiro empréstimo deve funcionar; segundo empréstimo ativo do mesmo livro deve falhar.
5. Devolução deve mover o registro dos ativos ao histórico; segunda devolução deve falhar.
6. Duas sessões devem receber mensagens e atualizações de conectados.
7. Reiniciar deve preservar dados JSON e encerrar sessões autenticadas.
8. Logout e exclusão da conta devem impedir o uso da sessão removida.

## Publicação no GitHub

O `.gitignore` exclui ambientes virtuais, caches, arquivos `.env` e os JSON locais. Ele não remove arquivos já rastreados em um repositório anterior. Revise o conteúdo antes do commit.

### 1. Criar o repositório remoto

Na sua conta do GitHub, crie um repositório chamado, por exemplo, `Projeto_OO`, com a visibilidade desejada. Deixe desmarcada a criação de README, `.gitignore` e licença nessa etapa, para receber o histórico local sem um commit inicial concorrente.

### 2. Preparar o histórico local

Na raiz do projeto, substitua nome e e-mail:

```bash
git init
git config user.name "Seu Nome"
git config user.email "seu-email@example.com"
git add .
git status
git diff --cached --stat
```

Confira se os JSON de dados não aparecem nos arquivos preparados para envio. Depois:

```bash
git commit -m "Adiciona sistema de biblioteca e documentação inicial"
git branch -M main
```

### 3. Conectar e enviar

Substitua `SEU_USUARIO` e o nome do repositório pelos seus:

```bash
git remote add origin https://github.com/SEU_USUARIO/Projeto_OO.git
git remote -v
git push -u origin main
```

Se já existir `origin`, confira seu endereço e use `git remote set-url origin NOVA_URL` somente se precisar corrigir o destino.

Por HTTPS, use um gerenciador de credenciais ou um token de acesso pessoal quando solicitado. A senha da conta GitHub não é aceita para autenticação Git. Não coloque tokens no código nem na URL do remoto. Veja a [documentação de autenticação por HTTPS](https://docs.github.com/en/get-started/git-basics/about-remote-repositories#cloning-with-https-urls).

Procedimento baseado no [guia oficial de publicação de código local](https://docs.github.com/en/migrations/importing-source-code/using-the-command-line-to-import-source-code/adding-locally-hosted-code-to-github).

### 4. Próximas alterações

```bash
git add .
git diff --cached --stat
git commit -m "Descreve a alteração realizada"
git push
```

Publicar no GitHub compartilha o código. Para disponibilizar a aplicação funcionando na internet, também será necessário implantar o backend Python e o Socket.IO e resolver as pendências documentadas.

## Contribuições

Descreva o problema ou melhoria, desenvolva em uma branch e abra um pull request explicando as alterações e verificações realizadas. Use dados fictícios nos exemplos.

Próxima etapa: definir e implementar a aplicação de grafos sobre esta base. Melhorias de segurança e arquitetura podem ser feitas conforme a necessidade do trabalho.

## Licença e créditos

Não há arquivo de licença no projeto. Os responsáveis devem definir uma licença antes de declarar permissões de uso e redistribuição.

O README original identifica a base como **BMVC**. Autoria individual, instituição e licença dessa base não estão especificadas nos arquivos consultados; os responsáveis devem completar esses créditos com informações verificadas.
