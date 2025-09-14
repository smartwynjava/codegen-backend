@import './../app/extended/core/main-nav/main-nav-mixin.component.scss';
@import './dynamic-styles.scss';
<#if false>
@import './../../projects/task-app/src/styles/base.mixin.scss';
@import './../flowable_admin/styles/admin_style.mixin.scss';
</#if>
<#if ReportingModule>
@import './reporting-mixin.scss';
</#if>

@include main-nav-mixin($fc-theme,$fontConfig);
@include main-style($fc-theme, $fontConfig);
<#if false>
@include task_app_base($fc-theme);
@include admin_style($fc-theme);
</#if>
<#if ReportingModule>
@include reporting_mixin($fc-theme, $fontConfig);
</#if>