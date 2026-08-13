import { Component } from '@angular/core';
import { SignalService } from './signal.service';

@Component({
  selector: 'app-root',
  template: `
    <div class="container">
      <!-- Your HTML template here -->
    </div>
  `,
  styles: [`
    /* Your styles here */
  `]
})
export class AppComponent {
  responseMessage = '';
  responseClass = '';
  responseIcon = '';
  responseTimestamp: Date | null = null;

  constructor(private signalService: SignalService) { }

  sendSignal(city: string, threat: string, hero: string) {
    // Your existing code
  }
}