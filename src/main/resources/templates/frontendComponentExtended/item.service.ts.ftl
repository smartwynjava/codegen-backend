
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
<#if AuthEntityList?seq_contains(ClassName?lower_case)>
import { [=ClassName]Service } from 'src/app/admin/user-management/[=ModuleName]/[=ModuleName].service';
<#else>
import { [=ClassName]Service } from 'src/app/entities/[=ModuleName]/[=ModuleName].service';
</#if>
@Injectable({
  providedIn: 'root'
})
export class [=ClassName]ExtendedService extends [=ClassName]Service {
	constructor(protected httpclient: HttpClient) { 
    super(httpclient);
    this.url += '/extended';
  }
}
