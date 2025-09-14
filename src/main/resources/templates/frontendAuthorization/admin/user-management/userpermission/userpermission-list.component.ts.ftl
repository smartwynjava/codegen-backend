import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import {MatDialog, MatDialogRef, MAT_DIALOG_DATA} from '@angular/material';

import { I[=AuthenticationTable]permission } from './i[=ModuleName]permission';
import { [=AuthenticationTable]permissionService } from './[=ModuleName]permission.service';
import { Router, ActivatedRoute } from '@angular/router';
import { [=AuthenticationTable]permissionNewComponent} from './[=ModuleName]permission-new.component';
import { BaseListComponent, Globals, IListColumn, ListColumnType, PickerDialogService, ErrorService } from 'src/app/common/shared';
import { GlobalPermissionService } from 'src/app/core/global-permission.service';

<#if UserInput??>
import { [=AuthenticationTable]Service } from 'src/app/[=ModuleName]/index';
<#else>
import { [=AuthenticationTable]Service } from 'src/app/admin/user-management/[=ModuleName]/index';
</#if>
import { PermissionService } from '../permission/permission.service';

@Component({
  selector: 'app-[=ModuleName]permission-list',
  templateUrl: './[=ModuleName]permission-list.component.html',
  styleUrls: ['./[=ModuleName]permission-list.component.scss']
})
export class [=AuthenticationTable]permissionListComponent extends BaseListComponent<I[=AuthenticationTable]permission> implements OnInit {

	title:string = "[=AuthenticationTable]permission";
	
	constructor(
		public router: Router,
		public route: ActivatedRoute,
		public global: Globals,
		public dialog: MatDialog,
		public changeDetectorRefs: ChangeDetectorRef,
		public pickerDialogService: PickerDialogService,
		public dataService: [=AuthenticationTable]permissionService,
		public errorService: ErrorService,
		public [=AuthenticationTable?uncap_first]Service: [=AuthenticationTable]Service,
		public permissionService: PermissionService,
		public globalPermissionService: GlobalPermissionService,
	) { 
		super(router, route, dialog, global, changeDetectorRefs, pickerDialogService, dataService, errorService)
  }

	ngOnInit() {
		this.entityName = "[=AuthenticationTable]permission";
		this.setAssociation();
		this.setColumns();
		<#if !UserInput??>
		this.primaryKeys = [ "permissionId", "userId" ]
		<#else>
		this.primaryKeys = [ "permissionId", <#list PrimaryKeys as key,value>"[=AuthenticationTable?uncap_first + key?cap_first]", </#list>]
		</#if>
		super.ngOnInit();
	}
  
	setAssociation(){
  	
		this.associations = [
			{
				column: [
					<#if !UserInput??>
					{
						key: 'userId',
						value: undefined,
						referencedkey: 'id'
					},
					<#elseif UserInput??>
					<#if PrimaryKeys??>
					<#list PrimaryKeys as key,value>
					<#assign fType=value?lower_case>
		      <#if fType == "long" || fType == "integer" || fType == "short" || fType == "double" || fType == "boolean" || fType == "date" || fType == "string" || fType == "float" || fType == "java.sql.time">
		      {
						key: '[=AuthenticationTable?uncap_first + key?cap_first]',
						value: undefined,
						referencedkey: '[=key]'
					},
					</#if>
					</#list>
					</#if>
					</#if>				  
				],
				isParent: false,
  			descriptiveField: '[=AuthenticationTable?uncap_first]DescriptiveField',
				<#if UserInput??>
				<#if DescriptiveField?? && DescriptiveField[AuthenticationTable]??>
				referencedDescriptiveField: '[=DescriptiveField[AuthenticationTable].fieldName]',
        <#else>
        <#if AuthenticationFields??>
  			<#list AuthenticationFields as authKey,authValue>
  			<#if authKey== "UserName">
				referencedDescriptiveField: '[=authValue.fieldName]',
    		</#if>
    		</#list>
    		</#if>
				</#if>
				<#elseif !UserInput??>
				referencedDescriptiveField: 'userName',
				</#if>
				service: this.[=AuthenticationTable?uncap_first]Service,
				associatedObj: undefined,
				table: '[=AuthenticationTable?uncap_first]',
				type: 'ManyToOne'
			},
			{
				column: [
                	{
						key: 'permissionId',
						value: undefined,
						referencedkey: 'id'
					},  
				],
				isParent: false,
				descriptiveField: 'permissionDescriptiveField',
				referencedDescriptiveField: 'name',
				service: this.permissionService,
				associatedObj: undefined,
				table: 'permission',
				type: 'ManyToOne'
			},
		];
	}
  
	setColumns(){
		this.columns = [
			{
	  		column: '[=AuthenticationTable]',
				label: '[=AuthenticationTable]',
				sort: false,
				filter: false,
				type: ListColumnType.Boolean
	  	},
			{
	  		column: 'Permission',
				label: 'Permission',
				sort: false,
				filter: false,
				type: ListColumnType.Boolean
	  	},
	  	{
        column: 'revoked',
        label: 'revoked',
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
  
	addNew() {
		super.addNew([=AuthenticationTable]permissionNewComponent);
	}
  
}
