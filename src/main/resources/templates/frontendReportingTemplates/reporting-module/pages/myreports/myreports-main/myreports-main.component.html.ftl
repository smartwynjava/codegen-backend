<#if IncludeSharing>
<mat-tab-group class="full-page">
  <mat-tab label="{{'REPORTING.LABELS.REPORT.MY' | translate}}">
    <app-myreports></app-myreports>
  </mat-tab>
  <mat-tab label="{{'REPORTING.LABELS.REPORT.SHARED' | translate}}">
    <app-shared-reports></app-shared-reports>
  </mat-tab>
</mat-tab-group>
<#else>
<div class="top-breadcrumb title">
  <h3 class="template-title">{{'REPORTING.LABELS.REPORT.MY' | translate}}</h3>
</div>
<app-myreports></app-myreports>
</#if>
