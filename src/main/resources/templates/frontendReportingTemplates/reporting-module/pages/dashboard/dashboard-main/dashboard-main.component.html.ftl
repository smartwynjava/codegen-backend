<#if IncludeSharing>
<mat-tab-group>
  <mat-tab label="{{'REPORTING.LABELS.DASHBOARD.MY' | translate}}">
    <app-manage-dashboards></app-manage-dashboards>
  </mat-tab>
  <mat-tab label="{{'REPORTING.LABELS.DASHBOARD.SHARED' | translate}}">
    <app-shared-dashboards></app-shared-dashboards>
  </mat-tab>
</mat-tab-group>
<#else>
<div class="top-breadcrumb title">
  <h3 class="template-title">{{'REPORTING.LABELS.DASHBOARD.MY' | translate}}</h3>
</div>
<app-manage-dashboards></app-manage-dashboards>
</#if>