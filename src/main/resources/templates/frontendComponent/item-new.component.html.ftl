<fc-general-new
  [fields]="fields"
  [itemForm]="itemForm"
  [parentAssociations]="parentAssociations"
  <#if AuthenticationType !="none" >[IsCreatePermission]="IsCreatePermission"</#if>
  [loading]="loading"
  [title]="title"
  (onPickerScroll)="onPickerScroll($event)"
  (onSelectAssociation)="selectAssociation($event)"
  (onBack)="onCancel()"
  (onSubmit)="onSubmit()"
>
</fc-general-new>