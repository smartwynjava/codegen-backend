
import { RouterModule, Routes } from '@angular/router';
import { ModuleWithProviders } from '@angular/core';
import { AuthGuard } from 'src/app/core/guards/auth.guard';

<#if History>
<#if !Extended>// </#if>import { EntityHistoryComponent } from 'src/app/admin/entity-history/entity-history.component';
</#if>
<#if AuditTrail>
import { ApiHistoryComponent } from 'src/app/admin/api-history/api-history.component';
import { ApiHistoryDetailsComponent } from 'src/app/admin/api-history/api-history-details/api-history-details.component';
</#if>

const routes: Routes = [
	<#if !Extended>/* </#if>
	<#list AuthEntityList as module,entity>
	{
		path: '[=entity?lower_case]',
		loadChildren: () => import('./user-management/[=module]/[=module].module').then(m => m.[=entity]<#if Extended>Extended</#if>Module),
		canActivate: [AuthGuard]
	},
	</#list>
	<#if History>
	{ path: "entityHistory", component: EntityHistoryComponent<#if AuthenticationType != "none">,canActivate: [ AuthGuard ]</#if>},
	</#if>
	<#if AuditTrail>
	{ path: "apiHistory", component: ApiHistoryComponent<#if AuthenticationType != "none">,canActivate: [ AuthGuard ]</#if>},
	{ path: "apiHistoryDetails", component: ApiHistoryDetailsComponent<#if AuthenticationType != "none">,canActivate: [ AuthGuard ]</#if>},
	</#if>
	<#if !Extended>*/ </#if>
];

export const routingModule: ModuleWithProviders<any> = RouterModule.forChild(routes);