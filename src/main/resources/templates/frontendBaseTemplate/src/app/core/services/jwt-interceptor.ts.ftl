import { Injectable } from '@angular/core';
import { HttpRequest, HttpHandler, HttpEvent, HttpInterceptor } from '@angular/common/http';
import { Observable } from 'rxjs';
<#if AuthenticationType == "oidc">
import { AuthOidcConfig } from 'src/environments/environment';
</#if>
<#if AuthenticationType != "none">
import { AuthenticationService } from './authentication.service';
import { CookieService } from './cookie.service';
</#if>
import { environment } from 'src/environments/environment';

@Injectable()
export class JwtInterceptor implements HttpInterceptor {

  constructor( <#if AuthenticationType != "none">private authService: AuthenticationService, private cookieService: CookieService</#if> ) {}

  intercept(request: HttpRequest<any>, next: HttpHandler): Observable<HttpEvent<any>> {
    // add authorization header with jwt token if available

    <#if AuthenticationType == "oidc">
    if (request.url.search(AuthOidcConfig.stsServer) == -1) {
      let token = this.authService.token;
			token = token ? ('Bearer_' + token) : token;

      if (token) {
        request = request.clone({
          setHeaders: {
            Authorization: token,
            Accept: 'application/json'
          }
        });
      }
      
      if(request.url.includes(environment.apiUrl)){
	      request = request.clone({
	        withCredentials: true,
	      })
	    }
    }
    <#else>

	request = request.clone({ headers: request.headers.set('Accept', 'application/json')});
	
	if (request.headers.get('content-type') == "multipart/form-data") {
      request = request.clone({ headers: request.headers.delete('content-type','multipart/form-data') });
    } else {
      request = request.clone({ headers: request.headers.set('content-type', 'application/json')});
    }
    
    <#if AuthenticationType != "none">
    request = request.clone({ headers: request.headers.set('X-XSRF-TOKEN', this.cookieService.get('XSRF-TOKEN'))});
    const token = this.authService.token;
    if (token) {
      request = request.clone({ headers: request.headers.set('Authorization', token)});
    }
    </#if>

    if(request.url.includes(environment.apiUrl)){
      request = request.clone({
        withCredentials: true,
      })
    }
    </#if>

    return next.handle(request);
  }
}