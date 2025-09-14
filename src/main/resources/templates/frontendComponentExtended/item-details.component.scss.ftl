<#if AuthEntityList?seq_contains(ClassName?lower_case)>
@import 'src/app/admin/user-management/[=ModuleName]/details/[=ModuleName]-details.component.scss';
<#else>
@import 'src/app/entities/[=ModuleName]/details/[=ModuleName]-details.component.scss';
</#if>