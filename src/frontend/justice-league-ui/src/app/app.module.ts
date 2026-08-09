import { NgModule } from '@angular/core';
import { BrowserModule } from '@angular/platform-browser';
import { HttpClientModule } from '@angular/common/http';

import { AppComponent } from './app.component';

@NgModule({
  imports: [
    BrowserModule,
    HttpClientModule,
    AppComponent  // ← Import standalone component (NOT declare)
  ],
  // Remove declarations array
  // declarations: [AppComponent],  // ← DELETE THIS LINE
  providers: [],
  bootstrap: [AppComponent]
})
export class AppModule { }