import { Component } from '@angular/core';
import { SignalService } from './signal.service';

@Component({
  selector: 'app-root',
  template: `
    <div class="container">
      <div class="header">
        <h1>🦸 Justice League Integration Hub</h1>
        <p class="subtitle">Enterprise Integration for DC Universe</p>
      </div>

      <div class="signal-form">
        <div class="form-group">
          <label>Select City</label>
          <select #citySelect class="form-control">
            <option value="Gotham">🦇 Gotham City</option>
            <option value="Metropolis">🦸 Metropolis</option>
            <option value="Themyscira">⚔️ Themyscira</option>
            <option value="Atlantis">🌊 Atlantis</option>
            <option value="Central City">⚡ Central City</option>
          </select>
        </div>

        <div class="form-group">
          <label>Select Hero</label>
          <select #heroSelect class="form-control">
            <option value="Batman">Batman</option>
            <option value="Superman">Superman</option>
            <option value="Wonder Woman">Wonder Woman</option>
            <option value="Aquaman">Aquaman</option>
            <option value="The Flash">The Flash</option>
          </select>
        </div>

        <div class="form-group">
          <label>Threat Description</label>
          <input #threatInput type="text" class="form-control" placeholder="e.g., Joker Attack" value="Joker Attack">
        </div>

        <button (click)="sendSignal(citySelect.value, threatInput.value, heroSelect.value)" class="btn-send">
          🚀 Send Signal
        </button>
      </div>

      <div *ngIf="responseMessage" class="response-box" [class]="responseClass">
        <div class="response-icon">{{responseIcon}}</div>
        <div class="response-text">{{responseMessage}}</div>
        <div class="response-time" *ngIf="responseTimestamp">🕐 {{responseTimestamp | date:'medium'}}</div>
      </div>

      <div class="architecture-info">
        <h3>🏗️ Enterprise Integration Architecture</h3>
        <div class="arch-diagram">
          <div class="arch-item">🌐 Angular UI → </div>
          <div class="arch-item">🔐 Entra ID → </div>
          <div class="arch-item">🚪 API Management → </div>
          <div class="arch-item">🔄 Logic Apps → </div>
          <div class="arch-item">⚡ Azure Functions</div>
        </div>
      </div>
    </div>
  `,
  styles: [`
    .container { max-width: 800px; margin: 0 auto; padding: 20px; font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; }
    .header { text-align: center; background: linear-gradient(135deg, #1a1a2e, #16213e); color: white; padding: 30px; border-radius: 10px; margin-bottom: 30px; }
    .header h1 { margin: 0; font-size: 2.5em; }
    .subtitle { color: #a8a8b3; margin: 5px 0 0; }
    .signal-form { background: #f8f9fa; padding: 25px; border-radius: 10px; margin-bottom: 20px; }
    .form-group { margin-bottom: 15px; }
    .form-group label { display: block; font-weight: 600; margin-bottom: 5px; color: #333; }
    .form-control { width: 100%; padding: 10px; border: 1px solid #ddd; border-radius: 5px; font-size: 16px; }
    .btn-send { background: #1a1a2e; color: white; border: none; padding: 12px 30px; border-radius: 5px; font-size: 18px; cursor: pointer; width: 100%; transition: background 0.3s; }
    .btn-send:hover { background: #2a2a4e; }
    .response-box { margin-top: 20px; padding: 20px; border-radius: 10px; display: flex; align-items: center; gap: 15px; }
    .response-box.success { background: #d4edda; border: 1px solid #c3e6cb; }
    .response-box.error { background: #f8d7da; border: 1px solid #f5c6cb; }
    .response-box.info { background: #d1ecf1; border: 1px solid #bee5eb; }
    .response-icon { font-size: 2em; }
    .response-text { flex: 1; font-size: 1.1em; }
    .response-time { font-size: 0.8em; color: #666; margin-top: 5px; }
    .architecture-info { background: #f0f0f5; padding: 20px; border-radius: 10px; margin-top: 30px; }
    .architecture-info h3 { margin-top: 0; }
    .arch-diagram { display: flex; flex-wrap: wrap; gap: 10px; justify-content: center; padding: 15px; background: white; border-radius: 8px; }
    .arch-item { background: #1a1a2e; color: white; padding: 8px 15px; border-radius: 20px; font-size: 14px; }
  `]
})
export class AppComponent {
  responseMessage = '';
  responseClass = '';
  responseIcon = '';
  responseTimestamp: Date | null = null;

  constructor(private signalService: SignalService) { }

  sendSignal(city: string, threat: string, hero: string) {
    this.responseMessage = '🔄 Sending signal to Justice League...';
    this.responseClass = 'info';
    this.responseIcon = '🔄';

    this.signalService.sendSignal(city, threat, hero).subscribe({
      next: (res) => {
        this.responseMessage = res.message;
        this.responseClass = 'success';
        this.responseIcon = '✅';
        this.responseTimestamp = res.timestamp ? new Date(res.timestamp) : new Date();
      },
      error: (err) => {
        this.responseMessage = '⚠️ Signal failed! Check the Bat-Signal.';
        this.responseClass = 'error';
        this.responseIcon = '⚠️';
        this.responseTimestamp = new Date();
        console.error('Error:', err);
      }
    });
  }
}