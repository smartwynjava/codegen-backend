<#if AuthEntityList?seq_contains(ClassName?lower_case)>
@import 'src/app/admin/user-management/[=ModuleName]/new/[=ModuleName]-new.component.scss';
<#else>
@import 'src/app/entities/[=ModuleName]/new/[=ModuleName]-new.component.scss';
</#if>