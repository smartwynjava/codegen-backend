import { Component, ViewChild } from '@angular/core';
import { Observable } from 'rxjs';
import { TranslateService } from '@ngx-translate/core';
import { Router, Event<#if ReportingModule>, RouterEvent, NavigationEnd</#if> } from '@angular/router';
import { MatSidenav, MatSidenavContent } from '@angular/material/sidenav';
import {
	Entities,
	<#if AuthenticationType != "none">
	AuthEntities,</#if>
	<#if SchedulerModule>
	SchedulerEntities,</#if>
	<#if EmailModule>
	EmailEntities,</#if>
	<#if ProcessManagement>
	ProcessPermissions,</#if>
	} from './entities';
<#if AuthenticationType != "none">
import { AuthenticationService } from 'src/app/core/services/authentication.service';
import { GlobalPermissionService } from 'src/app/core/services/global-permission.service';
import { [=AuthenticationTable]Service } from 'src/app/admin/user-management/[=AuthenticationTableModuleName]';
</#if>

import { Globals } from 'src/app/core/services/globals';
<#if ProcessManagement>
import { TaskAppTranslateUiService } from 'projects/task-app/src/public_api';
</#if>

@Component({
	selector: 'app-main-nav',
	templateUrl: './main-nav.component.html',
	styleUrls: ['./main-nav.component.scss', './main-nav-mixin.component.scss']
})
export class MainNavComponent {	
	@ViewChild("drawer", { static: false }) drawer: MatSidenav;
	@ViewChild("navContent", { static: false }) navContent: MatSidenavContent;
	
	appName: string = '[=AppName]';
	selectedLanguage: any;
	entityList = Entities;

	hasTaskAppPermission: boolean = false;
	hasAdminAppPermission: boolean = false;

	isSmallDevice$: Observable<boolean>;
	isMediumDevice$: Observable<boolean>;
	
	themes: any[] = ['default-theme', 'alt-theme'];
	username: any = "";
	<#if ReportingModule>
	isResourceViewer: boolean = false;</#if>
	
	<#if AuthenticationType != "none">
	permissions: any = {};
	authEntityList = AuthEntities;
	allEntities: string[] = [
		...AuthEntities,
		...Entities,
		<#if SchedulerModule>
		...SchedulerEntities,</#if>
		<#if EmailModule>
		...EmailEntities,</#if>
		<#if ReportingModule>
		"report"</#if>
	];
	modules: any = {
		<#if EmailModule>
		email: EmailEntities,</#if>
		<#if SchedulerModule>
		scheduler: SchedulerEntities,</#if>
		<#if ReportingModule>
		report: ["report"]</#if>
	}
	</#if>
	
	constructor(
		public router: Router,
		public translate: TranslateService,
		public Global: Globals,
    <#if ProcessManagement>
		public taskAppTranslateUiService: TaskAppTranslateUiService,</#if>
		<#if AuthenticationType != "none">
		public authenticationService: AuthenticationService,
		public globalPermissionService: GlobalPermissionService,
		public [=AuthenticationTable?uncap_first]Service: [=AuthenticationTable]Service,
		</#if>
	) {

		this.isSmallDevice$ = Global.isSmallDevice$;
		this.isMediumDevice$ = Global.isMediumDevice$;
		
		this.selectedLanguage = localStorage.getItem('selectedLanguage');
		<#if AuthenticationType != "none">
		this.authenticationService.permissionsChange.subscribe(() => {
			this.setPermissions();
		});
		<#if AuthenticationType != "oidc">
		this.setPermissions();
		</#if>
		this.authenticationService.preferenceChange.subscribe(() => {
			this.setPreferences();
		});
		</#if>
		this.setPreferences();
		
		<#if ReportingModule>
		this.checkForResourceViewer();
		</#if>
	
	}
	
	<#if ReportingModule>
	checkForResourceViewer() {
		this.router.events.subscribe(event => {
			if (event instanceof NavigationEnd) {
				if (event.url.indexOf('resourceView') > -1) {
					this.isResourceViewer = true;
				} else {
					this.isResourceViewer = false;
				}
			}
		});
	}
	</#if>
	
	isActive(url: any): boolean {
		return this.router.url.split('/').includes(url);
	}

	switchLanguage(language: string) {
		this.translate.use(language);
	    localStorage.setItem('selectedLanguage', language);
	    this.selectedLanguage = language;
	    <#if AuthenticationType != "none">
	    this.[=AuthenticationTable?uncap_first]Service.updateLanguage(language).subscribe(data => {
		});</#if>
	}
	
	setPreferences() {
		let theme = localStorage.getItem('theme');
		let language = localStorage.getItem('selectedLanguage');

		if (theme && theme != "undefined" && theme != "null") {
			this.changeTheme(theme, false);
		}
		else {
			this.changeTheme(this.themes[0], false);
		}
		if (language && language != "undefined" && language != "null") {
			this.selectedLanguage = language;
			this.translate.use(language);
		}
	}
	
	<#if AuthenticationType != "none">	
	setPermissions(){
		if(this.authenticationService.decodeToken()){
			this.username = this.authenticationService.decodeToken().sub;
		}
		this.allEntities.forEach(entity => {
			this.permissions[entity] = this.globalPermissionService.hasPermissionOnEntity(entity,"READ");
		});
		<#if ProcessManagement>
 		ProcessPermissions.forEach(perm => {
 			this.permissions[perm] = this.globalPermissionService.hasPermission(perm);
 		})
	 	</#if>
		<#if History>
		this.permissions['ENTITYHISTORY'] = this.globalPermissionService.hasPermission('ENTITYHISTORY');
		</#if>
		<#if AuditTrail>
		this.permissions['AUDITTRAIL'] = this.globalPermissionService.hasPermission('AUDITTRAIL');
		</#if>
		this.setModulesVisibility();
	}
	
	setModulesVisibility() {
		Object.keys(this.modules).forEach(module => {
			let modulePermission = `show${module[0].toUpperCase() + module.slice(1)}`
			this.permissions[modulePermission] = false;
			this.modules[module].forEach((entity: any) => {
				if (this.permissions[entity]) {
					this.permissions[modulePermission] = true;
					this.permissions['showTools'] = true;
				}
			});
		});
	}
	
	<#if AuthenticationType == "oidc">
	login() {
		this.authenticationService.login();
	}
	
	logout() {
		this.authenticationService.logout();
	}
	
	<#else>
	login() {
		this.router.navigate(['/login'], { queryParams: { returnUrl: 'dashboard' } });
  }
  
  logout() {
		this.authenticationService.logout();
		this.changeTheme(this.themes[0], false);
		this.router.navigate(['/']);
	}
	</#if>
	</#if>
	changeTheme(theme: any, updatePreference: boolean) {
		console.log("add css class");
		for (let i = 0; i < this.themes.length; i++) {
			if (document.body.className.match(this.themes[i])) {
				document.body.classList.remove(this.themes[i]);
			}
		}
		document.body.classList.add(theme);
    	localStorage.setItem('theme', theme);
		<#if AuthenticationType != "none">
		if (updatePreference) {
			this.[=AuthenticationTable?uncap_first]Service.updateTheme(theme).subscribe(data => {
				console.log(data);
			});
		}</#if>
	}
	
}