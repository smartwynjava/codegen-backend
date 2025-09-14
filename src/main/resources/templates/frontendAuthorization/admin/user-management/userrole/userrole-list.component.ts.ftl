import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import {MatDialog, MatDialogRef, MAT_DIALOG_DATA} from '@angular/material';

import { I[=AuthenticationTable]role } from './i[=ModuleName]role';
import { [=AuthenticationTable]roleService } from './[=ModuleName]role.service';
import { Router, ActivatedRoute } from '@angular/router';
import { [=AuthenticationTable]roleNewComponent} from './[=ModuleName]role-new.component';
import { BaseListComponent, Globals, IListColumn, ListColumnType, PickerDialogService, ErrorService } from 'src/app/common/shared';
import { GlobalPermissionService } from 'src/app/core/global-permission.service';

<#if UserInput??>
import { [=AuthenticationTable]Service } from 'src/app/[=ModuleName]/index';
<#else>
import { [=AuthenticationTable]Service } from 'src/app/admin/user-management/[=ModuleName]/index';
</#if>
import { RoleService } from '../role/role.service';

@Component({
  selector: 'app-[=ModuleName]role-list',
  templateUrl: './[=ModuleName]role-list.component.html',
  styleUrls: ['./[=ModuleName]role-list.component.scss']
})
export class [=AuthenticationTable]roleListComponent extends BaseListComponent<I[=AuthenticationTable]role> implements OnInit {

  title:string = "[=AuthenticationTable]role";
  
  constructor(
    public router: Router,
    public route: ActivatedRoute,
    public global: Globals,
    public dialog: MatDialog,
    public changeDetectorRefs: ChangeDetectorRef,
    public pickerDialogService: PickerDialogService,
    public dataService: [=AuthenticationTable]roleService,
    public errorService: ErrorService,
    public [=AuthenticationTable?uncap_first]Service: [=AuthenticationTable]Service,
    public roleService: RoleService,
    public globalPermissionService: GlobalPermissionService,
  ) { 
    super(router, route, dialog, global, changeDetectorRefs, pickerDialogService, dataService, errorService)
  }

  ngOnInit() {
    this.entityName = "[=AuthenticationTable]role";
    this.setAssociation();
    this.setColumns();
    <#if !UserInput??>
    this.primaryKeys = [ "roleId", "userId" ]
    <#else>
    this.primaryKeys = [ "roleId", <#list PrimaryKeys as key,value>"[=AuthenticationTable?uncap_first + key?cap_first]", </#list>]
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
            value: '',
            referencedkey: 'id'
          },
          <#elseif UserInput??>
          <#if PrimaryKeys??>
          <#list PrimaryKeys as key,value>
          <#assign fType=value?lower_case>
          <#if fType == "long" || fType == "integer" || fType == "short" || fType == "double" || fType == "boolean" || fType == "date" || fType == "string" || fType == "float" || fType == "java.sql.time">
          {
            key: '[=AuthenticationTable?uncap_first + key?cap_first]',
            value: '',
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
            key: 'roleId',
            value: '',
            referencedkey: 'id'
          },  
        ],
        isParent: false,
        descriptiveField: 'roleDescriptiveField',
        referencedDescriptiveField: 'displayName',
        service: this.roleService,
        associatedObj: undefined,
        table: 'role',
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
          column: 'Role',
        label: 'Role',
        sort: false,
        filter: false,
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
    super.addNew([=AuthenticationTable]roleNewComponent);
  }
  
}
