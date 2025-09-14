import { Component, OnInit, Inject } from '@angular/core';
import { [=ClassName]ExtendedService } from '../[=ModuleName].service';

import { ActivatedRoute,Router } from "@angular/router";
import { FormBuilder } from '@angular/forms';
import { PickerDialogService } from 'src/app/common/shared';
import { ErrorService } from 'src/app/core/services/error.service';
import { MatDialogRef, MatDialog, MAT_DIALOG_DATA } from '@angular/material/dialog';

<#if Relationship?has_content>
<#assign sList = [ClassName]/>
<#list Relationship as relationKey, relationValue>
<#if !sList?seq_contains(relationValue.eName)>
<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
<#if AuthEntityList?seq_contains(relationValue.eName?lower_case)>
import { [=relationValue.eName]ExtendedService } from 'src/app/extended/admin/user-management/[=relationValue.eModuleName]/[=relationValue.eModuleName].service';
<#else>
import { [=relationValue.eName]ExtendedService } from 'src/app/extended/entities/[=relationValue.eModuleName]/[=relationValue.eModuleName].service';
</#if>
<#assign sList = sList + [relationValue.eName]/>
</#if>
</#if>
</#list>
</#if>
<#if AuthenticationType !="none" >
import { GlobalPermissionService } from 'src/app/core/services/global-permission.service';
</#if>

<#if AuthEntityList?seq_contains(ClassName?lower_case)>
import { [=ClassName]NewComponent } from 'src/app/admin/user-management/[=ModuleName]/index';
<#else>
import { [=ClassName]NewComponent } from 'src/app/entities/[=ModuleName]/index';
</#if>

@Component({
  selector: 'app-[=ModuleName]-new',
  templateUrl: './[=ModuleName]-new.component.html',
  styleUrls: ['./[=ModuleName]-new.component.scss']
})
export class [=ClassName]NewExtendedComponent extends [=ClassName]NewComponent implements OnInit {
  
    title:string = "New [=ClassName]";
	constructor(
		public formBuilder: FormBuilder,
		public router: Router,
		public route: ActivatedRoute,
		public dialog: MatDialog,
		public dialogRef: MatDialogRef<[=ClassName]NewComponent>,
		@Inject(MAT_DIALOG_DATA) public data: any,
		public pickerDialogService: PickerDialogService,
		public [=ClassName?uncap_first]ExtendedService: [=ClassName]ExtendedService,
		public errorService: ErrorService,
		<#if Relationship?has_content>
		<#assign sList = [ClassName]/>
		<#list Relationship as relationKey, relationValue>
		<#if !sList?seq_contains(relationValue.eName)>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
		public [=relationValue.eName?uncap_first]ExtendedService: [=relationValue.eName]ExtendedService,
		<#assign sList = sList + [relationValue.eName]/>
		</#if>
		</#if>
		</#list>
		</#if>
		<#if AuthenticationType !="none" >
		public globalPermissionService: GlobalPermissionService,
		</#if>
	) {
		super(formBuilder, router, route, dialog, dialogRef, data, pickerDialogService, [=ClassName?uncap_first]ExtendedService, errorService,
		<#if Relationship?has_content>
		<#assign sList = [ClassName]/>
		<#list Relationship as relationKey, relationValue>
		<#if !sList?seq_contains(relationValue.eName)>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
		[=relationValue.eName?uncap_first]ExtendedService,
		<#assign sList = sList + [relationValue.eName]/>
		</#if>
		</#if>
		</#list>
		</#if>
		<#if AuthenticationType !="none" >
		globalPermissionService,
		</#if>
		);
	}
 
	ngOnInit() {
		super.ngOnInit();
  }
     
}
