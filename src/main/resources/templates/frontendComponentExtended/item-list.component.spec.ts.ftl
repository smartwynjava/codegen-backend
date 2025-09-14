import { async, ComponentFixture, TestBed } from '@angular/core/testing';
import { ChangeDetectorRef, NO_ERRORS_SCHEMA } from '@angular/core';
import { RouterTestingModule } from '@angular/router/testing';

import { EntryComponents, TestingModule } from 'src/testing/utils';
import { [=ClassName]ExtendedService, [=ClassName]DetailsExtendedComponent, [=ClassName]ListExtendedComponent<#if IncludeNewComponent>, [=ClassName]NewExtendedComponent</#if> } from '../';
<#if AuthEntityList?seq_contains(ClassName?lower_case)>
import { [=IEntity] } from 'src/app/admin/user-management/[=ModuleName]';
<#else>
import { [=IEntity] } from 'src/app/entities/[=ModuleName]';
</#if>
import { ListFiltersComponent, ServiceUtils } from 'src/app/common/shared';
import { ListComponent, DetailsComponent, NewComponent, FieldsComp } from 'src/app/common/general-components';

describe('[=ClassName]ListExtendedComponent', () => {
  let fixture: ComponentFixture<[=ClassName]ListExtendedComponent>;
  let component: [=ClassName]ListExtendedComponent;
  let el: HTMLElement;

  describe('Unit tests', () => {
  
    beforeEach(async(() => {
      
      TestBed.configureTestingModule({
        declarations: [
          [=ClassName]ListExtendedComponent,
          ListComponent
        ],
        imports: [TestingModule],
        providers: [
          [=ClassName]ExtendedService,      
          ChangeDetectorRef,
        ],
        schemas: [NO_ERRORS_SCHEMA]   
      }).compileComponents();

    }));
    
    beforeEach(() => {
      fixture = TestBed.createComponent([=ClassName]ListExtendedComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });
  
  });
  
  describe('Integration tests', () => {

    beforeEach(async(() => {

      TestBed.configureTestingModule({
        declarations: [
          [=ClassName]ListExtendedComponent,
          <#if IncludeNewComponent>
          [=ClassName]NewExtendedComponent,
          NewComponent,
          </#if>
          [=ClassName]DetailsExtendedComponent,
          ListComponent,
          DetailsComponent,
          FieldsComp
        ].concat(EntryComponents),
        imports: [
          TestingModule,
          RouterTestingModule.withRoutes([
            { path: '[=FrontendUrlPath]', component: [=ClassName]ListExtendedComponent },
            { path: '[=FrontendUrlPath]/:id', component: [=ClassName]DetailsExtendedComponent }
          ])
        ],
        providers: [
          [=ClassName]ExtendedService,
          ChangeDetectorRef,
        ]

      }).compileComponents();

    }));

    beforeEach(() => {
      fixture = TestBed.createComponent([=ClassName]ListExtendedComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

    

  });
        
});
