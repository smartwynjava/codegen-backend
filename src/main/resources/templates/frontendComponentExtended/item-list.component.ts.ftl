import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';

import { Router, ActivatedRoute } from '@angular/router';

import { [=ClassName]ExtendedService } from '../[=ModuleName].service';
<#if IncludeNewComponent>
import { [=ClassName]NewExtendedComponent } from '../new/[=ModuleName]-new.component';
</#if>
import { PickerDialogService } from 'src/app/common/shared';
import { ErrorService } from 'src/app/core/services/error.service';
import { Globals } from 'src/app/core/services/globals';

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
import { [=ClassName]ListComponent } from 'src/app/admin/user-management/[=ModuleName]/index';
<#else>
import { [=ClassName]ListComponent } from 'src/app/entities/[=ModuleName]/index';
</#if>

@Component({
  selector: 'app-[=ModuleName]-list',
  templateUrl: './[=ModuleName]-list.component.html',
  styleUrls: ['./[=ModuleName]-list.component.scss']
})
export class [=ClassName]ListExtendedComponent extends [=ClassName]ListComponent implements OnInit {

	title:string = "[=ClassName]";
	constructor(
		public router: Router,
		public route: ActivatedRoute,
		public global: Globals,
		public dialog: MatDialog,
		public changeDetectorRefs: ChangeDetectorRef,
		public pickerDialogService: PickerDialogService,
		public [=ClassName?uncap_first]Service: [=ClassName]ExtendedService,
		public errorService: ErrorService,
		<#if Relationship?has_content>
		<#assign sList = [ClassName]/>
		<#list Relationship as relationKey, relationValue>
		<#if !sList?seq_contains(relationValue.eName)>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
		public [=relationValue.eName?uncap_first]Service: [=relationValue.eName]ExtendedService,
		<#assign sList = sList + [relationValue.eName]/>
		</#if>
		</#if>
		</#list>
		</#if>
		<#if AuthenticationType !="none" >
		public globalPermissionService: GlobalPermissionService,
		</#if>
	) { 
		super(router, route, global, dialog, changeDetectorRefs, pickerDialogService, [=ClassName?uncap_first]Service, errorService,
		<#if Relationship?has_content>
		<#assign sList = [ClassName]/>
		<#list Relationship as relationKey, relationValue>
		<#if !sList?seq_contains(relationValue.eName)>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
		[=relationValue.eName?uncap_first]Service,
		<#assign sList = sList + [relationValue.eName]/>
		</#if>
		</#if>
		</#list>
		</#if>
		<#if AuthenticationType !="none" >
		globalPermissionService,
		</#if>)
  }

	ngOnInit() {
		super.ngOnInit();
	}
  
  <#if IncludeNewComponent>
	addNew() {
		super.addNew([=ClassName]NewExtendedComponent);
	}</#if>
  
}
