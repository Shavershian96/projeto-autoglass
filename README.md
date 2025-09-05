# Autoglass - Mini Gestão de Ordens de Serviço (OS)

Projeto full-stack simples para demonstrar C#/.NET 8 + Angular + integração Delphi.

## Visão Geral
- **Backend**: .NET 8 Web API com EF Core. Conecta em **Postgres** via Docker Compose ou usa **InMemory** fallback.
- **Frontend**: Angular (standalone) com formulário de cadastro e listagem de OS.
- **Delphi**: Cliente console que consome `GET /api/os` e exemplo VCL (REST).

## Rodando com Docker (API + Postgres)
Requisitos: Docker + Docker Compose

```bash
cd backend/Autoglass.Orders.Api
# buildar a imagem da API
docker build -t autoglass-os-api .

# subir banco + API
cd ../../
docker compose up -d
```

A API ficará em `http://localhost:8080/swagger`.

## Rodando o Frontend (Angular)
Requisitos: Node.js LTS + npm + @angular/cli

```bash
cd frontend
npm install
npm start   # alias para: ng serve --host 0.0.0.0 --port 4200
```

Abra `http://localhost:4200`. O frontend aponta por padrão para `http://localhost:8080` (ajuste em `src/app/os.service.ts` se necessário).

## Rodando a API local sem Docker (InMemory para testes rápidos)
```bash
cd backend/Autoglass.Orders.Api
dotnet restore
dotnet run
```
Por padrão, porta `http://localhost:8080` (config em `Program.cs`).

## Delphi (Console)
Abra `delphi/DelphiConsoleClient.dpr` no Delphi, compile e execute. Ele chama `GET http://localhost:8080/api/os`.

## Diferenciais inclusos
- Swagger/OpenAPI em `http://localhost:8080/swagger`
- CORS liberado para `http://localhost:4200`
- Seed automático de dados de exemplo
- Dockerfile pronto para API
- Docker Compose com Postgres 16

---

## Estrutura
```
autoglass-os/
  backend/Autoglass.Orders.Api/        # .NET 8 Web API
  frontend/                             # Angular app (standalone)
  delphi/                               # Cliente Delphi
  sql/                                  # (opcional) scripts SQL de referência
```
