import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { API_BASE } from '../../core/api.config';

export interface OrdemServico {
  id: number;
  cliente: string;
  status: string;
  placa?: string;
  veiculo?: string;
  servico?: string;
  data?: string;
}

@Injectable({ providedIn: 'root' })
export class OsService {
  constructor(private http: HttpClient) {}

  getOrdens(): Observable<OrdemServico[]> {
    return this.http.get<OrdemServico[]>(`${API_BASE}/orders`);
  }

  criarOrdem(payload: Partial<OrdemServico>): Observable<OrdemServico> {
    return this.http.post<OrdemServico>(`${API_BASE}/orders`, payload);
  }
}
