import { NgModule } from '@angular/core';
<#if AuthenticationType != "none">
import { LoginExtendedComponent } from './login/login.component';
</#if>
import { MainNavExtendedComponent } from './main-nav/main-nav.component';
import { DashboardExtendedComponent } from './dashboard/dashboard.component';
import { SharedModule } from 'src/app/common/shared';
import { CoreRoutingExtendedModule } from './core.routing';
import { CoreModule } from 'src/app/core/core.module';

const components = [
    DashboardExtendedComponent,
    <#if AuthenticationType != "none">
    LoginExtendedComponent,</#if>
    MainNavExtendedComponent
]
@NgModule({
	declarations: components,
	exports: components,
  imports: [
    SharedModule,
    CoreRoutingExtendedModule,
    CoreModule
  ]
})
export class CoreExtendedModule {
}
