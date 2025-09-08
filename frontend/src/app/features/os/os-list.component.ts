import { Component, computed, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { MatTableModule } from '@angular/material/table';
import { MatPaginatorModule, PageEvent } from '@angular/material/paginator';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';

type OS = { id: number; cliente: string; placa: string; status: string; data: string };

@Component({
  standalone: true,
  selector: 'app-os-list',
  imports: [CommonModule, MatTableModule, MatPaginatorModule, MatFormFieldModule, MatInputModule],
  template: `
  <section class="card">
    <div class="flex flex-col sm:flex-row gap-3 mb-4">
      <mat-form-field appearance="outline" class="w-full sm:w-80">
        <mat-label>Buscar</mat-label>
        <input matInput (input)="onFilter($event)" placeholder="cliente, placa, status..." />
      </mat-form-field>
    </div>

    <div class="overflow-auto">
      <table mat-table [dataSource]="paged()"
             class="min-w-[720px]">
        <ng-container matColumnDef="id">
          <th mat-header-cell *matHeaderCellDef>#</th>
          <td mat-cell *matCellDef="let r">{{r.id}}</td>
        </ng-container>

        <ng-container matColumnDef="cliente">
          <th mat-header-cell *matHeaderCellDef>Cliente</th>
          <td mat-cell *matCellDef="let r">{{r.cliente}}</td>
        </ng-container>

        <ng-container matColumnDef="placa">
          <th mat-header-cell *matHeaderCellDef>Placa</th>
          <td mat-cell *matCellDef="let r">{{r.placa}}</td>
        </ng-container>

        <ng-container matColumnDef="status">
          <th mat-header-cell *matHeaderCellDef>Status</th>
          <td mat-cell *matCellDef="let r">
            <span class="px-2 py-1 rounded text-xs"
                  [class]="badgeClass(r.status)">
              {{r.status}}
            </span>
          </td>
        </ng-container>

        <ng-container matColumnDef="data">
          <th mat-header-cell *matHeaderCellDef>Data</th>
          <td mat-cell *matCellDef="let r">{{r.data}}</td>
        </ng-container>

        <tr mat-header-row *matHeaderRowDef="cols"></tr>
        <tr mat-row *matRowDef="let row; columns: cols;"></tr>
      </table>
    </div>

    <mat-paginator [length]="filtered().length"
                   [pageIndex]="pageIndex()" [pageSize]="pageSize()"
                   [pageSizeOptions]="[5,10,25]" (page)="onPage($event)"/>
  </section>
  `,
})
export class OsListComponent {
  cols = ['id', 'cliente', 'placa', 'status', 'data'];
  raw = signal<OS[]>([
    { id: 101, 'cliente': 'João', 'placa': 'ABC-1234', 'status': 'Em análise', 'data': '2025-09-01' },
    { id: 102, 'cliente': 'Maria', 'placa': 'XYZ-9876', 'status': 'Aprovada', 'data': '2025-09-02' },
  ]);
  q = signal(''); pageIndex = signal(0); pageSize = signal(10);

  filtered = computed(() => {
    const k = this.q().toLowerCase().trim();
    if (!k) return this.raw();
    return this.raw().filter(r =>
      [r.cliente, r.placa, r.status, r.data].some(v => v.toLowerCase().includes(k))
    );
  });
  paged = computed(() => {
    const start = this.pageIndex() * this.pageSize();
    return this.filtered().slice(start, start + this.pageSize());
  });

  onFilter(e: Event) { this.q((e.target as HTMLInputElement).value); this.pageIndex(0); }
  onPage(ev: PageEvent) { this.pageIndex(ev.pageIndex); this.pageSize(ev.pageSize); }

  badgeClass(status: string) {
    return [
      'bg-gray-100', 'text-gray-800',
      status === 'Aprovada' && 'bg-green-100 text-green-800',
      status === 'Em análise' && 'bg-amber-100 text-amber-800',
      status === 'Reprovada' && 'bg-red-100 text-red-800',
    ].filter(Boolean).join(' ');
  }
}
