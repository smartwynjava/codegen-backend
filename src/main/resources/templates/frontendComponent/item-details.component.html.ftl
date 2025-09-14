<section class="spinner-container" *ngIf="loading">
  <mat-spinner></mat-spinner>
</section>
<div *ngIf="item" class="list-container">
  <fc-general-details 
  	[fields]="fields"
  	[itemForm]="itemForm"
  	[parentAssociations]="parentAssociations"
    [childAssociations]="childAssociations"
    <#if AuthenticationType !="none" >[IsUpdatePermission]="IsUpdatePermission"</#if>
    [loading]="loading"
    [title]="title"
    [idParam]="idParam"
    (onPickerScroll)="onPickerScroll($event)"
    (onSelectAssociation)="selectAssociation($event)"
    (onDownloadFile)="downloadFile($event)"
    (openChildDetails)="openChildDetails($event)" (onBack)="onBack()"
    (onSubmit)="onSubmit()"
  >
  </fc-general-details>
</div>