import { async, ComponentFixture, TestBed } from '@angular/core/testing';
import { By } from '@angular/platform-browser';
import { of } from 'rxjs';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { Router } from '@angular/router';
import { RouterTestingModule } from '@angular/router/testing';
import { Location } from '@angular/common';

import { TestingModule, EntryComponents } from 'src/testing/utils';
import { [=IEntity], [=ClassName]Service, [=ClassName]DetailsComponent, [=ClassName]ListComponent } from '../';
import { DateUtils } from 'src/app/common/shared';
import { ListComponent, DetailsComponent, FieldsComp } from 'src/app/common/general-components';

describe('[=ClassName]DetailsComponent', () => {
  let component: [=ClassName]DetailsComponent;
  let fixture: ComponentFixture<[=ClassName]DetailsComponent>;
  let el: HTMLElement;
  
  let d = new Date();
  let t = DateUtils.formatDateStringToAMPM(d);
  
  let relationData: any = {
  	<#if Relationship?has_content>
    <#list Relationship as relationKey, relationValue>
    <#if relationValue.relation == "ManyToOne" || (relationValue.relation == "OneToOne" && relationValue.isParent == false)>
    <#list relationValue.joinDetails as joinDetails>
    <#if joinDetails.joinEntityName == relationValue.eName>
    <#if joinDetails.joinColumn??>
    <#if !Fields[joinDetails.joinColumn]?? && !(DescriptiveField[relationValue.fName]?? && (joinDetails.joinColumn == relationValue.eName?uncap_first + DescriptiveField[relationValue.fName].fieldName?cap_first ))>
      <#assign jcType = joinDetails.joinColumnType?lower_case>
      <#if DateTypes?seq_contains(jcType)>           
    [=joinDetails.joinColumn]: d,
      <#elseif jcType == "boolean">
    [=joinDetails.joinColumn]: true,
      <#elseif jcType == "string" || jcType == "uuid">
    [=joinDetails.joinColumn]: '[=joinDetails.joinColumn]1',
      <#elseif jcType == "localtime" || jcType == "offsettime">
    [=joinDetails.joinColumn]: t,
      <#elseif NumericTypes?seq_contains(jcType)>              
    [=joinDetails.joinColumn]: 1,
      </#if>
    </#if>
    </#if>
    </#if>
    </#list>
    <#assign dField=DescriptiveField[relationValue.fName]>
    <#if dField?? && dField.description??>
    <#assign dfType = dField.fieldType?lower_case>
      <#if DateTypes?seq_contains(dfType)>
    [=dField.description?uncap_first]: d,
      <#elseif dfType == "boolean">
    [=dField.description?uncap_first]: true,
      <#elseif dfType == "string" || dfType == "uuid">
    [=dField.description?uncap_first]: '[=dField.fieldName]1',
      <#elseif dfType == "localtime" || dfType == "offsettime">
    [=dField.description?uncap_first]: t,
      <#elseif NumericTypes?seq_contains(dfType)>              
    [=dField.description?uncap_first]: 1,
      </#if>
    </#if>
    </#if>
    </#list>
    </#if>
  }
  let data:[=IEntity] = {
    <#list Fields as key, value>
      <#-- to exclude the password field in case of user provided "User" table -->
      <#assign isPasswordField = false>
      <#if AuthenticationType == "database" && ClassName == AuthenticationTable>  
        <#if AuthenticationFields?? && AuthenticationFields.Password.fieldName == value.fieldName>
      <#assign isPasswordField = true>
      </#if>
      </#if>
    <#if !isPasswordField>
    <#assign fieldType=value.fieldType?lower_case>
    <#if DateTypes?seq_contains(fieldType)>
    [=key]: d,
      <#if fieldType == "localdatetime" || fieldType =="offsetdatetime">
    [=key]Time: t,
      </#if>
    <#elseif fieldType == "boolean">
    [=key]: true,
    <#elseif fieldType == "string" || fieldType == "uuid">              
    [=key]: '[=key]1',
    <#elseif fieldType == "localtime" || fieldType == "offsettime">              
    [=key]: t,
    <#elseif NumericTypes?seq_contains(fieldType)>              
    [=key]: 1,
    <#elseif value.isByteField && fieldType == "list<double>">
    [=key]:[],
    <#elseif value.isByteField && (fieldType == "array" || fieldType == "char[]")>
     [=key]:[],
    <#elseif fieldType == "byte[]">
     [=key]:null,
     [=key]FileSource:null,
     isFileUpdated:false,
    </#if> 
    </#if> 
    </#list>
    ... relationData
  };
  
  describe('Unit Tests', () => {
    beforeEach(async(() => {
      TestBed.configureTestingModule({
        declarations: [
          [=ClassName]DetailsComponent,
          DetailsComponent
        ],
        imports: [TestingModule],
        providers: [
          [=ClassName]Service,
        ],
        schemas: [NO_ERRORS_SCHEMA]  
      }).compileComponents();
    }));
  
    beforeEach(() => {
      fixture = TestBed.createComponent([=ClassName]DetailsComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

    it('should create', () => {
      expect(component).toBeTruthy();
    });

    it('should run #ngOnInit()', async () => {
      spyOn(component.dataService, 'getById').and.returnValue(of(data));
      component.ngOnInit();
      fixture.detectChanges();
      expect(component.item).toEqual(data);
      expect(component.itemForm.getRawValue()).toEqual(data);
      component.itemForm.enable();
      expect(component.itemForm.valid).toEqual(true);
      expect(component.title.length).toBeGreaterThan(0);
      expect(component.associations).toBeDefined();
      expect(component.childAssociations).toBeDefined();
      expect(component.parentAssociations).toBeDefined();
    });

    it('should run #onSubmit()', async () => {
      component.item = data;
      component.itemForm.patchValue(data);
      component.itemForm.enable();
      fixture.detectChanges();

      spyOn(component, 'onSubmit').and.returnValue();
      el = fixture.debugElement.query(By.css('button[name=save]')).nativeElement;
      el.click();

      expect(component.onSubmit).toHaveBeenCalled();
    });

    it('should call the back', async () => {
      component.item = data;
      fixture.detectChanges();

      spyOn(component, 'onBack').and.returnValue();
      el = fixture.debugElement.query(By.css('button[name=back]')).nativeElement;
      el.click();
      
      expect(component.onBack).toHaveBeenCalled();
    });

  });
  
  describe('Integration Tests', () => {
    beforeEach(async(() => {

      TestBed.configureTestingModule({
        declarations: [
          [=ClassName]DetailsComponent,
          [=ClassName]ListComponent,
          DetailsComponent,
          ListComponent,
          FieldsComp
        ].concat(EntryComponents),
        imports: [
          TestingModule,
          RouterTestingModule.withRoutes([
            { path: '[=FrontendUrlPath]', component: [=ClassName]DetailsComponent },
            { path: '[=FrontendUrlPath]/:id', component: [=ClassName]ListComponent }
          ])
        ],
        providers: [
          [=ClassName]Service
        ]

      }).compileComponents();
    }));

    beforeEach(() => {
      fixture = TestBed.createComponent([=ClassName]DetailsComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

    it('should create', () => {
      expect(component).toBeTruthy();
    });

    it('should run #ngOnInit()', async () => {
      spyOn(component.dataService, 'getById').and.returnValue(of(data));

      component.ngOnInit();

      expect(component.item).toEqual(data);
      expect(component.itemForm.getRawValue()).toEqual(data);
      component.itemForm.enable();
      expect(component.itemForm.valid).toEqual(true);
      expect(component.title.length).toBeGreaterThan(0);
      expect(component.associations).toBeDefined();
      expect(component.childAssociations).toBeDefined();
      expect(component.parentAssociations).toBeDefined();
    });

    it('should update the record and notify the user', async () => {
      spyOn(component.errorService, 'showError').and.returnValue();

      component.item = data;
      component.itemForm.patchValue(data);
      component.itemForm.enable();
      fixture.detectChanges();

      spyOn(component.dataService, 'update').and.returnValue(of(data));
      el = fixture.debugElement.query(By.css('button[name=save]')).nativeElement;
      el.click();

      expect(component.errorService.showError).toHaveBeenCalled();

    });

    it('should go back to list component when back button is clicked', async () => {
      const router = TestBed.inject(Router);
      const location = TestBed.inject(Location);
      let navigationSpy = spyOn(router, 'navigateByUrl').and.callThrough();

      component.item = data;
      fixture.detectChanges();
      el = fixture.debugElement.query(By.css('button[name=back]')).nativeElement;
      el.click();

      let responsePromise = navigationSpy.calls.mostRecent().returnValue;
      await responsePromise;
      expect(location.path()).toBe('/[=FrontendUrlPath]');

    });

  });
  
});
