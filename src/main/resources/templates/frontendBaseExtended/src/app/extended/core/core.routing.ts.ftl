
import { RouterModule, Routes } from '@angular/router';
import { ModuleWithProviders } from "@angular/core";
<#if AuthenticationType != "none">
import { AuthGuard } from 'src/app/core/guards/auth.guard';
import { LoginExtendedComponent } from './login/login.component';
</#if>
import { DashboardExtendedComponent } from './dashboard/dashboard.component';

const routes: Routes = [
	<#if AuthenticationType != "none">
	{ path: '', component: LoginExtendedComponent, pathMatch: 'full' },
	{ path: 'login', component: LoginExtendedComponent },
	{ path: 'login/:returnUrl', component: LoginExtendedComponent },
	<#else>
	{ path: '', component: DashboardExtendedComponent, pathMatch: 'full' },
	</#if>
	{ path: 'dashboard',  component: DashboardExtendedComponent <#if AuthenticationType != "none">,canActivate: [ AuthGuard ]</#if>  },
];

export const CoreRoutingExtendedModule: ModuleWithProviders<any> = RouterModule.forChild(routes);