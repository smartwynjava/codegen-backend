import { async, ComponentFixture, TestBed } from '@angular/core/testing';
import { NO_ERRORS_SCHEMA } from '@angular/core';

import { TestingModule } from 'src/testing/utils';
import { [=AuthenticationTable]ExtendedService } from 'src/app/extended/admin/user-management/[=ModuleName]';
import { UpdateProfileExtendedComponent } from './update-profile.component';
import { DateUtils } from 'src/app/common/shared';

describe('UpdateProfileExtendedComponent', () => {
  let component: UpdateProfileExtendedComponent;
  let fixture: ComponentFixture<UpdateProfileExtendedComponent>;
  let el: HTMLElement;
    
let d = new Date();
  let t = DateUtils.formatDateStringToAMPM(d);
  let data = {
  <#if UserInput??>
		<#list AuthenticationFields as authKey,authValue>
		<#if Fields[authValue.fieldName]?? &&  Fields[authValue.fieldName].isPrimaryKey == false>
		<#if authKey == "UserName">
		[=authValue.fieldName?uncap_first]: '[=authValue.fieldName?uncap_first]',
	  	<#elseif authKey == "EmailAddress">
		[=authValue.fieldName?uncap_first]: 'emailAddress1@test.com',
	  	</#if>
		</#if>
		</#list>
	
		<#list Fields as key,value>
		<#if CreateUpdateFields?seq_contains(key)>
		<#if value.isPrimaryKey == false>
	    <#if AuthenticationFieldsNames?? && !AuthenticationFieldsNames?seq_contains(value.fieldName)>
		<#assign fieldType = value.fieldType?lower_case>
		<#if DateTypes?seq_contains(fieldType)>
	    [=key]: d,
	      <#if fieldType == "localdatetime" || fieldType =="offsetdatetime">
	    [=key]Time: t,
	      </#if>
	    <#elseif fieldType == "boolean">
	    [=key]: true,
	    <#elseif fieldType == "string">              
	    [=key]: '[=key]1',
	    <#elseif fieldType == "localtime" || fieldType == "offsettime">              
	    [=key]: t,
	    <#elseif NumericTypes?seq_contains(fieldType)>              
	    [=key]: 1,
	    </#if> 
	    </#if>
	    </#if>
	    </#if>
		</#list>
		<#else>
		emailAddress: 'emailAddress1@test.com',
	    firstName: 'firstName1',
	    lastName: 'lastName1',
	    phoneNumber: 'phoneNumber1',
	    userName: 'userName1',
		</#if>
  };
  
  describe('Unit Tests', () => {
    beforeEach(async(() => {
      TestBed.configureTestingModule({
        declarations: [
          UpdateProfileExtendedComponent       
        ],
        imports: [TestingModule],
        providers: [
        	[=AuthenticationTable]ExtendedService,
        ],
        schemas: [NO_ERRORS_SCHEMA]  
      }).compileComponents();
    }));
  
    beforeEach(() => {
      fixture = TestBed.createComponent(UpdateProfileExtendedComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

  });
 
});
