
import { RouterModule, Routes } from '@angular/router';
import { ModuleWithProviders } from "@angular/core";
import { SwaggerComponent } from './core/swagger/swagger.component';
import { ErrorPageComponent  } from './core/error-page/error-page.component';
<#if ProcessManagement>
import { TaskAppRoutes } from 'projects/task-app/src/public_api';
</#if>
<#if AuthenticationType == "oidc">
import { CallbackComponent } from './callback/callback.component';
</#if>
<#if AuthenticationType != "none">
import { AuthGuard } from './core/guards/auth.guard';
</#if>
<#if ReportingModule && IncludeSharing>
import { ResourceViewComponent } from 'src/app/reporting-module/pages/resourceView/resourceView.component';
</#if>

const routes: Routes = [
	<#if ReportingModule && IncludeSharing>
	{ path: 'resourceView/:id', component: ResourceViewComponent },
	</#if>
	{
		path: '',
		loadChildren: () => import('./extended/core/core.module').then(m => m.CoreExtendedModule),
	},
  	{ path: "swagger-ui", component: SwaggerComponent <#if AuthenticationType != "none">, canActivate: [ AuthGuard ] </#if>},
	<#if AuthenticationType != "none">
	{
		path: '',
		loadChildren: () => import('./extended/admin/admin.module').then(m => m.AdminExtendedModule),
	},
	</#if>
	<#if AuthenticationType == "database">
	{
		path: '',
		loadChildren: () => import('./extended/account/account.module').then(m => m.AccountExtendedModule),
	},
	</#if>
	<#if AuthenticationType == "oidc">
	{ path: 'callback', component: CallbackComponent },
	</#if>
	<#if ReportingModule>
	{
		path: 'reporting',
		loadChildren: () => import('./reporting-module/reporting.module').then(m => m.ReportingModule),
		canActivate: [AuthGuard]
	},
	</#if>
	<#list EntityNames as module,entity>
	<#if !AuthEntityHelperList?seq_contains(entity?lower_case) && !AuthEntityList?seq_contains(entity?lower_case)>
	{
		path: '[=entity?lower_case]',
		loadChildren: () => import('./extended/entities/[=module]/[=module].module').then(m => m.[=entity]ExtendedModule),
		<#if AuthenticationType != "none">
		canActivate: [AuthGuard]</#if>
	},
	</#if>
	</#list>
	<#if ProcessManagement>
  	{ path: 'task-app', children: TaskAppRoutes <#if AuthenticationType != "none">,canActivate: [ AuthGuard ]</#if>},
   </#if>
	<#if SchedulerModule>
	{
		path: 'scheduler',
		loadChildren: () => import('./scheduler/scheduler.module').then(m => m.SchedulerModule),
		<#if AuthenticationType != "none">canActivate: [ AuthGuard ]</#if>
	},
	</#if>
	<#if EmailModule>
	{
	  path: 'email',
	  loadChildren: () => import('./email-builder/ip-email-builder.module').then(m => m.IpEmailBuilderModule),
	  <#if AuthenticationType != "none">canActivate: [ AuthGuard ]</#if>
	},
	</#if>
	{ path: '**', component:ErrorPageComponent},
	
];

export const routingModule: ModuleWithProviders<any> = RouterModule.forRoot(routes<#if ProcessAdminApp>,{
 	useHash: true,
 	enableTracing: true
	 }</#if>);