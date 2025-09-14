import { Component, OnInit, Inject } from '@angular/core';
import { [=AuthenticationTable]permissionService } from './[=ModuleName]permission.service';
import { I[=AuthenticationTable]permission } from './i[=ModuleName]permission';

import { ActivatedRoute,Router} from "@angular/router";
import { FormBuilder, FormGroup, Validators} from '@angular/forms';
import { first } from 'rxjs/operators';
import { Globals, BaseNewComponent, PickerDialogService, ErrorService } from 'src/app/common/shared';
import { MatDialogRef, MatDialog, MAT_DIALOG_DATA } from '@angular/material/dialog';

import { GlobalPermissionService } from 'src/app/core/global-permission.service';
<#if UserInput??>
import { [=AuthenticationTable]Service } from 'src/app/[=ModuleName]/index';
<#else>
import { [=AuthenticationTable]Service } from 'src/app/admin/user-management/[=ModuleName]/index';
</#if>
import { PermissionService } from '../permission/permission.service';

@Component({
  selector: 'app-[=ModuleName]permission-new',
  templateUrl: './[=ModuleName]permission-new.component.html',
  styleUrls: ['./[=ModuleName]permission-new.component.scss']
})
export class [=AuthenticationTable]permissionNewComponent extends BaseNewComponent<I[=AuthenticationTable]permission> implements OnInit {
  
    title:string = "New [=AuthenticationTable]permission";
		constructor(
			public formBuilder: FormBuilder,
			public router: Router,
			public route: ActivatedRoute,
			public dialog: MatDialog,
			public dialogRef: MatDialogRef<[=AuthenticationTable]permissionNewComponent>,
			@Inject(MAT_DIALOG_DATA) public data: any,
			public global: Globals,
			public pickerDialogService: PickerDialogService,
			public dataService: [=AuthenticationTable]permissionService,
			public errorService: ErrorService,
			public [=AuthenticationTable?uncap_first]Service: [=AuthenticationTable]Service,
			public permissionService: PermissionService,
			public globalPermissionService: GlobalPermissionService,
		) {
			super(formBuilder, router, route, dialog, dialogRef, data, global, pickerDialogService, dataService, errorService);
	  }
 
	ngOnInit() {
		this.entityName = "[=AuthenticationTable]permission";
		this.setAssociations();
		super.ngOnInit();
    this.setForm();
		this.checkPassedData();
    this.setPickerSearchListener();
  }
  
  setForm() {
    this.itemForm = this.formBuilder.group({
      revoked : [false],
      permissionId: ['', Validators.required],
      permissionDescriptiveField : [''],
      [=AuthenticationTable?uncap_first]DescriptiveField : [''],
      <#if !UserInput??>
      [=AuthenticationTable?uncap_first]Id: ['', Validators.required],
      <#elseif UserInput??>
      <#if PrimaryKeys??>
      <#list PrimaryKeys as key,value>
      <#assign fType=value?lower_case>
      <#if fType == "long" || fType == "integer" || fType == "short" || fType == "double" || fType == "boolean" || fType == "date" || fType == "string" || fType == "float" || fType == "java.sql.time">
      [=AuthenticationTable?uncap_first + key?cap_first] : ['', Validators.required],
      </#if> 
      </#list>
      </#if>
      </#if>
    });
  }
  
  setAssociations() {
  	
		this.associations = [
			{
				column: [
					<#if !UserInput??>
					{
						key: '[=AuthenticationTable?uncap_first]Id',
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
				table: '[=AuthenticationTable?uncap_first]',
				type: 'ManyToOne',
				service: this.[=AuthenticationTable?uncap_first]Service,
				descriptiveField: '[=AuthenticationTable?uncap_first]DescriptiveField',
        <#if UserInput??>
        <#if DescriptiveField?? && DescriptiveField[AuthenticationTable]?? && DescriptiveField[AuthenticationTable].description??>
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
				table: 'permission',
				type: 'ManyToOne',
				service: this.permissionService,
				descriptiveField: 'permissionDescriptiveField',
				referencedDescriptiveField: 'name',
			},
		];
		this.parentAssociations = this.associations.filter(association => {
			return (!association.isParent);
		});
	}
	
	onSubmit() {
		let userpermission = this.itemForm.getRawValue();
	  super.onSubmit(userpermission);
	}
}
