import { Injectable } from '@angular/core';
import { HttpClient, HttpHeaders, HttpErrorResponse } from '@angular/common/http';
import { throwError, Subject<#if AuthenticationType != "oidc">, Observable</#if> } from 'rxjs';
import { map } from 'rxjs/operators';
import { environment<#if AuthenticationType == "oidc">, AuthOidcConfig</#if> } from 'src/environments/environment';
import { JwtHelperService } from '@auth0/angular-jwt';
import { ITokenDetail } from 'src/app/core/models/itoken-detail';

import { [=AuthenticationTable]ExtendedService } from 'src/app/extended/admin/user-management/[=ModuleName]/[=ModuleName].service';
import { CookieService } from './cookie.service';

<#if AuthenticationType == "oidc">
import { AuthorizationState, AuthorizationResult, OidcSecurityService, OidcConfigService, ConfigResult } from 'angular-auth-oidc-client';
</#if>
const API_URL = environment.apiUrl;

const helper = new JwtHelperService();

@Injectable()
export class AuthenticationService {
  private decodedToken: ITokenDetail;
  private apiUrl = API_URL;// 'http://localhost:5555';
  <#if ProcessManagement>
  private cookieName = 'FLOWABLE_REMEMBER_ME';
  private cookieValue = '';
  </#if>
  
  permissionsChange: Subject<string> = new Subject<string>();
  preferenceChange: Subject<string> = new Subject<string>(); 
  <#if AuthenticationType == "oidc">
  
  constructor(
    private http: HttpClient,
		public [=AuthenticationTable?uncap_first]Service: [=AuthenticationTable]ExtendedService,
    <#if ProcessManagement>
    private cookieService: CookieService,
	  </#if>
    public oidcSecurityService: OidcSecurityService,
    public oidcConfigService: OidcConfigService
  ) {
  }
  
  configure() {
    this.oidcConfigService.onConfigurationLoaded.subscribe((configResult: ConfigResult) => {
      this.oidcSecurityService.setupModule(AuthOidcConfig, configResult.authWellknownEndpoints);
    });

    this.oidcSecurityService.onAuthorizationResult.subscribe((authorizationResult: AuthorizationResult) => {
      if (authorizationResult.authorizationState = AuthorizationState.authorized) {
        this.setLoggedInUserPermissions();
      }
    })
  }

  public login(): void {
    this.oidcSecurityService.authorize();
  }

  logout() {
  	localStorage.removeItem('permissions');
    this.oidcSecurityService.logoff();
  }

  get token(): string {
    return this.oidcSecurityService.getToken();
  }

  decodeToken(): ITokenDetail {
    if (this.decodedToken) {
      this.decodedToken.scopes = JSON.parse(localStorage.getItem('permissions')) || [];
      return this.decodedToken;
    }
    else {
      if (this.token) {
        let decodedToken: ITokenDetail = helper.decodeToken(this.token) as ITokenDetail;
        decodedToken.scopes = JSON.parse(localStorage.getItem('permissions')) || [];
        this.decodedToken = decodedToken;
        return this.decodedToken;
      }
      else
        return null;
    }
  }

  setLoggedInUserPermissions() {
    if (this.token) {
      this.http.get<any>(this.apiUrl + '/auth/myPermissions').subscribe( (permissions: string[] ) => {
        localStorage.setItem('permissions', JSON.stringify(permissions));
        this.permissionsChange.next();
        this.getProfile();
      }, this.handleError);
    }
  }

  /// end oidc ///
  <#else>
  private _reqOptionsArgs = {
    withCredentials: true,
    headers: new HttpHeaders().set('Content-Type', 'application/json').append('Access-Control-Allow-Origin', '*')
  };

  constructor(
    private http: HttpClient,
		public [=AuthenticationTable?uncap_first]Service: [=AuthenticationTable]ExtendedService,
    public cookieService: CookieService,
  ) {
  }

  login(user: any): Observable<any> {
    return this.http.post<any>(this.apiUrl + '/login', user, this._reqOptionsArgs).pipe(map(res => {
      if(res.status !== 'EmailNotConfirmed'){
	      let retval = res;
	      //localStorage.setItem('salt', retval.salt);
	      localStorage.setItem('token', retval.token);
	      
	      this.decodedToken = null;
	      this.decodeToken();
	      <#if ProcessManagement>
	      this.cookieValue = retval.FLOWABLE_REMEMBER_ME;
	      this.cookieService.set(this.cookieName, this.cookieValue);
	      this.cookieService.set(this.cookieName, this.cookieValue, null, null, environment.flowableUrl);
		  </#if>
		  
	      return retval;
	  } else {
        return res;
      }
    }));
  }

  logout(){
    this.http.post<any>(this.apiUrl + '/auth/logout', null, this._reqOptionsArgs).subscribe(result => {
    })
    localStorage.removeItem('token');
    <#if ProcessManagement>
    this.cookieService.set(this.cookieName, 'UNKNOWN');
	</#if>
  }

  get token(): any {
    return !localStorage.getItem('token') ? null : localStorage.getItem('token');
  }

  decodeToken(): ITokenDetail {
    if (this.decodedToken) {
      return this.decodedToken;
    } else {
      if (this.token) {
        this.decodedToken = helper.decodeToken(this.token) as ITokenDetail;
        return this.decodedToken;
      } else {
        return null;
      }
    }
  }
  </#if>

  getProfile(){
    this.[=AuthenticationTable?uncap_first]Service.getProfile().subscribe(profile => {
      localStorage.setItem('language', profile.language);
      localStorage.setItem('theme', profile.theme);
      this.preferenceChange.next();
    })
  }
  
  getTokenExpirationDate(): any {
    const decoded = helper.decodeToken(this.token);

    if (decoded.exp === undefined) {
      return null;
    }

    const date = new Date(0);
    date.setUTCSeconds(decoded.exp);
    return date;
  }

  isTokenExpired(token?: string): boolean {
    if (!token) {
      return true;
    }

    const date = this.getTokenExpirationDate();
    if (date === undefined) {
      return false;
    }
    return !(date.valueOf() > new Date().valueOf());
  }
<#if AuthenticationType == "database">
  resetPassword(data: any){
    return this.http.post<any>(this.apiUrl + '/password/reset', data, this._reqOptionsArgs);
  }

  updatePassword(data: any){
    return this.http.post<any>(this.apiUrl + '/password/update', data, this._reqOptionsArgs);
  }


  forgotPassword(email: any){
    return this.http.post<any>(this.apiUrl + `/password/forgot`, email, this._reqOptionsArgs);
  }
</#if>
  private handleError(err: HttpErrorResponse) {

    let errorMessage;
    if (err.error instanceof ErrorEvent) {
      // A client-side or network error occurred. Handle it accordingly.
      errorMessage = `An error occurred: ${err.error.message}`;
    } else {
      errorMessage = `Server returned code: ${err.status}, error message is: ${err.message}`;
    }
    console.error(errorMessage);
    return throwError(errorMessage);
  }

}