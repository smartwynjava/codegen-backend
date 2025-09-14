<#if !ExcludeEntities?? || (ExcludeEntities?? && !ExcludeEntities?seq_contains(ClassName))>
export { [=ClassName]ListExtendedComponent } from './list/[=ModuleName]-list.component';
export { [=ClassName]DetailsExtendedComponent } from './details/[=ModuleName]-details.component';
<#if IncludeNewComponent>
export { [=ClassName]NewExtendedComponent } from './new/[=ModuleName]-new.component';
</#if>
</#if>

export { [=ClassName]ExtendedService } from './[=ModuleName].service';
