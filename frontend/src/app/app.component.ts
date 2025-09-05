import { Component, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';

type OS = {
  id: number;
  cliente: string;
  veiculo: string;
  servico: string;
  status: string;
  dataCriacao: string;
};

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
  <!-- Topbar -->
  <header class="topbar">
    <div class="topbar-left">
      <span class="logo">Autoglass OS</span>
    </div>
    <div class="topbar-right">
      <small>API: <code>{{ apiBase }}</code></small>
    </div>
  </header>

  <div class="container">
    <!-- Header / Config API -->
    <div class="card">
      <h1>Gestão de Ordens de Serviço (Autoglass)</h1>
      <p>API: <code>{{ apiBase }}</code></p>
      <div class="row" style="margin-top:8px">
        <input #api placeholder="API Base URL (ex.: http://localhost:8080)" />
        <button (click)="salvarApi(api.value)">Salvar API</button>
        <button (click)="carregar()">Recarregar</button>
      </div>
      <p class="small">Dica: troque aqui para apontar para a API publicada (Render/Azure) durante a demo.</p>
    </div>

    <!-- Criar OS -->
    <div class="card">
      <h2>Criar Nova OS</h2>
      <form (ngSubmit)="criar()" #f="ngForm" class="row" style="flex-wrap:wrap; gap:10px">
        <input [(ngModel)]="nova.cliente" name="cliente" placeholder="Cliente" required />
        <input [(ngModel)]="nova.veiculo" name="veiculo" placeholder="Veículo" required />
        <input [(ngModel)]="nova.servico" name="servico" placeholder="Serviço" required />
        <button type="submit" [disabled]="f.invalid">Adicionar</button>
      </form>
    </div>

    <!-- Lista -->
    <div class="card">
      <h2>Ordens de Serviço</h2>
      <div *ngIf="loading()">Carregando...</div>
      <div *ngIf="erro()">Erro: {{ erro() }}</div>

      <table *ngIf="!loading() && !erro()">
        <thead>
          <tr>
            <th>#</th><th>Cliente</th><th>Veículo</th><th>Serviço</th><th>Status</th>
          </tr>
        </thead>
        <tbody>
          <tr *ngFor="let o of lista()">
            <td>{{ o.id }}</td>
            <td>{{ o.cliente }}</td>
            <td>{{ o.veiculo }}</td>
            <td>{{ o.servico }}</td>
            <td>
              <span
                class="badge"
                [ngClass]="{
                  'aberto': o.status==='Aberto',
                  'andamento': o.status==='Em andamento',
                  'concluido': o.status==='Concluído'
                }"
              >{{ o.status }}</span>
              <br />
              <select [(ngModel)]="o.status" (change)="atualizarStatus(o)" style="margin-top:6px">
                <option>Aberto</option>
                <option>Em andamento</option>
                <option>Concluído</option>
              </select>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
  `
})
export class AppComponent {
  apiBase = localStorage.getItem('API_BASE_URL') || 'http://localhost:8080';
  lista = signal<OS[]>([]);
  loading = signal<boolean>(false);
  erro = signal<string>('');
  nova: Partial<OS> = { cliente: '', veiculo: '', servico: '' };

  ngOnInit() { this.carregar(); }

  salvarApi(url: string) {
    if (!url) return;
    localStorage.setItem('API_BASE_URL', url);
    this.apiBase = url;
    this.carregar();
  }

  async carregar() {
    this.loading.set(true);
    this.erro.set('');
    try {
      const r = await fetch(`${this.apiBase}/api/os`);
      if (!r.ok) throw new Error(`HTTP ${r.status}`);
      const data: OS[] = await r.json();
      this.lista.set(data);
    } catch (e: any) {
      this.erro.set(e?.message || 'Falha ao carregar');
    } finally {
      this.loading.set(false);
    }
  }

  async criar() {
    if (!this.nova.cliente || !this.nova.veiculo || !this.nova.servico) return;
    try {
      const r = await fetch(`${this.apiBase}/api/os`, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          cliente: this.nova.cliente,
          veiculo: this.nova.veiculo,
          servico: this.nova.servico
        })
      });
      if (!r.ok) throw new Error(`HTTP ${r.status}`);
      this.nova = { cliente: '', veiculo: '', servico: '' };
      await this.carregar();
    } catch (e: any) {
      alert(`Erro ao criar OS: ${e?.message}`);
    }
  }

  async atualizarStatus(o: OS) {
    try {
      const r = await fetch(`${this.apiBase}/api/os/${o.id}/status`, {
        method: 'PUT',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ status: o.status })
      });
      if (!r.ok) throw new Error(`HTTP ${r.status}`);
      // opcionalmente recarregar para manter ordenação por data
      // await this.carregar();
    } catch (e: any) {
      alert(`Erro ao atualizar status: ${e?.message}`);
    }
  }
}

