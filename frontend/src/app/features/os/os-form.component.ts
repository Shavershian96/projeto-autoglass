import { Component } from '@angular/core';
import { ReactiveFormsModule, FormBuilder, Validators } from '@angular/forms';
import { MatCardModule } from '@angular/material/card';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatSelectModule } from '@angular/material/select';
import { MatButtonModule } from '@angular/material/button';
import { OsService } from './os.service';

@Component({
  standalone: true,
  selector: 'app-os-form',
  imports: [
    ReactiveFormsModule,
    MatCardModule, MatFormFieldModule, MatInputModule, MatSelectModule, MatButtonModule
  ],
  template: `
  <mat-card class="mb-4">
    <mat-card-title>Criar Nova OS</mat-card-title>

    <form [formGroup]="form" class="mt-4 grid gap-4 md:grid-cols-4">
      <mat-form-field appearance="outline" class="md:col-span-1">
        <mat-label>Cliente</mat-label>
        <input matInput formControlName="cliente" />
        <mat-error *ngIf="form.get('cliente')?.hasError('required')">Obrigatório</mat-error>
      </mat-form-field>

      <mat-form-field appearance="outline" class="md:col-span-1">
        <mat-label>Veículo</mat-label>
        <input matInput formControlName="veiculo" />
      </mat-form-field>

      <mat-form-field appearance="outline" class="md:col-span-1">
        <mat-label>Serviço</mat-label>
        <input matInput formControlName="servico" />
      </mat-form-field>

      <mat-form-field appearance="outline" class="md:col-span-1">
        <mat-label>Status</mat-label>
        <mat-select formControlName="status">
          <mat-option value="Aberto">Aberto</mat-option>
          <mat-option value="Em andamento">Em andamento</mat-option>
          <mat-option value="Concluído">Concluído</mat-option>
        </mat-select>
      </mat-form-field>

      <div class="md:col-span-4 flex justify-end gap-3">
        <button mat-stroked-button type="button" (click)="reset()">Limpar</button>
        <button mat-flat-button color="primary" type="submit" [disabled]="form.invalid" (click)="submit()">Salvar</button>
      </div>
    </form>
  </mat-card>
  `
})
export class OsFormComponent {
  constructor(private fb: FormBuilder, private os: OsService) {}

  form = this.fb.group({
    cliente: ['', Validators.required],
    veiculo: [''],
    servico: [''],
    status: ['Aberto', Validators.required],
  });

  reset() { this.form.reset({ status: 'Aberto' }); }

  submit() {
    if (this.form.invalid) return;
    this.os.criarOrdem(this.form.value).subscribe({
      next: (res) => {
        console.log('OS criada:', res);
        this.reset();
        // TODO: emitir evento ou usar serviço de estado para recarregar a lista
      },
      error: (e) => console.error('Erro ao criar OS:', e),
    });
  }
}
