import { Component } from '@angular/core';
import { TranslateService } from '@ngx-translate/core';
import { Router } from '@angular/router';

<#if AuthenticationType != "none">
import { AuthenticationService } from 'src/app/core/services/authentication.service';
import { GlobalPermissionService } from 'src/app/core/services/global-permission.service';
import { [=AuthenticationTable]ExtendedService } from 'src/app/extended/admin/user-management/[=AuthenticationTableModuleName]/index';
</#if>

import { Globals } from 'src/app/core/services/globals';
<#if ProcessManagement>
import { TaskAppTranslateUiService } from 'projects/task-app/src/public_api';
</#if>
import { MainNavComponent } from 'src/app/core/main-nav/main-nav.component';

@Component({
	selector: 'app-main-nav',
	templateUrl: './main-nav.component.html',
	styleUrls: ['./main-nav.component.scss', './main-nav-mixin.component.scss']
})
export class MainNavExtendedComponent extends MainNavComponent {	
	
	constructor(
		public router: Router,
		public translate: TranslateService,
		public globals: Globals,
    	<#if ProcessManagement>
		public taskAppTranslateUiService: TaskAppTranslateUiService,</#if>
		<#if AuthenticationType != "none">
		public authenticationService: AuthenticationService,
		public globalPermissionService: GlobalPermissionService,
		public [=AuthenticationTable?uncap_first]ExtendedService: [=AuthenticationTable]ExtendedService,
		</#if>
	) {
		super(router, translate, globals,
    	<#if ProcessManagement>
		taskAppTranslateUiService,</#if>
		<#if AuthenticationType != "none">
		authenticationService,
		globalPermissionService,
		[=AuthenticationTable?uncap_first]ExtendedService
		</#if>)
	}
}