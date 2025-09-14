import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { MatDialog } from '@angular/material';

import { Router, ActivatedRoute } from '@angular/router';
<#if !ExcludeUserNew>
import { UserNewComponent } from './user-new.component';
</#if>
import { BaseListComponent, Globals, ListColumnType, PickerDialogService, ErrorService } from 'src/app/common/shared';

import { IUser } from './iuser';
import { UserService } from './user.service';
import { GlobalPermissionService } from 'src/app/core/global-permission.service';

@Component({
  selector: 'app-user-list',
  templateUrl: './user-list.component.html',
  styleUrls: ['./user-list.component.scss']
})
export class UserListComponent extends BaseListComponent<IUser> implements OnInit {

	title:string = "User";
	
	constructor(
		public router: Router,
		public route: ActivatedRoute,
		public global: Globals,
		public dialog: MatDialog,
		public changeDetectorRefs: ChangeDetectorRef,
		public pickerDialogService: PickerDialogService,
		public dataService: UserService,
		public errorService: ErrorService,
		public globalPermissionService: GlobalPermissionService,
	) { 
		super(router, route, dialog, global, changeDetectorRefs, pickerDialogService, dataService, errorService)
  }

	ngOnInit() {
		this.entityName = "User";
		this.setAssociation();
		this.setColumns();
		this.primaryKeys = [ "id" ];
		super.ngOnInit();
	}
  
	setAssociation(){
  	
		this.associations = [
		];
	}
  
	setColumns(){
		this.columns = [
  		{
  			column: 'firstName',
  			label: 'firstName',
  			sort: true,
  			filter: true,
  			type: ListColumnType.String
  		},
  		{
  			column: 'lastName',
  			label: 'lastName',
  			sort: true,
  			filter: true,
  			type: ListColumnType.String
  		},
  		{
  			column: 'userName',
  			label: 'userName',
  			sort: true,
  			filter: true,
  			type: ListColumnType.String
  		},
  		{
  			column: 'id',
  			label: 'id',
  			sort: true,
  			filter: false,
  			type: ListColumnType.Number
  		},
	    <#if AuthenticationType == "oidc">
  		{
  			column: 'scimId',
  			label: 'scimId',
  			sort: true,
  			filter: true,
  			type: ListColumnType.String
  		},</#if>
  		{
  			column: 'emailAddress',
  			label: 'emailAddress',
  			sort: true,
  			filter: true,
  			type: ListColumnType.String
  		},
  		{
  			column: 'isActive',
  			label: 'isActive',
  			sort: true,
  			filter: true,
  			type: ListColumnType.Boolean
  		},
  	  	{
  			column: 'actions',
  			label: 'Actions',
  			sort: false,
  			filter: false,
  			type: ListColumnType.String
  		}
  	];
  	this.selectedColumns = this.columns;
  	this.displayedColumns = this.columns.map((obj) => { return obj.column });
	}
  
  <#if !ExcludeUserNew>
	addNew() {
		super.addNew(UserNewComponent);
	}
	
	</#if>
}
