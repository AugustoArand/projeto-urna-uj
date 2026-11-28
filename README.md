# Urna Eletrônica

Projeto de urna eletrônica dividido em dois apps Ruby on Rails independentes:

```
projeto-urna-uj/
├── backend/    API JSON (Rails --api) · eleitores, candidatos, votos e apuração
├── frontend/   App Rails sem banco · HTML gerado com Nokogiri, consome a API
└── .github/workflows/deploy.yml   CI/CD: testes + deploy dos dois serviços no Railway
```

## Fluxo do eleitor

1. **Cadastro** (`/cadastro`): nome, CPF, título de eleitor, data de nascimento e senha.
   O backend valida o dígito verificador do CPF, título com 12 dígitos, idade mínima de 16 anos
   e não aceita CPF ou título repetidos. Depois do cadastro o eleitor já entra logado.
2. **Login** (`/entrar`): CPF e senha, para quem já tem cadastro.
3. **Urna** (`/urna`): visor e teclado como na urna real. Digite o número e use **CONFIRMA**,
   **CORRIGE** ou **BRANCO**. O teclado físico também funciona: dígitos, `Enter` confirma,
   `Backspace` corrige, `B` vota em branco. Um número que não existe vira voto nulo.
4. **FIM** (`/urna/fim`): o voto é registrado e o eleitor não pode votar de novo.
5. **Apuração** (`/resultados`): página pública com o total de votos por candidato.

### Sigilo do voto

A tabela `votos` não tem referência ao eleitor, nem timestamps, nem chave primária sequencial.
O eleitor só recebe a marcação `votou_em`. O registro do voto e essa marcação acontecem na
mesma transação, com lock na linha do eleitor, o que impede voto duplo em requisições simultâneas.

## Backend (API)

| Método | Rota               | Autenticação | Descrição                                     |
|--------|--------------------|--------------|-----------------------------------------------|
| POST   | `/api/eleitores`   | —            | Cadastro `{ eleitor: {...} }` → `{ token, eleitor }` |
| POST   | `/api/sessao`      | —            | Login `{ cpf, password }` → `{ token, eleitor }`  |
| GET    | `/api/eleitor`     | Bearer       | Dados do eleitor logado (inclui `votou`)      |
| GET    | `/api/candidatos`  | —            | Lista de candidatos                           |
| POST   | `/api/votos`       | Bearer       | `{ numero: "13" }` ou `{ branco: true }`. Responde 409 se o eleitor já votou |
| GET    | `/api/resultados`  | —            | Apuração                                      |
| GET    | `/up`              | —            | Healthcheck                                   |

O token vem de `generates_token_for` do Rails: é assinado com `SECRET_KEY_BASE` e expira em 2 horas.
As senhas são guardadas com `has_secure_password` (bcrypt). Os candidatos ficam em `db/seeds.rb`,
e o seed pode rodar várias vezes sem duplicar registros.

O banco é SQLite em desenvolvimento/teste e PostgreSQL em produção (`DATABASE_URL`).

## Frontend (Nokogiri)

Não há templates ERB. Cada página é uma classe em `frontend/app/pages/` que monta o HTML com
`Nokogiri::HTML5::Builder`:

- `BasePage`: layout (head, cabeçalho, mensagens, rodapé) e helpers de formulário com token CSRF.
- `InicioPage`, `CadastroPage`, `LoginPage`, `UrnaPage`, `FimPage`, `ResultadosPage`, `ErroPage`.

Os controllers chamam `renderizar(UmaPage, **dados)`. A comunicação com a API fica em
`app/services/backend_api.rb` (Net::HTTP), e o token do eleitor fica na sessão (cookie
criptografado). CSS e JS estáticos ficam em `frontend/public/` (`estilo.css` e `urna.js`).
Se o navegador estiver sem JavaScript, a urna mostra um formulário simples no lugar do teclado.

## Rodando localmente

Requisitos: Ruby 3.2 e Bundler.

```bash
# Terminal 1: API em http://localhost:3001
cd backend
bundle install
bin/rails db:prepare db:seed
bin/rails server -p 3001

# Terminal 2: frontend em http://localhost:3000
cd frontend
bundle install
bin/rails server -p 3000
```

O frontend usa `BACKEND_URL` (padrão: `http://localhost:3001`).

### Testes

```bash
(cd backend && bin/rails test)    # models, regras de votação e fluxo da API
(cd frontend && bin/rails test)   # páginas Nokogiri e fluxo com API simulada
```

## Deploy no Railway

Cada pasta tem seu `Dockerfile` e seu `railway.toml`. O backend roda `bin/predeploy`
(`db:prepare` + `db:seed`) antes de cada deploy, e os dois serviços usam `/up` como healthcheck.

### 1. Criar o projeto (uma vez)

1. No Railway, crie um projeto e adicione um banco **PostgreSQL**.
2. Crie dois serviços vazios (*+ New → Empty Service*) com os nomes `backend` e `frontend`.
3. Variáveis do serviço **backend**:
   ```
   DATABASE_URL=${{Postgres.DATABASE_URL}}
   SECRET_KEY_BASE=<saída de: cd backend && bin/rails secret>
   PORT=8080
   ```
4. Variáveis do serviço **frontend**:
   ```
   SECRET_KEY_BASE=<outro valor gerado com bin/rails secret>
   BACKEND_URL=http://${{backend.RAILWAY_PRIVATE_DOMAIN}}:${{backend.PORT}}
   ```
   O frontend fala com a API pela rede privada do Railway. Por isso a API não precisa de domínio
   público, e o Puma escuta em `[::]` quando roda no Railway (veja `config/puma.rb`).
5. Em *frontend → Settings → Networking*, gere um domínio público. É o endereço da urna.

### 2. Pipeline (GitHub Actions → Railway)

O workflow `.github/workflows/deploy.yml`:

- **Pull request**: roda só os testes do app que mudou (backend e/ou frontend).
- **Push na `main`**: roda os testes e, se passarem, publica com `railway up <pasta> --path-as-root --ci`.
  O backend sobe primeiro (migrations e seed) e o frontend depois. Se só um app mudou, só ele
  é testado e publicado. Também dá para disparar manualmente (*Run workflow*) para publicar os dois.

Configuração no GitHub (*Settings → Secrets and variables → Actions*):

| Tipo     | Nome                       | Valor                                                          |
|----------|----------------------------|----------------------------------------------------------------|
| Secret   | `RAILWAY_TOKEN`            | Token de projeto (*Railway → Project Settings → Tokens*, ambiente `production`) |
| Variable | `RAILWAY_BACKEND_SERVICE`  | Opcional, padrão `backend`                                     |
| Variable | `RAILWAY_FRONTEND_SERVICE` | Opcional, padrão `frontend`                                    |

Para exigir aprovação manual antes do deploy, adicione *required reviewers* no environment
`production` do GitHub.

> **Alternativa sem a CLI:** conecte o repositório direto em cada serviço do Railway, com
> *Root Directory* `/backend` e `/frontend` e config file `/backend/railway.toml` e
> `/frontend/railway.toml`. Ative **Wait for CI** para que o Railway só publique depois dos testes
> do GitHub. Nesse caso, apague os jobs `deploy-*` do workflow para não publicar duas vezes.
