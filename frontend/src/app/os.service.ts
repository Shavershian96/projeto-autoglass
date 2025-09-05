import { Injectable } from '@angular/core';

export interface OrdemServico {
  id: number;
  cliente: string;
  veiculo: string;
  servico: string;
  status: string;
  dataCriacao: string;
}

@Injectable({ providedIn: 'root' })
export class OsService {
  // Ajuste se necessário
  baseUrl = (localStorage.getItem('API_BASE_URL') || 'http://localhost:8080') + '/api/os';

  async listar(): Promise<OrdemServico[]> {
    const r = await fetch(this.baseUrl);
    return await r.json();
  }

  async criar(body: {cliente: string; veiculo: string; servico: string;}): Promise<OrdemServico> {
    const r = await fetch(this.baseUrl, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body)
    });
    return await r.json();
  }

  async atualizarStatus(id: number, status: string): Promise<void> {
    await fetch(`${this.baseUrl}/${id}/status`, {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ status })
    });
  }
}
