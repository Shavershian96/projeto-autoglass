using Autoglass.Orders.Api.Models;
using Autoglass.Orders.Api.Data;
using Microsoft.EntityFrameworkCore;

var builder = WebApplication.CreateBuilder(args);

// CORS origin from env
var corsOrigin = Environment.GetEnvironmentVariable("CORS_ORIGIN") ?? "http://localhost:4200";
builder.Services.AddCors(options =>
{
    options.AddPolicy("AllowLocal", policy =>
        policy.WithOrigins(corsOrigin)
              .AllowAnyHeader()
              .AllowAnyMethod()
              .AllowCredentials());
});

// Choose DB provider
var provider = Environment.GetEnvironmentVariable("DB_PROVIDER") ?? "inmemory";
if (provider.Equals("postgres", StringComparison.OrdinalIgnoreCase))
{
    var connStr = Environment.GetEnvironmentVariable("POSTGRES_CONNECTION_STRING") ??
                  "Host=localhost;Port=5432;Database=autoglass_os;Username=postgres;Password=postgres";
    builder.Services.AddDbContext<AppDbContext>(opt =>
        opt.UseNpgsql(connStr));
}
else
{
    builder.Services.AddDbContext<AppDbContext>(opt =>
        opt.UseInMemoryDatabase("AutoglassOS"));
}

builder.Services.AddControllers();
builder.Services.AddEndpointsApiExplorer();
builder.Services.AddSwaggerGen();

var app = builder.Build();

app.UseSwagger();
app.UseSwaggerUI();
app.UseCors("AllowLocal");

// >>> servir Angular (wwwroot)
app.UseDefaultFiles();   // procura index.html
app.UseStaticFiles();    // habilita arquivos do wwwroot

app.MapControllers();

// Ensure DB created + seed
using (var scope = app.Services.CreateScope())
{
    var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
    db.Database.EnsureCreated();

    if (!db.Ordens.Any())
    {
        db.Ordens.AddRange(new[] {
            new OrdemServico { Cliente = "João Silva", Veiculo = "Civic 2018", Servico = "Troca de para-brisa", Status = "Aberto" },
            new OrdemServico { Cliente = "Maria Souza", Veiculo = "Onix 2020", Servico = "Calibragem e alinhamento", Status = "Em andamento" },
            new OrdemServico { Cliente = "Carlos Mendes", Veiculo = "HB20 2019", Servico = "Troca de vidro lateral", Status = "Concluído" },
        });
        db.SaveChanges();
    }
}

app.MapGet("/health", () => Results.Ok(new { status = "ok" }));

// >>> fallback SPA (Angular)
app.MapFallbackToFile("index.html");

// roda ouvindo todas interfaces na 8080
app.Run("http://0.0.0.0:8080");
