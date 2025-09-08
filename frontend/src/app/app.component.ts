import { Component } from "@angular/core";
import { MatToolbarModule } from "@angular/material/toolbar";
import { MatButtonModule } from "@angular/material/button";
import { OsListComponent } from "./features/os/os-list.component";
import { OsFormComponent } from "./features/os/os-form.component";

@Component({
  selector: "app-root",
  standalone: true,
  imports: [MatToolbarModule, MatButtonModule, OsListComponent, OsFormComponent],
  templateUrl: "./app.component.html",
  styleUrls: ["./app.component.css"]
})
export class AppComponent {}
