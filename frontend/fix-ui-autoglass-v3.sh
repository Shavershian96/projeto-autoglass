#!/usr/bin/env bash
set -euo pipefail

# Verificações básicas
if [[ ! -f "angular.json" ]]; then
  echo "ERRO: rode este script na RAIZ do projeto (onde existe angular.json)."
  exit 1
fi

# 1) Detectar versão major do Angular
ANG_MAJOR=$(node -e "try{const p=require('./package.json');const v=p.dependencies['@angular/core']||p.devDependencies['@angular/core'];console.log((v||'').match(/\d+/)?.[0]||'');}catch(e){console.log('');}")
if [[ -z "$ANG_MAJOR" ]]; then echo "Não consegui detectar a versão do Angular."; exit 1; fi
echo "Angular major detectado: $ANG_MAJOR"

# 2) Instalar Material/CDK/Animations compatíveis
echo "Instalando @angular/material/@angular/cdk/@angular/animations @$ANG_MAJOR.x ..."
npm i @angular/material@"$ANG_MAJOR" @angular/cdk@"$ANG_MAJOR" @angular/animations@"$ANG_MAJOR"

# 3) Injetar tema prebuilt no angular.json (se ainda não tiver)
if ! grep -q "prebuilt-themes/indigo-pink.css" angular.json; then
  sed -i '0,/"styles":[[:space:]]*\[/s//"styles": [\n              "node_modules\/@angular\/material\/prebuilt-themes\/indigo-pink.css",/' angular.json
fi

# 4) Standalone: garantir provideAnimations no main.ts
MAIN_TS="src/main.ts"
if [[ -f "$MAIN_TS" ]]; then
  if ! grep -q "provideAnimations" "$MAIN_TS"; then
    sed -i "1 i import { provideAnimations } from '@angular/platform-browser/animations';" "$MAIN_TS"
    # insere no bootstrapApplication
    sed -i "s/bootstrapApplication(.*{*/&\n    providers: [provideAnimations()],/" "$MAIN_TS"
    # caso providers já exista, evita duplicar
    sed -i "0,/providers: \[/s//providers: [provideAnimations(), /" "$MAIN_TS" || true
  fi
fi

# 5) Modelo OrdemServico
mkdir -p src/app/shared/models
cat > src/app/shared/models/ordem-servico.model.ts <<'TS'
export interface OrdemServico {
  id?: number;
  cliente: string;
  veiculo: string;
  servico: string;
  status: 'ABERTO' | 'EM_ANDAMENTO' | 'CONCLUIDO';
}
TS

# 6) Componente standalone OsList
OS_DIR="src/app/features/os"
mkdir -p "$OS_DIR"

cat > "$OS_DIR/os-list.component.ts" <<'TS'
import { Component, OnInit, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormBuilder, ReactiveFormsModule } from '@angular/forms';
import { MatToolbarModule } from '@angular/material/toolbar';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { MatButtonModule } from '@angular/material/button';
import { MatTableDataSource, MatTableModule } from '@angular/material/table';
import { MatPaginator, MatPaginatorModule } from '@angular/material/paginator';
import { OrdemServico } from '../../shared/models/ordem-servico.model';

@Component({
  selector: 'app-os-list',
  standalone: true,
  imports: [
    CommonModule, ReactiveFormsModule,
    MatToolbarModule, MatCardModule, MatFormFieldModule, MatInputModule,
    MatSelectModule, MatButtonModule, MatTableModule, MatPaginatorModule
  ],
  templateUrl: './os-list.component.html',
  styleUrls: ['./os-list.component.scss']
})
export class OsListComponent implements OnInit {
  displayedColumns = ['id', 'cliente', 'veiculo', 'servico', 'status'];
  dataSource = new MatTableDataSource<OrdemServico>([]);
  form = this.fb.group({
    cliente: [''], veiculo: [''], servico: [''],
    status: ['ABERTO' as OrdemServico['status']],
  });
  @ViewChild(MatPaginator) paginator!: MatPaginator;
  constructor(private fb: FormBuilder) {}
  ngOnInit(): void { this.dataSource.data = []; }
  ngAfterViewInit(): void { this.dataSource.paginator = this.paginator; }
  applyFilter(ev: Event) {
    const value = (ev.target as HTMLInputElement).value?.trim().toLowerCase();
    this.dataSource.filter = value;
  }
  salvar() {
    const nova = this.form.getRawValue() as OrdemServico;
    const nextId = (this.dataSource.data.at(-1)?.id ?? 0) + 1;
    this.dataSource.data = [...this.dataSource.data, { id: nextId, ...nova }];
  }
}
TS

cat > "$OS_DIR/os-list.component.html" <<'HTML'
<mat-toolbar color="primary" class="toolbar">
  <span>Autoglass OS</span>
  <span class="spacer"></span>
  <button mat-button>Usuário</button>
</mat-toolbar>

<div class="page">
  <mat-card>
    <mat-card-title>Criar Nova OS</mat-card-title>
    <mat-card-content>
      <form [formGroup]="form" class="form-grid">
        <mat-form-field appearance="fill"><mat-label>Cliente*</mat-label>
          <input matInput formControlName="cliente" />
        </mat-form-field>
        <mat-form-field appearance="fill"><mat-label>Veículo</mat-label>
          <input matInput formControlName="veiculo" />
        </mat-form-field>
        <mat-form-field appearance="fill"><mat-label>Serviço</mat-label>
          <input matInput formControlName="servico" />
        </mat-form-field>
        <mat-form-field appearance="fill"><mat-label>Status*</mat-label>
          <mat-select formControlName="status">
            <mat-option value="ABERTO">Aberto</mat-option>
            <mat-option value="EM_ANDAMENTO">Em andamento</mat-option>
            <mat-option value="CONCLUIDO">Concluído</mat-option>
          </mat-select>
        </mat-form-field>
        <div class="actions">
          <button mat-stroked-button type="button" (click)="form.reset({status:'ABERTO'})">Limpar</button>
          <button mat-flat-button color="primary" type="button" (click)="salvar()">Salvar</button>
        </div>
      </form>
    </mat-card-content>
  </mat-card>

  <mat-card>
    <mat-card-title>Gestão de Ordens de Serviço</mat-card-title>
    <mat-card-subtitle>API: http://localhost:8080</mat-subtitle>
    <mat-card-content>
      <div class="search-row">
        <mat-form-field appearance="fill" class="search-field">
          <mat-label>Buscar</mat-label>
          <input matInput (keyup)="applyFilter($event)" placeholder="Filtrar por cliente, veículo, serviço…" />
        </mat-form-field>
      </div>

      <div class="table-wrap">
        <table mat-table [dataSource]="dataSource" class="mat-elevation-z1">
          <ng-container matColumnDef="id">
            <th mat-header-cell *matHeaderCellDef>#</th>
            <td mat-cell *matCellDef="let row">{{ row.id }}</td>
          </ng-container>
          <ng-container matColumnDef="cliente">
            <th mat-header-cell *matHeaderCellDef>Cliente</th>
            <td mat-cell *matCellDef="let row">{{ row.cliente }}</td>
          </ng-container>
          <ng-container matColumnDef="veiculo">
            <th mat-header-cell *matHeaderCellDef>Veículo</th>
            <td mat-cell *matCellDef="let row">{{ row.veiculo }}</td>
          </ng-container>
          <ng-container matColumnDef="servico">
            <th mat-header-cell *matHeaderCellDef>Serviço</th>
            <td mat-cell *matCellDef="let row">{{ row.servico }}</td>
          </ng-container>
          <ng-container matColumnDef="status">
            <th mat-header-cell *matHeaderCellDef>Status</th>
            <td mat-cell *matCellDef="let row">{{ row.status }}</td>
          </ng-container>
          <tr mat-header-row *matHeaderRowDef="displayedColumns"></tr>
          <tr mat-row *matRowDef="let row; columns: displayedColumns;"></tr>
        </table>
        <mat-paginator [pageSize]="10" [pageSizeOptions]="[5,10,25]" showFirstLastButtons></mat-paginator>
      </div>
    </mat-card-content>
  </mat-card>
</div>
HTML

cat > "$OS_DIR/os-list.component.scss" <<'SCSS'
.page { max-width: 1200px; margin: 16px auto; padding: 0 16px; }
.toolbar .spacer { flex: 1 1 auto; }
.form-grid { display: grid; grid-template-columns: 1fr 1fr 1fr 240px; gap: 16px; align-items: start; }
.form-grid .actions { grid-column: 1 / -1; display: flex; gap: 12px; justify-content: flex-end; margin-top: 4px; }
.search-row { margin: 8px 0 16px; }
.search-field { width: 100%; }
.table-wrap { overflow: auto; }
@media (max-width: 1024px) { .form-grid { grid-template-columns: 1fr 1fr; } }
@media (max-width: 600px)  { .form-grid { grid-template-columns: 1fr; } .actions { justify-content: stretch; } .actions > * { width: 100%; } }
SCSS

# 7) Ligar o OsList ao AppComponent (standalone)
APP_COMP_TS="src/app/app.component.ts"
APP_COMP_HTML="src/app/app.component.html"

if [[ -f "$APP_COMP_TS" ]]; then
  if ! grep -q "OsListComponent" "$APP_COMP_TS"; then
    sed -i "1 i import { OsListComponent } from './features/os/os-list.component';" "$APP_COMP_TS"
    # Se já existir 'imports: [...]', injeta; se não, cria
    if grep -q "imports:\s*\[" "$APP_COMP_TS"; then
      sed -i "0,/imports:\s*\[/s//imports: [OsListComponent, /" "$APP_COMP_TS"
    else
      sed -i "0,/@Component\({/s//@Component({\n  imports: [OsListComponent],/" "$APP_COMP_TS"
    fi
  fi
fi

# Garante que o template inclua o seletor
if [[ -f "$APP_COMP_HTML" ]]; then
  if ! grep -q "<app-os-list" "$APP_COMP_HTML"; then
    echo "<app-os-list></app-os-list>" > "$APP_COMP_HTML"
  fi
fi

echo "Tudo pronto. Rode:  ng serve --open"
