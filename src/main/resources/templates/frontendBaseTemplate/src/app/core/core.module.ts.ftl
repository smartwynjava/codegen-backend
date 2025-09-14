import { NgModule } from '@angular/core';
<#if AuthenticationType != "none">
import { LoginComponent } from './login/login.component';
</#if>
import { MainNavComponent } from './main-nav/main-nav.component';
import { DashboardComponent } from './dashboard/dashboard.component';
import { SharedModule } from 'src/app/common/shared';
import { CoreRoutingModule } from './core.routing';

const components = [
    DashboardComponent,
    <#if AuthenticationType != "none">
    LoginComponent,</#if>
    MainNavComponent
]
@NgModule({
	declarations: components,
	exports: components,
  imports: [
    SharedModule,
    CoreRoutingModule
  ]
})
export class CoreModule {
}
