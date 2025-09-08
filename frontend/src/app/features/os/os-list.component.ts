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
