<#if !ExcludeEntities?? || (ExcludeEntities?? && !ExcludeEntities?seq_contains(ClassName))>
export { [=ClassName]ListComponent } from './list/[=ModuleName]-list.component';
export { [=ClassName]DetailsComponent } from './details/[=ModuleName]-details.component';
<#if IncludeNewComponent>
export { [=ClassName]NewComponent } from './new/[=ModuleName]-new.component';
</#if>
</#if>

export { [=IEntity] } from './i[=ModuleName]';
export { [=ClassName]Service } from './[=ModuleName].service';
