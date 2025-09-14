
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { I[=AuthenticationTable]permission } from './i[=ModuleName]permission';
import { GenericApiService } from 'src/app/common/shared';
import { environment } from 'src/environments/environment';

@Injectable({
  providedIn: 'root'
})
export class [=AuthenticationTable]permissionService extends GenericApiService<I[=AuthenticationTable]permission> { 
  
  constructor(private httpclient: HttpClient) { 
    super(httpclient, "[=AuthenticationTable?uncap_first]permission");
  }
  
}
