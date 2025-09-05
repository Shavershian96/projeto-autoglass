using Autoglass.Orders.Api.Data;
using Autoglass.Orders.Api.Models;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace Autoglass.Orders.Api.Controllers
{
    [ApiController]
    [Route("api/[controller]")]
    public class OsController : ControllerBase
    {
        private readonly AppDbContext _db;
        public OsController(AppDbContext db) { _db = db; }

        [HttpGet]
        public async Task<ActionResult<IEnumerable<OrdemServico>>> GetAll()
        {
            var list = await _db.Ordens
                .OrderByDescending(o => o.DataCriacao)
                .ToListAsync();
            return Ok(list);
        }

        [HttpGet("{id:int}")]
        public async Task<ActionResult<OrdemServico>> GetById(int id)
        {
            var os = await _db.Ordens.FindAsync(id);
            return os is null ? NotFound() : Ok(os);
        }

        public class CreateOsDto
        {
            public string Cliente { get; set; } = string.Empty;
            public string Veiculo { get; set; } = string.Empty;
            public string Servico { get; set; } = string.Empty;
        }

        [HttpPost]
        public async Task<ActionResult<OrdemServico>> Create([FromBody] CreateOsDto dto)
        {
            var os = new OrdemServico
            {
                Cliente = dto.Cliente,
                Veiculo = dto.Veiculo,
                Servico = dto.Servico,
                Status = "Aberto",
                DataCriacao = DateTime.UtcNow
            };
            _db.Ordens.Add(os);
            await _db.SaveChangesAsync();
            return CreatedAtAction(nameof(GetById), new { id = os.Id }, os);
        }

        public class UpdateStatusDto
        {
            public string Status { get; set; } = string.Empty;
        }

        [HttpPut("{id:int}/status")]
        public async Task<ActionResult> UpdateStatus(int id, [FromBody] UpdateStatusDto dto)
        {
            var os = await _db.Ordens.FindAsync(id);
            if (os is null) return NotFound();

            os.Status = dto.Status;
            await _db.SaveChangesAsync();
            return NoContent();
        }
    }
}
