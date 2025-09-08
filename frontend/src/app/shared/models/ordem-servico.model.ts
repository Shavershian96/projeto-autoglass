export interface OrdemServico {
  id?: number;
  cliente: string;
  veiculo: string;
  servico: string;
  status: 'ABERTO' | 'EM_ANDAMENTO' | 'CONCLUIDO';
}
