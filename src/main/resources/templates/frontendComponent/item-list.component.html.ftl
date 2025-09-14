<fc-general-list <#if AuthenticationType !="none" >[IsCreatePermission]="IsCreatePermission" [IsDeletePermission]="IsDeletePermission"</#if> [items]="items"
	[selectedColumns]="selectedColumns" [displayedColumns]="displayedColumns" [title]="title"
	[isLoadingResults]="isLoadingResults" [selectedAssociation]="selectedAssociation"
	(onOpenDetails)="openDetails($event)" (onTableScroll)="onTableScroll()" (onSearch)="applyFilter($event)"
	(onDelete)="delete($event)" (onBack)="back()" (onAddNew)="addNew(null)">
</fc-general-list>