import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '../../environments/environment';

/**
 * Preenor API Service
 * ----------------------
 * Handles communication with the Validator.RestAPI backend.
 * Adjusts automatically to dev or production API URL based on environment.ts.
 */
@Injectable({
  providedIn: 'root'
})
export class PreenorApiService {

  private readonly baseUrl = environment.apiBaseUrl; 

  constructor(private http: HttpClient) { }

  /**
   * Example: get Preenor status from the API.
   * Endpoint assumed: GET {baseUrl}/Preenor/status
   */
  getStatus(): Observable<any> {
    return this.http.get(`${this.baseUrl}/Preenor/status`);
  }

  /**
   * Example: post validation payload.
   * @param payload validation request object
   */
  validate(payload: any): Observable<any> {
    return this.http.post(`${this.baseUrl}/Preenor/validate`, payload);
  }
}
