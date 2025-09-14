import { async, ComponentFixture, TestBed } from '@angular/core/testing';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { RouterTestingModule } from '@angular/router/testing';
import { DetailsComponent, ListComponent, FieldsComp } from 'src/app/common/general-components';

import { TestingModule, EntryComponents } from 'src/testing/utils';
import { [=ClassName]ExtendedService, [=ClassName]DetailsExtendedComponent, [=ClassName]ListExtendedComponent } from '../';
<#if AuthEntityList?seq_contains(ClassName?lower_case)>
import { [=IEntity] } from 'src/app/admin/user-management/[=ModuleName]';
<#else>
import { [=IEntity] } from 'src/app/entities/[=ModuleName]';
</#if>
describe('[=ClassName]DetailsExtendedComponent', () => {
  let component: [=ClassName]DetailsExtendedComponent;
  let fixture: ComponentFixture<[=ClassName]DetailsExtendedComponent>;
  let el: HTMLElement;
  
  describe('Unit Tests', () => {
    beforeEach(async(() => {
      TestBed.configureTestingModule({
        declarations: [
          [=ClassName]DetailsExtendedComponent,
          DetailsComponent
        ],
        imports: [TestingModule],
        providers: [
          [=ClassName]ExtendedService,
        ],
        schemas: [NO_ERRORS_SCHEMA]  
      }).compileComponents();
    }));
  
    beforeEach(() => {
      fixture = TestBed.createComponent([=ClassName]DetailsExtendedComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

  });
  
  describe('Integration Tests', () => {
    beforeEach(async(() => {

      TestBed.configureTestingModule({
        declarations: [
          [=ClassName]DetailsExtendedComponent,
          [=ClassName]ListExtendedComponent,
          DetailsComponent,
          ListComponent,
          FieldsComp
        ].concat(EntryComponents),
        imports: [
          TestingModule,
          RouterTestingModule.withRoutes([
            { path: '[=FrontendUrlPath]', component: [=ClassName]DetailsExtendedComponent },
            { path: '[=FrontendUrlPath]/:id', component: [=ClassName]ListExtendedComponent }
          ])
        ],
        providers: [
          [=ClassName]ExtendedService
        ]

      }).compileComponents();
    }));

    beforeEach(() => {
      fixture = TestBed.createComponent([=ClassName]DetailsExtendedComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

  });
  
});
