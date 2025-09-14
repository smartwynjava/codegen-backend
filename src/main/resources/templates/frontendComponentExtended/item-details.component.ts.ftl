import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from "@angular/router";
import { FormBuilder } from '@angular/forms';
import { MatDialog } from '@angular/material/dialog';

import { [=ClassName]ExtendedService } from '../[=ModuleName].service';

import { PickerDialogService } from 'src/app/common/shared';
import { ErrorService } from 'src/app/core/services/error.service';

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
import { [=ClassName]DetailsComponent } from 'src/app/admin/user-management/[=ModuleName]/index';
<#else>
import { [=ClassName]DetailsComponent } from 'src/app/entities/[=ModuleName]/index';
</#if>

@Component({
  selector: 'app-[=ModuleName]-details',
  templateUrl: './[=ModuleName]-details.component.html',
  styleUrls: ['./[=ModuleName]-details.component.scss']
})
export class [=ClassName]DetailsExtendedComponent extends [=ClassName]DetailsComponent implements OnInit {
	title:string='[=ClassName]';
	parentUrl:string='[=ApiPath?lower_case]';
	//roles: IRole[];  
	constructor(
		public formBuilder: FormBuilder,
		public router: Router,
		public route: ActivatedRoute,
		public dialog: MatDialog,
		public [=ClassName?uncap_first]ExtendedService: [=ClassName]ExtendedService,
		public pickerDialogService: PickerDialogService,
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
		super(formBuilder, router, route, dialog, [=ClassName?uncap_first]ExtendedService, pickerDialogService, errorService,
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
		</#if>);
  }

	ngOnInit() {
		super.ngOnInit();
  }
  
}
