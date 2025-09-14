
import { Injectable } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { [=IEntity] } from './[=IEntityFile]';
import { GenericApiService } from 'src/app/common/shared';
<#if AuthenticationType != "none" && ClassName == AuthenticationTable>
import { Observable } from 'rxjs';
import { catchError , map } from 'rxjs/operators';
</#if>

@Injectable({
  providedIn: 'root'
})
export class [=ClassName]Service extends GenericApiService<[=IEntity]> { 
  constructor(protected httpclient: HttpClient) { 
    super(httpclient, "[=ApiPath]");
  }
  
  <#if AuthenticationType != "none" && ClassName == AuthenticationTable>
  <#if AuthenticationType == "database">
  /**
  * Call api to update user profile.
  * @param item
  * @returns Observable of updated entity object.
  */
  public updateProfile(user: I[=AuthenticationTable]): Observable<I[=AuthenticationTable]> {
    return this.httpclient
      .put<I[=AuthenticationTable]>(this.url + '/updateProfile', user).pipe(catchError(this.handleError));
  }
  </#if>

  getProfile() {

    return this.httpclient.get<I[=AuthenticationTable]>(this.url + '/getProfile').pipe(map((response: any) => {
      return response;
    }), catchError(this.handleError))
  }
  
  updateTheme(theme: string){
    return this.httpclient.put(`${this.url}/updateTheme?theme=${theme}`, null).pipe(map((response: any) => {
      return response;
    }), catchError(this.handleError))
  }

  updateLanguage(language: string){
    return this.httpclient.put(`${this.url}/updateLanguage?language=${language}`, null).pipe(map((response: any) => {
      return response;
    }), catchError(this.handleError))
  }
  </#if>
  convertEnumToArray(enumm:any){
      const arrayObjects = []
        // Retrieve key and values using Object.entries() method.
        for (const [propertyKey, propertyValue] of Object.entries(enumm)) {
         // Add values to array
         arrayObjects.push(propertyValue);
       }

     return arrayObjects;
   }
  
}
