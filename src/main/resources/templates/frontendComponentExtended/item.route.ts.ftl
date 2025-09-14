
import { RouterModule, Routes } from '@angular/router';
import { ModuleWithProviders } from "@angular/core";
import { CanDeactivateGuard } from 'src/app/core/guards/can-deactivate.guard';
<#if AuthenticationType != "none">
import { AuthGuard } from 'src/app/core/guards/auth.guard';
</#if>
import { [=ClassName]DetailsExtendedComponent, [=ClassName]ListExtendedComponent <#if IncludeNewComponent>, [=ClassName]NewExtendedComponent </#if>} from './';

const routes: Routes = [
	{ path: '', component: [=ClassName]ListExtendedComponent, canDeactivate: [CanDeactivateGuard]<#if AuthenticationType != "none">, canActivate: [ AuthGuard ]</#if> },
	{ path: ':id', component: [=ClassName]DetailsExtendedComponent, canDeactivate: [CanDeactivateGuard]<#if AuthenticationType != "none">, canActivate: [ AuthGuard ]</#if> },
	<#if IncludeNewComponent>
	{ path: 'new', component: [=ClassName]NewExtendedComponent<#if AuthenticationType != "none">, canActivate: [ AuthGuard ]</#if> },
	</#if>
];

export const [=ClassName?uncap_first]Route: ModuleWithProviders<any> = RouterModule.forChild(routes);