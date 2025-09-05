import { Component, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { OsService, OrdemServico } from './os.service';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [CommonModule, FormsModule],
  template: `
  <div class="container">
    <div class="card">
      <h1>Gestão de Ordens de Serviço (Autoglass)</h1>
      <p>Cadastre novas OS e atualize o status em tempo real.</p>
    </div>

    <div class="card">
      <h2>Nova OS</h2>
      <div class="form-row">
        <input [(ngModel)]="cliente" placeholder="Cliente" />
        <input [(ngModel)]="veiculo" placeholder="Veículo (ex.: Onix 2020)" />
        <input [(ngModel)]="servico" placeholder="Serviço (ex.: Troca de para-brisa)" />
      </div>
      <br />
      <button class="primary" (click)="criar()">Cadastrar OS</button>
    </div>

    <div class="card">
      <h2>Ordens de Serviço</h2>
      <table>
        <thead>
          <tr>
            <th>#</th><th>Cliente</th><th>Veículo</th><th>Serviço</th><th>Status</th><th>Ações</th>
          </tr>
        </thead>
        <tbody>
          <tr *ngFor="let o of lista()">
            <td>{{o.id}}</td>
            <td>{{o.cliente}}</td>
            <td>{{o.veiculo}}</td>
            <td>{{o.servico}}</td>
            <td><span class="badge status">{{o.status}}</span></td>
            <td>
              <select [(ngModel)]="o.status">
                <option value="Aberto">Aberto</option>
                <option value="Em andamento">Em andamento</option>
                <option value="Concluído">Concluído</option>
              </select>
              <button (click)="atualizarStatus(o)">Salvar</button>
            </td>
          </tr>
        </tbody>
      </table>
    </div>
  </div>
  `
})
export class AppComponent {
  cliente = '';
  veiculo = '';
  servico = '';
  lista = signal<OrdemServico[]>([]);

  constructor(private api: OsService) {
    this.recarregar();
  }

  recarregar() {
    this.api.listar().then(d => this.lista.set(d));
  }

  async criar() {
    if(!this.cliente || !this.veiculo || !this.servico) return;
    await this.api.criar({cliente: this.cliente, veiculo: this.veiculo, servico: this.servico});
    this.cliente = this.veiculo = this.servico = '';
    this.recarregar();
  }

  async atualizarStatus(o: OrdemServico) {
    await this.api.atualizarStatus(o.id, o.status);
    this.recarregar();
  }
}
