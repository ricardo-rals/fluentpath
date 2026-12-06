# FluentPath

Área do aluno de uma escola de idiomas, feita em Flutter para a disciplina de Programação Móvel do IFBA.

- **Avaliação I:** o app Flutter, com os dados em arquivos JSON.
- **Avaliação II (esta versão):** os JSON foram substituídos **totalmente** por web services em Python (Flask). Cada serviço roda no seu próprio container Docker, e o banco MySQL roda em outro container.

O tema continua o mesmo: uma escola de inglês com planos, dicas grátis, pedido de contato e uma área do aluno para agendar e confirmar aulas.

## Estrutura

```text
fluentpath/
  app/                      app Flutter (front-end)
  servicos/                 back-end
    .env                    servidor, nome, usuário e senhas do banco
    docker-compose.yml      sobe os 6 containers (e o seed, sob demanda)
    dockerfiles/python/     imagem base dos serviços (Python + Flask + driver MySQL)
    fluentpath.sql          tabelas e carga inicial do banco (usado também pelo seed)
    dicas/dicas.py          serviço de dicas (com paginação)
    planos/planos.py        serviço de planos
    aulas/aulas.py          serviço de aulas do aluno
    contatos/contatos.py    serviço de pedidos de contato
    usuarios/usuarios.py    serviço de login
```

## Arquitetura do back-end

Cada serviço tem um container próprio, e todos usam o mesmo banco MySQL, que roda em outro container:

| Container | Porta no PC | O que faz |
| --- | --- | --- |
| `dicas` | 6001 | Lista as dicas em páginas (lazy-loading) |
| `planos` | 6002 | Lista os planos da escola |
| `aulas` | 6003 | Lista, agenda, confirma e cancela as aulas do aluno |
| `contatos` | 6004 | Grava os pedidos de contato do "Quero ser aluno" |
| `usuarios` | 6005 | Faz o login do aluno |
| `banco` | 6006 | MySQL 8.4 com o banco `fluentpath` |


### Endpoints

| Serviço | Método e rota | Corpo | Resposta |
| --- | --- | --- | --- |
| dicas | `GET /<ultima_dica>/<tamanho_pagina>` | | dicas com `id > ultima_dica`, no máximo `tamanho_pagina` |
| planos | `GET /` | | lista de planos |
| aulas | `GET /<usuario>` | | aulas do aluno, por data, sem as canceladas |
| aulas | `POST /<usuario>` | `{"titulo", "data"}` | aula criada (201) |
| aulas | `PUT /<usuario>/<id>/confirmar` | | confirma a presença |
| aulas | `PUT /<usuario>/<id>/cancelar` | | cancela a aula (só muda o status) |
| contatos | `POST /` | `{"nome", "email", "telefone", "plano", "mensagem"}` | 201 |
| usuarios | `POST /login` | `{"login", "senha"}` | `{"login", "nome", "plano"}` com 200, ou 401 |

Todo serviço também responde `GET /info`, com a descrição e a versão.

Os dados de conexão (servidor, banco, usuário e senha) ficam em `servicos/.env`, não no código. O `docker-compose.yml` lê esse arquivo e repassa aos serviços só o necessário para conectar, e eles leem os valores com `os.environ`. Os serviços entram com um usuário próprio (`fluentpath`), que só tem acesso ao banco `fluentpath`. A senha do `root` fica só no container do MySQL.

O `.env` está no repositório de propósito, porque sem ele o `docker compose up` não sobe. As senhas são só de desenvolvimento local. Se mudar o usuário ou as senhas, recrie o banco com `docker compose down -v && docker compose up -d`.

As consultas SQL usam parâmetros (`%s`), sem montar texto com os dados recebidos, para evitar SQL injection. A senha do aluno fica no banco como hash SHA-256. Cancelar uma aula não apaga nada: o status dela vira `cancelada` e ela some da lista do aluno, mas continua no banco.

### Lazy-loading

A tela de dicas não pede tudo de uma vez:

1. Ela pede 4 dicas: `GET /0/4`.
2. Quando o fim da lista aparece na tela, ela pede as 4 seguintes a partir do id da última dica que já tem: `GET /4/4`, depois `GET /8/4`, e assim por diante.
3. Enquanto uma página carrega, aparece um indicador de progresso no fim da lista.
4. Quando chega uma página com menos de 4 dicas, a lista acabou.

Puxar a lista para baixo recarrega tudo do começo. O banco começa com 20 dicas.

## Como rodar

### Pré-requisitos

- Docker Desktop
- Flutter 3.x
- Um emulador Android

### 1. Subir o back-end

```bash
cd servicos
docker compose up -d --build
docker compose ps        # os 6 containers devem aparecer como "Up"
```

Na primeira vez, o MySQL leva uns 20 segundos para criar o banco a partir do `fluentpath.sql`. Para testar se já está pronto, abra <http://localhost:6002/> no navegador: ele deve mostrar os planos.

Para voltar o banco à carga inicial (seed), com os containers no ar:

```bash
docker compose run --rm seed
```

O `seed` apaga as tabelas e roda de novo o `fluentpath.sql`. Ele não sobe junto com o `docker compose up`: só roda quando é chamado. Os serviços continuam no ar.

Para apagar tudo, inclusive o volume do MySQL:

```bash
docker compose down -v
docker compose up -d
```

### 2. Rodar o app

```bash
cd app
flutter pub get
flutter run
```

O app acessa os serviços em `http://10.0.2.2`, que é o endereço do PC visto de dentro do emulador Android. Para rodar num celular de verdade, passe o IP do PC na rede:

```bash
flutter run --dart-define=URL_SERVICOS=http://192.168.0.10
```

### Login de demonstração

| Usuário | Senha |
| --- | --- |
| `aluno` | `1234` |

### Testes

```bash
cd app
flutter test
```

Os testes usam um back-end falso em memória (`test/backend_falso.dart`), então rodam sem Docker.

## O que mudou da Avaliação I para a II

| Antes (Avaliação I) | Agora (Avaliação II) |
| --- | --- |
| `assets/data/dicas.json` | Serviço `dicas` com paginação. Os arquivos JSON foram removidos do app. |
| `assets/data/planos.json` | Serviço `planos` |
| `assets/data/aulas.json` + `shared_preferences` | Serviço `aulas`. As aulas ficam no MySQL, por aluno. |
| Login fixo no código | Serviço `usuarios`, que confere o usuário e a senha no banco |
| Contato guardado só na memória | Serviço `contatos`, que grava no banco |
| Lista de dicas carregada inteira | Lazy-loading com páginas de 4 |

No app, as telas continuam pedindo os dados ao `ServicoDados` (`app/lib/data/servico_dados.dart`). Agora ele faz as requisições HTTP aos serviços, em vez de ler os JSON. Se um serviço estiver fora do ar, a tela mostra um aviso de erro em vez de travar.
