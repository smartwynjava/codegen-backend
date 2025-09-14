<#if AuthEntityList?seq_contains(ClassName?lower_case)>
@import 'src/app/admin/user-management/[=ModuleName]/list/[=ModuleName]-list.component.scss';
<#else>
@import 'src/app/entities/[=ModuleName]/list/[=ModuleName]-list.component.scss';
</#if>