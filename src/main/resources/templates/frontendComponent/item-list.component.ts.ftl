import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';

import { [=IEntity] } from '../[=IEntityFile]';
import { [=ClassName]Service } from '../[=ModuleName].service';
import { Router, ActivatedRoute } from '@angular/router';
<#if IncludeNewComponent>
import { [=ClassName]NewComponent } from '../new/[=ModuleName]-new.component';
</#if>
import { BaseListComponent, ListColumnType, PickerDialogService } from 'src/app/common/shared';
import { ErrorService } from 'src/app/core/services/error.service';
import { Globals } from 'src/app/core/services/globals';
<#if AuthenticationType !="none" >
import { GlobalPermissionService } from 'src/app/core/services/global-permission.service';
</#if>

<#if Relationship?has_content>
<#assign sList = [ClassName]/>
<#list Relationship as relationKey, relationValue>
<#if !sList?seq_contains(relationValue.eName)>
<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
<#if AuthEntityList?seq_contains(relationValue.eName?lower_case)>
import { [=relationValue.eName]Service } from 'src/app/admin/user-management/[=relationValue.eModuleName]/[=relationValue.eModuleName].service';
<#else>
import { [=relationValue.eName]Service } from 'src/app/entities/[=relationValue.eModuleName]/[=relationValue.eModuleName].service';
</#if>
<#assign sList = sList + [relationValue.eName]/>
</#if>
</#if>
</#list>
</#if>

@Component({
  selector: 'app-[=ModuleName]-list',
  templateUrl: './[=ModuleName]-list.component.html',
  styleUrls: ['./[=ModuleName]-list.component.scss']
})
export class [=ClassName]ListComponent extends BaseListComponent<[=IEntity]> implements OnInit {

	title = '[=ClassName]';
	constructor(
		public router: Router,
		public route: ActivatedRoute,
		public global: Globals,
		public dialog: MatDialog,
		public changeDetectorRefs: ChangeDetectorRef,
		public pickerDialogService: PickerDialogService,
		public [=ClassName?uncap_first]Service: [=ClassName]Service,
		public errorService: ErrorService,
		<#if Relationship?has_content>
		<#assign sList = [ClassName]/>
		<#list Relationship as relationKey, relationValue>
		<#if !sList?seq_contains(relationValue.eName)>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
		public [=relationValue.eName?uncap_first]Service: [=relationValue.eName]Service,
		<#assign sList = sList + [relationValue.eName]/>
		</#if>
		</#if>
		</#list>
		</#if>
		<#if AuthenticationType !="none" >
		public globalPermissionService: GlobalPermissionService,
		</#if>
	) { 
		super(router, route, dialog, global, changeDetectorRefs, pickerDialogService, [=ClassName?uncap_first]Service, errorService)
  }

	ngOnInit() {
		this.entityName = '[=ClassName]';
		this.setAssociation();
		this.setColumns();
		this.primaryKeys = [<#list PrimaryKeys as key,value>'[=key]', </#list>]
		super.ngOnInit();
	}
  
  
	setAssociation(){
  	
		this.associations = [
		<#if Relationship?has_content> 
		<#list Relationship as relationKey, relationValue>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
			{
				column: [
				    <#list relationValue.joinDetails as joinDetails>
            <#if joinDetails.joinEntityName == relationValue.eName>
            <#if joinDetails.joinColumn??>
            {
					  	key: '[=joinDetails.joinColumn]',
					  	value: undefined,
					  	referencedkey: '[=joinDetails.referenceColumn]'
					  },
					  </#if>
            </#if>
            </#list>
					  
				],
				isParent: false,
				<#if DescriptiveField[relationValue.fName]?? && DescriptiveField[relationValue.fName].description??>
				descriptiveField: '[=DescriptiveField[relationValue.fName].description?uncap_first]',
				referencedDescriptiveField: '[=DescriptiveField[relationValue.fName].fieldName]',
				</#if>
				service: this.[=relationValue.eName?uncap_first]Service,
				associatedObj: undefined,
				table: '[=relationValue.eName?uncap_first]',
				type: '[=relationValue.relation]',
				url: '[=relationValue.joinDetails[0].joinColSetFieldName]',
				listColumn: '[=relationValue.fName]',
				label: '[=relationValue.fName]',

			},
		</#if>
		</#list>
		</#if>
		];
	}
  
  	setColumns(){
  		this.columns = [
		<#list DisplayFields as key>
		<#assign value = Fields[key]>
		<#assign fType = value.fieldType?lower_case>
		<#-- to exclude the duplicate fields(join columns) -->
		<#assign isJoinColumn = false>
		<#if Relationship?has_content>
		<#list Relationship as relationKey, relationValue>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
		<#list relationValue.joinDetails as joinDetails>
	    <#if joinDetails.joinEntityName == relationValue.eName>
	    <#if joinDetails.joinColumn??>
	    <#if joinDetails.joinColumn == key>
	    <#assign isJoinColumn = true>
	    </#if>
	    </#if>
		</#if>
		</#list>
		</#if>
		</#list>
		</#if>
		<#-- to exclude the password field in case of user provided "User" table -->
		<#assign isPasswordField = false>
		<#if AuthenticationType == "database" && ClassName == AuthenticationTable>
		<#if AuthenticationFields?? && AuthenticationFields.Password.fieldName == value.fieldName>
		<#assign isPasswordField = true>
		</#if>
		</#if>
		<#if !isJoinColumn && !isPasswordField && fType != "byte[]">
    		{
				column: '[=value.fieldName]',
				searchColumn: '[=value.fieldName]',
				label: '[=value.fieldLabel]',
				sort: true,
				filter: true,
				<#if !value.isByteField && (fType == "list<string>" || fType == "list<integer>" || fType == "list<long>" || fType == "list<double>" || fType == "list<boolean>")>
                   <#if fType?contains('string')>
                       type : ListColumnType.Array,
                       subType : ListColumnType.String,

                   <#elseif fType?contains('integer') || fType?contains('long') || fType?contains('double')>
                       type : ListColumnType.Array,
                       subType : ListColumnType.Number,
                  <#elseif fType?contains('boolean')>
                        type : ListColumnType.Array,
                        subType : ListColumnType.Boolean,
                   </#if>
                </#if>
				<#if fType == "string" || fType == "uuid" || fType == "localtime" || fType == "offsettime">
				type: ListColumnType.String
				<#elseif NumericTypes?seq_contains(fType)>
				type: ListColumnType.Number
				<#elseif DateTypes?seq_contains(fType)>
				<#if fType == "localdate">
				type: ListColumnType.Date
				<#else>
				type: ListColumnType.DateTime
				</#if>
				<#elseif fType == "boolean">
				type: ListColumnType.Boolean
				<#elseif value.isByteField && fType == "list<double>">
                type: ListColumnType.NumericArray,
                <#elseif value.isByteField && (fType == "array" || fType == "char[]")>
                type: ListColumnType.Array,
                <#elseif EnumTypes?seq_contains(fType)>
                type: ListColumnType.String,
                </#if>
			},
    	</#if>
		</#list>
		<#list Relationship as relationKey, relationValue>
		<#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
			<#if DescriptiveField[relationValue.fName]??>
			{
	  			column: '[=DescriptiveField[relationValue.fName].description?uncap_first]',
				searchColumn: '[=relationValue.fName]',
				label: '[=relationValue.fName]',
				sort: true,
				filter: true,
				type: ListColumnType.String
	  		},
			</#if>
		</#if>
		</#list>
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
  <#if IncludeNewComponent>
  addNew(comp: any) {
	if(!comp){
		comp = [=ClassName]NewComponent;
	}
	super.addNew(comp);
  }
  </#if>
  
}
