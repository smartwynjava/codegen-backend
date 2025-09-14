import { NgModule } from '@angular/core';

import { [=ClassName]ExtendedService, [=ClassName]DetailsExtendedComponent, [=ClassName]ListExtendedComponent<#if IncludeNewComponent>, [=ClassName]NewExtendedComponent </#if>} from './';
<#if AuthEntityList?seq_contains(ClassName?lower_case)>
import { [=ClassName]Service } from 'src/app/admin/user-management/[=ModuleName]';
import { [=ClassName]Module } from 'src/app/admin/user-management/[=ModuleName]/[=ModuleName].module';
<#else>
import { [=ClassName]Service } from 'src/app/entities/[=ModuleName]';
import { [=ClassName]Module } from 'src/app/entities/[=ModuleName]/[=ModuleName].module';
</#if>
import { [=ClassName?uncap_first]Route } from './[=ModuleName].route';

import { SharedModule  } from 'src/app/common/shared';
import { GeneralComponentsExtendedModule } from 'src/app/extended/common/general-components/general-extended.module';

const entities = [
    [=ClassName]DetailsExtendedComponent, [=ClassName]ListExtendedComponent<#if IncludeNewComponent>, [=ClassName]NewExtendedComponent</#if> 
  ]
@NgModule({
	declarations: entities,
	exports: entities,
  imports: [
    [=ClassName?uncap_first]Route,
    [=ClassName]Module,
    SharedModule,
    GeneralComponentsExtendedModule,
  ],
  providers: [{ provide: [=ClassName]Service, useClass: [=ClassName]ExtendedService }],
})
export class [=ClassName]ExtendedModule {
}
