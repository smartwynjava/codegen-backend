
import { BrowserModule } from '@angular/platform-browser';
import { NgModule<#if AuthenticationType == "oidc">, APP_INITIALIZER</#if> } from '@angular/core';
import { AppComponent } from './app.component';
import { BrowserAnimationsModule } from '@angular/platform-browser/animations';
import { HttpClient, HttpClientModule, HTTP_INTERCEPTORS } from '@angular/common/http';

import { TranslateModule, TranslateLoader } from '@ngx-translate/core';
import { TranslateHttpLoader } from '@ngx-translate/http-loader';
import { SwaggerComponent } from './core/swagger/swagger.component';
import { ErrorPageComponent  } from './core/error-page/error-page.component';
import { JwtInterceptor } from './core/services/jwt-interceptor';
<#if AuthenticationType != "none">
/** core components and filters for authorization and authentication **/

import { AuthenticationService } from './core/services/authentication.service';
import { AuthGuard } from './core/guards/auth.guard';
import { JwtErrorInterceptor } from './core/services/jwt-error-interceptor';
import { GlobalPermissionService } from './core/services/global-permission.service';

<#if AuthenticationType == "oidc">
import { AuthModule, OidcConfigService, OidcSecurityService } from 'angular-auth-oidc-client';
import { CallbackComponent } from './callback/callback.component';

export function loadConfig(oidcConfigService: OidcConfigService) {
  console.log('APP_INITIALIZER STARTING');
  return () => oidcConfigService.load_using_custom_stsServer(environment.wellKnownUrlsOidc);
}
</#if>
<#if AuthenticationType != "none">
// import { LoginComponent } from './core/login/login.component';
import { LoginExtendedComponent } from './extended/core/login/login.component';
</#if>

/** end of core components and filters for authorization and authentication **/
</#if>
<#if ProcessManagement>
import { UpgradeModule } from "@angular/upgrade/static"; 
import { UrlHandlingStrategy } from '@angular/router';
import { TaskAppModule } from 'projects/task-app/src/public_api';
</#if>
<#if ReportingModule>
<#if IncludeSharing>
import { ResourceViewComponent } from 'src/app/reporting-module/pages/resourceView/resourceView.component';
import { ReportPasswordComponent } from 'src/app/reporting-module/pages/myreports/report-password/report-password.component';
</#if>
import { ThemeService } from 'ng2-charts';
import { CubejsClientModule } from '@cubejs-client/ngx';
</#if>
import { routingModule } from './app.routing';
import { SharedModule } from 'src/app/common/shared';
// import { CoreModule } from './core/core.module';
import { CoreExtendedModule } from './extended/core/core.module';
import { GeneralComponentsExtendedModule } from './extended/common/general-components/general-extended.module';
import { environment } from 'src/environments/environment';

export function HttpLoaderFactory(httpClient: HttpClient) {
  return new TranslateHttpLoader(httpClient);
}

<#if ReportingModule>
const cubejsOptions = {
	token:
		"eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.e30.K9PiJkjegbhnw4Ca5pPlkTmZihoOm42w8bja9Qs2qJg",
	options: {
		apiUrl: `${environment.reportingUrl}/cubejs-api/v1`
	}
};
</#if>

<#if ProcessManagement>
 export class CustomHandlingStrategy implements UrlHandlingStrategy {
   shouldProcessUrl(url) {
     let urlStr = url.toString().split('/');
     return url.toString() == "/" || (urlStr.length > 1 && urlStr[1] != "flowable-admin")
   }
   extract(url) { return url; }
   merge(url, whole) { return url; }
 }
 
	 </#if>
@NgModule({
	declarations: [
		ErrorPageComponent,
		SwaggerComponent,
		<#if AuthenticationType == "oidc">
		CallbackComponent,
		</#if>
		AppComponent,
		<#if ReportingModule && IncludeSharing>
		ResourceViewComponent,
		</#if>
  ],
  imports: [
    BrowserModule,
    routingModule,
    HttpClientModule,
    BrowserAnimationsModule,
    // CoreModule,
    CoreExtendedModule,
    SharedModule,
    GeneralComponentsExtendedModule,
    <#if ProcessManagement>
     UpgradeModule,  
     TaskAppModule.forRoot({
       apiPath: environment.flowableUrl + "/flowable-task" // url where task backend app is running
     }),
	</#if>
    TranslateModule.forRoot({
      loader: {
        provide: TranslateLoader,
        useFactory: HttpLoaderFactory,
        deps: [HttpClient]
      }
    }),
    <#if AuthenticationType == "oidc">
		AuthModule.forRoot(),
		</#if>
		<#if ReportingModule>
		CubejsClientModule.forRoot(cubejsOptions),
		</#if>

  ],
  providers: [
	  	<#if ProcessManagement>
	    { provide: UrlHandlingStrategy, useClass: CustomHandlingStrategy },
	    </#if>
		{ provide: HTTP_INTERCEPTORS, useClass: JwtInterceptor, multi: true },
		<#if AuthenticationType != "none">
		AuthenticationService,
		GlobalPermissionService,
		{ provide: HTTP_INTERCEPTORS, useClass: JwtErrorInterceptor, multi: true },
		AuthGuard,
		<#if ReportingModule>
		ThemeService,
		</#if>
		<#if AuthenticationType == "oidc">
		OidcSecurityService,
		OidcConfigService,
		{
			provide: APP_INITIALIZER,
			useFactory: loadConfig,
			deps: [OidcConfigService],
			multi: true
		},
		</#if>
		</#if>
	],
  bootstrap: [AppComponent],
  entryComponents: [
  <#if ReportingModule && IncludeSharing>
  	ReportPasswordComponent
  </#if>
  ]
})
export class AppModule {
	<#if AuthenticationType == "oidc">
	constructor(private authenticationService: AuthenticationService){
		this.authenticationService.configure();
	}
	</#if>
}
