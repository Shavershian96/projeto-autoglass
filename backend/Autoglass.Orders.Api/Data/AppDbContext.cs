using Autoglass.Orders.Api.Models;
using Microsoft.EntityFrameworkCore;

namespace Autoglass.Orders.Api.Data
{
    public class AppDbContext : DbContext
    {
        public AppDbContext(DbContextOptions<AppDbContext> options) : base(options) { }

        public DbSet<OrdemServico> Ordens => Set<OrdemServico>();
    }
}
