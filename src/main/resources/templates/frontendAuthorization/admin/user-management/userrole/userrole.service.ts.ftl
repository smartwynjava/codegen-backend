
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { I[=AuthenticationTable]role } from './i[=ModuleName]role';
import { GenericApiService } from 'src/app/common/shared';
import { environment } from 'src/environments/environment';

@Injectable({
  providedIn: 'root'
})
export class [=AuthenticationTable]roleService extends GenericApiService<I[=AuthenticationTable]role> { 
  
  constructor(private httpclient: HttpClient) { 
    super(httpclient, "[=AuthenticationTable?uncap_first]role");
  }
  
}
