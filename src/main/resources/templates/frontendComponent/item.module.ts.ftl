import { NgModule } from '@angular/core';

import { [=ClassName]DetailsComponent, [=ClassName]ListComponent<#if IncludeNewComponent>, [=ClassName]NewComponent</#if>} from './';
import { [=ClassName?uncap_first]Route } from './[=ModuleName].route';

import { SharedModule } from 'src/app/common/shared';
import { GeneralComponentsModule } from 'src/app/common/general-components/general.module';

const entities = [
    [=ClassName]DetailsComponent, [=ClassName]ListComponent,<#if IncludeNewComponent>[=ClassName]NewComponent</#if>
  ]
@NgModule({
	declarations: entities,
	exports: entities,
  imports: [
    [=ClassName?uncap_first]Route,
    SharedModule,
    GeneralComponentsModule,
  ]
})
export class [=ClassName]Module {
}
