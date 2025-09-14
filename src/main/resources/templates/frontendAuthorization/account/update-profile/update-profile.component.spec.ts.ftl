import { async, ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { of, throwError } from 'rxjs';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { Location } from '@angular/common';

import { TestingModule } from 'src/testing/utils';
import { [=AuthenticationTable]Service } from 'src/app/admin/user-management/[=ModuleName]';
import { UpdateProfileComponent } from './update-profile.component';
import { DateUtils } from 'src/app/common/shared';

describe('UpdateProfileComponent', () => {
  let component: UpdateProfileComponent;
  let fixture: ComponentFixture<UpdateProfileComponent>;
  let el: HTMLElement;
  let d = new Date();
  let t = DateUtils.formatDateStringToAMPM(d);
  let data = {
  		<#if UserInput??>
		[=AuthenticationFields.EmailAddress.fieldName?uncap_first]: 'emailAddress1@test.com',
		<#list Fields as key,value>
		<#if CreateUpdateFields?seq_contains(key)>
		<#if value.isPrimaryKey == false>
	    <#--  <#if AuthenticationFieldsNames?? && !AuthenticationFieldsNames?seq_contains(value.fieldName)> -->
	    <#if AuthenticationFields?? && 
	    	AuthenticationFields.IsActive.fieldName != value.fieldName &&
	    	AuthenticationFields.Password.fieldName != value.fieldName &&
	    	(!RegistrationModule || RegistrationModule && AuthenticationFields.IsEmailConfirmed.fieldName != value.fieldName) && 
	    	AuthenticationFields.EmailAddress.fieldName != value.fieldName && 
	    	!value.isPrimaryKey>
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
          UpdateProfileComponent       
        ],
        imports: [TestingModule],
        providers: [
        	[=AuthenticationTable]Service,
        ],
        schemas: [NO_ERRORS_SCHEMA]  
      }).compileComponents();
    }));
  
    beforeEach(() => {
      fixture = TestBed.createComponent(UpdateProfileComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

    it('should create', () => {
      expect(component).toBeTruthy();
    });

    it('should run #ngOnInit()', async () => {
      spyOn(component.[=AuthenticationTable?uncap_first]Service, 'getProfile').and.returnValue(of(data));
      component.ngOnInit();

      expect(component.user).toEqual(data);
      expect(component.userForm.getRawValue()).toEqual(data);
      component.userForm.enable();
      expect(component.userForm.valid).toEqual(true);
    });

    it('should run getItem and handle error response', async () => {
      spyOn(component.[=AuthenticationTable?uncap_first]Service, 'getProfile').and.returnValue(of(data));

      component.getItem();
      fixture.detectChanges();

      expect(component.user).toEqual(data);
      expect(component.userForm.getRawValue()).toEqual(data);
    });

    it('should run getItem and handle error response', async () => {
      spyOn(component.[=AuthenticationTable?uncap_first]Service, 'getProfile').and.callFake(() => {
        return throwError('error occurred');
      });
      spyOn(component.errorService, 'showError').and.returnValue();

      component.getItem();
      fixture.detectChanges();
      
      expect(component.errorService.showError).toHaveBeenCalled();
    });

    it('should run onSubmit and handle success response', async () => {
      spyOn(component.errorService, 'showError').and.returnValue();
      spyOn(component.[=AuthenticationTable?uncap_first]Service, 'updateProfile').and.returnValue(of(data));

      component.user = data;
      component.userForm.patchValue(data);
      component.userForm.enable();
      fixture.detectChanges();

      el = fixture.debugElement.query(By.css('button[name=save]')).nativeElement;
      el.click();

      expect(component.errorService.showError).toHaveBeenCalled();
      expect(component.loading).toBe(false);
    });

    it('should run onSubmit and handle error response', async () => {
      spyOn(component.errorService, 'showError').and.returnValue();
      spyOn(component.[=AuthenticationTable?uncap_first]Service, 'updateProfile').and.callFake((token) => {
        return throwError('error occurred');
      });

      component.user = data;
      component.userForm.patchValue(data);
      component.userForm.enable();
      fixture.detectChanges();

      el = fixture.debugElement.query(By.css('button[name=save]')).nativeElement;
      el.click();

      expect(component.errorService.showError).toHaveBeenCalled();
      expect(component.loading).toBe(false);
    });

    it('should navigate to root when back button is clicked', async () => {
      const router = TestBed.inject(Router);
      const location = TestBed.inject(Location);
      let navigationSpy = spyOn(router, 'navigate').and.callThrough();

      component.user = data;
      component.userForm.patchValue(data);
      component.userForm.enable();
      fixture.detectChanges();

      el = fixture.debugElement.query(By.css('button[name=back]')).nativeElement;
      el.click();
      
      let responsePromise = navigationSpy.calls.mostRecent().returnValue;
      await responsePromise;
      expect(location.path()).toBe('/');
    });

  });
 
});
