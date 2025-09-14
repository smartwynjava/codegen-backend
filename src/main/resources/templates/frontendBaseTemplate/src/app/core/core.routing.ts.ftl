
import { RouterModule, Routes } from '@angular/router';
import { ModuleWithProviders } from "@angular/core";
<#if AuthenticationType != "none">
import { AuthGuard } from 'src/app/core/guards/auth.guard';
import { LoginComponent } from './login/login.component';
</#if>
import { DashboardComponent } from './dashboard';

const routes: Routes = [
	<#if AuthenticationType != "none">
	{ path: '', component: LoginComponent, pathMatch: 'full' },
	{ path: 'login', component: LoginComponent },
	{ path: 'login/:returnUrl', component: LoginComponent },
	<#else>
	{ path: '', component: DashboardComponent, pathMatch: 'full' },
	</#if>
	{ path: 'dashboard',  component: DashboardComponent <#if AuthenticationType != "none">,canActivate: [ AuthGuard ]</#if>  },
];

export const CoreRoutingModule: ModuleWithProviders<any> = RouterModule.forChild(routes);