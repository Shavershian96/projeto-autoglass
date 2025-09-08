bash -euxo pipefail -c '
# === Localiza repo e frontend ===
REPO_ROOT="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
cd "$REPO_ROOT"

# encontra angular.json (até 3 níveis)
ANGULAR_JSON="$(find "$REPO_ROOT" -maxdepth 3 -type f -name angular.json | head -n1 || true)"
if [ -z "$ANGULAR_JSON" ]; then
  echo "Não achei angular.json no repo. Rode dentro do projeto." >&2; exit 1
fi
FRONTEND_DIR="$(dirname "$ANGULAR_JSON")"
cd "$FRONTEND_DIR"

echo "📁 FRONTEND_DIR: $FRONTEND_DIR"

# === Branch de trabalho ===
CURRENT_BRANCH="$(git rev-parse --abbrev-ref HEAD || echo main)"
TARGET_BRANCH="feat/ui-material-tailwind"
if [ "$CURRENT_BRANCH" != "$TARGET_BRANCH" ]; then
  git switch -c "$TARGET_BRANCH" || git switch "$TARGET_BRANCH" || true
fi

# === Remove defaultProject (Angular 18+) ===
if grep -q "\"defaultProject\"" angular.json; then
  cp angular.json angular.json.bak
  sed -i.bak -E '\''/\s*"defaultProject"\s*:\s*".*"\s*,?\s*$/d'\'' angular.json
  echo "✔ Removido defaultProject do angular.json"
fi

# === Dependências ===
if [ -f package-lock.json ] || [ -f npm-shrinkwrap.json ]; then npm ci || npm i; else npm i; fi

# ng add material (silencioso quando já existe)
npx -y ng add @angular/material --skip-confirmation || true

# Tailwind setup
npm i -D tailwindcss postcss autoprefixer || true
[ -f tailwind.config.js ] || npx tailwindcss init -p

# tailwind.config.js básico
cat > tailwind.config.js << "EOF"
module.exports = {
  content: ["./src/**/*.{html,ts}"],
  theme: { extend: {} },
  plugins: [],
};
EOF

# styles: usa .scss se existir, senão .css
STYLES_SCSS="src/styles.scss"
STYLES_CSS="src/styles.css"
STYLES_FILE=""
if [ -f "$STYLES_SCSS" ]; then
  STYLES_FILE="$STYLES_SCSS"
elif [ -f "$STYLES_CSS" ]; then
  STYLES_FILE="$STYLES_CSS"
else
  # cria styles.scss e tenta apontar no angular.json (opcional)
  mkdir -p src
  STYLES_FILE="$STYLES_SCSS"
  touch "$STYLES_FILE"
fi

# injeta Tailwind (se não houver)
if ! grep -q "@tailwind base;" "$STYLES_FILE"; then
  sed -i.bak "1i @tailwind base;\n@tailwind components;\n@tailwind utilities;\n" "$STYLES_FILE"
fi

# === Tema Material ===
mkdir -p src/theme

cat > src/theme/_palette.scss << "EOF"
@use "@angular/material" as mat;

/* Paletas próximas à identidade Autoglass (ajuste depois se quiser HEX exatos) */
$primary: mat.define-palette(mat.$red-palette, 700);
$accent:  mat.define-palette(mat.$amber-palette, 600);
$warn:    mat.define-palette(mat.$red-palette, 800);

$autoglass-palette: (
  primary: $primary,
  accent:  $accent,
  warn:    $warn,
);
EOF

cat > src/theme/_theme.scss << "EOF"
@use "@angular/material" as mat;
@use "src/theme/palette" as palette;

/* Tipografia base */
$typography: mat.define-typography-config((
  fontFamily: "Inter, Roboto, \"Helvetica Neue\", Arial, sans-serif",
  headlineMedium: (font-size: 28px, font-weight: 700, line-height: 1.25),
  titleLarge: (font-size: 22px, font-weight: 700),
  bodyLarge: (font-size: 16px, line-height: 1.6),
));

$light-theme: mat.define-light-theme((
  color: palette.$autoglass-palette,
  typography: $typography
));

$dark-theme: mat.define-dark-theme((
  color: palette.$autoglass-palette,
  typography: $typography
));

@include mat.core();
@include mat.all-component-themes($light-theme);

/* Ativa dark mode quando ancestral tem .dark */
.dark {
  @include mat.all-component-colors($dark-theme);
}

/* Helpers */
.container { max-width: 80rem; margin-inline: auto; padding-inline: 1rem; }
.card { border-radius: 1rem; background: #fff; padding: 1.25rem; box-shadow: 0 6px 16px rgba(0,0,0,.08); }
EOF

# importa tema no styles
if ! grep -q "src/theme/_theme" "$STYLES_FILE" && ! grep -q "src/theme/theme" "$STYLES_FILE"; then
  printf "\n@use \"src/theme/_theme\" as *;\n" >> "$STYLES_FILE"
fi

# === Feature OS (organiza) ===
mkdir -p src/app/features/os

# mover html do form para a pasta correta (se existir perdido)
if [ -f src/app/os-form.component.html ]; then
  git mv src/app/os-form.component.html src/app/features/os/os-form.component.html || mv src/app/os-form.component.html src/app/features/os/os-form.component.html
fi

# remover placeholder "novo" se vazio
if [ -d src/app/features/os/novo ]; then
  rmdir src/app/features/os/novo 2>/dev/null || true
fi

# cria lista (se não existir)
if [ ! -f src/app/features/os/os-list.component.ts ]; then
cat > src/app/features/os/os-list.component.ts << "EOF"
import { Component, computed, signal } from "@angular/core";
import { CommonModule } from "@angular/common";
import { MatTableModule } from "@angular/material/table";
import { MatPaginatorModule, PageEvent } from "@angular/material/paginator";
import { MatFormFieldModule } from "@angular/material/form-field";
import { MatInputModule } from "@angular/material/input";

type OS = { id:number; cliente:string; placa:string; status:string; data:string };

@Component({
  standalone:true,
  selector:"app-os-list",
  imports:[CommonModule, MatTableModule, MatPaginatorModule, MatFormFieldModule, MatInputModule],
  template: `
  <section class="card">
    <div class="flex flex-col sm:flex-row gap-3 mb-4">
      <mat-form-field appearance="outline" class="w-full sm:w-80">
        <mat-label>Buscar</mat-label>
        <input matInput (input)="onFilter($event)" placeholder="cliente, placa, status..." />
      </mat-form-field>
    </div>

    <div class="overflow-auto">
      <table mat-table [dataSource]="paged()" class="min-w-[720px]">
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
  cols = ["id","cliente","placa","status","data"];
  raw = signal<OS[]>([
    {id:101,cliente:"João",placa:"ABC-1234",status:"Em análise",data:"2025-09-01"},
    {id:102,cliente:"Maria",placa:"XYZ-9876",status:"Aprovada",data:"2025-09-02"},
  ]);
  q = signal(""); pageIndex = signal(0); pageSize = signal(10);

  filtered = computed(()=> {
    const k = this.q().toLowerCase().trim();
    if(!k) return this.raw();
    return this.raw().filter(r =>
      [r.cliente,r.placa,r.status,r.data].some(v => v.toLowerCase().includes(k))
    );
  });
  paged = computed(()=> {
    const start = this.pageIndex()*this.pageSize();
    return this.filtered().slice(start, start + this.pageSize());
  });

  onFilter(e:Event){ this.q((e.target as HTMLInputElement).value); this.pageIndex(0); }
  onPage(ev:PageEvent){ this.pageIndex(ev.pageIndex); this.pageSize(ev.pageSize); }

  badgeClass(status:string){
    return [
      "bg-gray-100","text-gray-800",
      status==="Aprovada" && "bg-green-100 text-green-800",
      status==="Em análise" && "bg-amber-100 text-amber-800",
      status==="Reprovada" && "bg-red-100 text-red-800",
    ].filter(Boolean).join(" ");
  }
}
EOF
fi

# cria form TS (se não existir)
if [ ! -f src/app/features/os/os-form.component.ts ]; then
cat > src/app/features/os/os-form.component.ts << "EOF"
import { Component } from "@angular/core";
import { ReactiveFormsModule, FormBuilder, Validators } from "@angular/forms";
import { MatFormFieldModule } from "@angular/material/form-field";
import { MatInputModule } from "@angular/material/input";
import { MatButtonModule } from "@angular/material/button";

@Component({
  standalone:true,
  selector:"app-os-form",
  imports:[ReactiveFormsModule, MatFormFieldModule, MatInputModule, MatButtonModule],
  template: `
  <form [formGroup]="form" class="card grid gap-4 md:grid-cols-2">
    <mat-form-field appearance="outline">
      <mat-label>Cliente</mat-label>
      <input matInput formControlName="cliente">
      <mat-error *ngIf="form.get(\'cliente\')?.hasError(\'required\')">
        Campo obrigatório
      </mat-error>
    </mat-form-field>

    <mat-form-field appearance="outline">
      <mat-label>Placa</mat-label>
      <input matInput formControlName="placa" placeholder="AAA-0A00">
    </mat-form-field>

    <mat-form-field class="md:col-span-2" appearance="outline">
      <mat-label>Descrição</mat-label>
      <textarea matInput rows="3" formControlName="descricao"></textarea>
    </mat-form-field>

    <div class="md:col-span-2 flex gap-3 justify-end">
      <button mat-stroked-button type="button">Cancelar</button>
      <button mat-flat-button color="primary" [disabled]="form.invalid">Salvar</button>
    </div>
  </form>
  `
})
export class OsFormComponent {
  constructor(private fb:FormBuilder){}
  form = this.fb.group({
    cliente:["", Validators.required],
    placa:[""],
    descricao:[""]
  });
}
EOF
fi

# === App component (layout base) ===
mkdir -p src/app

# HTML
cat > src/app/app.component.html << "EOF"
<mat-sidenav-container class="h-screen">
  <mat-sidenav mode="side" opened class="w-64">
    <div class="p-4 text-sm">
      <div class="font-bold mb-3">Menu</div>
      <a mat-list-item routerLink="/os" class="block py-2">Ordens de Serviço</a>
      <a mat-list-item routerLink="/clientes" class="block py-2">Clientes</a>
      <a mat-list-item routerLink="/estoque" class="block py-2">Estoque</a>
    </div>
  </mat-sidenav>

  <mat-sidenav-content>
    <mat-toolbar color="primary" class="!sticky top-0 z-50">
      <span class="font-semibold">Autoglass OS</span>
      <span class="flex-1"></span>
      <button mat-button>Usuário</button>
    </mat-toolbar>

    <main class="container my-6">
      <app-os-list></app-os-list>
    </main>
  </mat-sidenav-content>
</mat-sidenav-container>
EOF

# TS (standalone + imports)
cat > src/app/app.component.ts << "EOF"
import { Component } from "@angular/core";
import { RouterModule } from "@angular/router";
import { MatToolbarModule } from "@angular/material/toolbar";
import { MatSidenavModule } from "@angular/material/sidenav";
import { MatListModule } from "@angular/material/list";
import { MatButtonModule } from "@angular/material/button";
import { OsListComponent } from "./features/os/os-list.component";

@Component({
  selector: "app-root",
  standalone: true,
  imports: [
    RouterModule,
    MatToolbarModule, MatSidenavModule, MatListModule, MatButtonModule,
    OsListComponent
  ],
  templateUrl: "./app.component.html",
  styleUrls: ["./app.component.css"]
})
export class AppComponent {}
EOF

# cria CSS vazio se faltar
[ -f src/app/app.component.css ] || touch src/app/app.component.css

# === Git: commit & push ===
git add .
git commit -m "chore(ui): material+tailwind setup, tema, layout base, feature OS organizada" || true
git push -u origin "$TARGET_BRANCH"

echo "✅ Finalizado. Branch: $TARGET_BRANCH pushada."
echo "Agora rode:  npx ng serve --host 0.0.0.0 --proxy-config proxy.conf.json  (se usar proxy)"
)
