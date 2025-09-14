import { NgModule } from '@angular/core';

<#if History>
<#if !Extended>// </#if>import { EntityHistoryComponent } from 'src/app/admin/entity-history/entity-history.component';
</#if>
<#if AuditTrail>
import { ApiHistoryComponent } from "src/app/admin/api-history/api-history.component";
import { ApiHistoryDetailsComponent } from 'src/app/admin/api-history/api-history-details/api-history-details.component';
</#if>
<#if Extended>
import { AdminModule } from 'src/app/admin/admin.module';
</#if>

import { routingModule } from './admin.routing';
import { SharedModule } from 'src/app/common/shared';

const entities: any = [
	<#if History>
	<#if !Extended>// </#if>EntityHistoryComponent,
	</#if>
	<#if AuditTrail>
	<#if !Extended>// </#if>ApiHistoryComponent,
	<#if !Extended>// </#if>ApiHistoryDetailsComponent,
	</#if>
]

@NgModule({
	declarations: entities,
	exports: entities,
  imports: [
  	routingModule,
    SharedModule<#if Extended>,
    AdminModule</#if>
  ]
})
export class Admin<#if Extended>Extended</#if>Module {
}
