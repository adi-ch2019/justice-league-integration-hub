import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';

@Injectable({
  providedIn: 'root'
})
export class SignalService {
  // Update this URL after deployment
  private apiUrl = 'https://justice-league-api.azure-api.net/hero-tier/signal';

  constructor(private http: HttpClient) { }

  sendSignal(city: string, threat: string, hero: string): Observable<any> {
    const body = { city, threat, hero };
    return this.http.post(this.apiUrl, body);
  }
}