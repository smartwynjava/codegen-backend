import { async, ComponentFixture, TestBed } from '@angular/core/testing';
import { NO_ERRORS_SCHEMA } from '@angular/core';
import { MAT_DIALOG_DATA } from '@angular/material/dialog';

import { TestingModule, EntryComponents } from 'src/testing/utils';
import { [=ClassName]ExtendedService, [=ClassName]NewExtendedComponent } from '../';
<#if AuthEntityList?seq_contains(ClassName?lower_case)>
import { [=IEntity] } from 'src/app/admin/user-management/[=ModuleName]';
<#else>
import { [=IEntity] } from 'src/app/entities/[=ModuleName]';
</#if>
import { NewComponent, FieldsComp } from 'src/app/common/general-components';

describe('[=ClassName]NewExtendedComponent', () => {
  let component: [=ClassName]NewExtendedComponent;
  let fixture: ComponentFixture<[=ClassName]NewExtendedComponent>;
  
  let el: HTMLElement;

  describe('Unit tests', () => {
    beforeEach(async(() => {
      TestBed.configureTestingModule({
        declarations: [
          [=ClassName]NewExtendedComponent,
            NewComponent,
            FieldsComp
        ],
        imports: [TestingModule],
        providers: [
          [=ClassName]ExtendedService,
          { provide: MAT_DIALOG_DATA, useValue: {} }
        ],
        schemas: [NO_ERRORS_SCHEMA] 
      }).compileComponents();
    }));

    beforeEach(() => {
      fixture = TestBed.createComponent([=ClassName]NewExtendedComponent);
      component = fixture.componentInstance;
      fixture.detectChanges();
    });

    
  })

  describe('Integration tests', () => {

    describe('', () => {
      beforeEach(async(() => {
        TestBed.configureTestingModule({
          declarations: [
            [=ClassName]NewExtendedComponent,
            NewComponent,
            FieldsComp
          ].concat(EntryComponents),
          imports: [TestingModule],
          providers: [
            [=ClassName]ExtendedService,
            { provide: MAT_DIALOG_DATA, useValue: {} }
          ]
        });
      }));
  
      beforeEach(() => {
        fixture = TestBed.createComponent([=ClassName]NewExtendedComponent);
        component = fixture.componentInstance;
        fixture.detectChanges();
      });

    })

  })
  
});