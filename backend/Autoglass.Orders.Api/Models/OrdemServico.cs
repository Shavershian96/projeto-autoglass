namespace Autoglass.Orders.Api.Models
{
    public class OrdemServico
    {
        public int Id { get; set; }
        public string Cliente { get; set; } = string.Empty;
        public string Veiculo { get; set; } = string.Empty;
        public string Servico { get; set; } = string.Empty;
        public string Status { get; set; } = "Aberto";
        public DateTime DataCriacao { get; set; } = DateTime.UtcNow;
    }
}
