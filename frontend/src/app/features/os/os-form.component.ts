import { Component } from '@angular/core';
import { ReactiveFormsModule, FormBuilder, Validators } from '@angular/forms';
import { MatFormFieldModule } from '@angular/material/form-field';
import { MatInputModule } from '@angular/material/input';
import { MatButtonModule } from '@angular/material/button';

@Component({
    standalone: true,
    selector: 'app-os-form',
    imports: [ReactiveFormsModule, MatFormFieldModule, MatInputModule, MatButtonModule],
    template: `
  <form [formGroup]="form" class="card grid gap-4 md:grid-cols-2">
    <mat-form-field appearance="outline">
      <mat-label>Cliente</mat-label>
      <input matInput formControlName="cliente">
      <mat-error *ngIf="form.get('cliente')?.hasError('required')">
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
    constructor(private fb: FormBuilder) { }
    form = this.fb.group({
        cliente: ['', Validators.required],
        placa: [''],
        descricao: ['']
    });
}
