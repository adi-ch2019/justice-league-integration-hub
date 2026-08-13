import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';

import { AppComponent } from './app.component';

@NgModule({
  imports: [
    BrowserModule,
    AppComponent  // ← Import standalone component (NOT declare)
  ],
  providers: [],
  bootstrap: [AppComponent]
})
export class AppModule { }