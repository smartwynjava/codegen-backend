import { Component, OnInit, ChangeDetectorRef } from '@angular/core';
import { MatDialog } from '@angular/material/dialog';
import { TranslateService } from '@ngx-translate/core';

import { IEmailVariable } from './iemail-variable';
import { EmailVariableService } from './email-variable.service';
import { Router, ActivatedRoute } from '@angular/router';
import { EmailVariableNewComponent } from './email-variable-new.component';
import { EmailVariablTypeService } from './email-variable.type.service';
import { EmailTemplateService } from '../email-template.service';
import { BaseListComponent, ConfirmDialogComponent, IListColumn, ISearchField, ListColumnType, operatorType, PickerDialogService, ServiceUtils } from 'src/app/common/shared';
import { Globals } from 'src/app/core/services/globals';
import { ErrorService } from 'src/app/core/services/error.service';
<#if AuthenticationType != "none">
import { GlobalPermissionService } from 'src/app/core/services/global-permission.service';
</#if>

@Component({
	selector: 'app-email-variable-list',
	templateUrl: './email-variable-list.component.html',
	styleUrls: ['./email-variable-list.component.scss']
})
export class EmailVariableListComponent extends BaseListComponent<IEmailVariable> implements OnInit {

	title: string = this.translate.instant('EMAIL-EDITOR.EMAIL-VARIABLE.TITLE');

	columns: IListColumn[] = [
		{
			column: 'propertyName',
			label: this.translate.instant('EMAIL-EDITOR.EMAIL-VARIABLE.FIELDS.PROPERTY-NAME'),
			sort: true,
			filter: true,
			type: ListColumnType.String
		},
		{
			column: 'propertyType',
			label: this.translate.instant('EMAIL-EDITOR.EMAIL-VARIABLE.FIELDS.PROPERTY-TYPE'),
			sort: true,
			filter: true,
			type: ListColumnType.String
		},
		{
			column: 'defaultValue',
			label: this.translate.instant('EMAIL-EDITOR.EMAIL-VARIABLE.FIELDS.PROPERTY-TYPE'),
			sort: true,
			filter: true,
			type: ListColumnType.String
		},
		{
			column: 'actions',
			label: this.translate.instant('EMAIL-GENERAL.ACTIONS.ACTIONS'),
			sort: false,
			filter: false,
			type: ListColumnType.String
		}
	];

	selectedColumns = this.columns;
	displayedColumns: string[] = this.columns.map((obj) => { return obj.column });


	entityName: string = 'EmailVariable';
	
	constructor(
		public router: Router,
		public route: ActivatedRoute,
		public global: Globals,
		public dialog: MatDialog,
		public changeDetectorRefs: ChangeDetectorRef,
		public pickerDialogService: PickerDialogService,
		public emailvariableService: EmailVariableService,
		public variableTypedataService: EmailVariablTypeService,
		public errorService: ErrorService,
		private translate: TranslateService,
		public emailService: EmailTemplateService,<#if AuthenticationType != "none">
	    public globalPermissionService: GlobalPermissionService</#if>
	) {
		super(router, route, dialog, global, changeDetectorRefs, pickerDialogService, emailvariableService, errorService)
	}

	ngOnInit() {
		this.setAssociation();
		this.primaryKeys = ["id"];
		super.ngOnInit();
		this.url = "email/emailvariable"
	}
	setAssociation() {

		this.associations = [
		];
	}

	addNew() {
		super.addNew(EmailVariableNewComponent);
	}

	delete(item: IEmailVariable): void {
		let data = {
			confirmationType: "delete"
		}
	
		this.deleteDialogRef = this.dialog.open(ConfirmDialogComponent, {
			disableClose: true,
			data: data
		});
	
		this.deleteDialogRef.afterClosed().subscribe(action => {
			if (action) {
				this.emailvariableService.getMergeFieldMapping(item.id).subscribe(mapping => {
					if(mapping.length > 0) {
            let templates = "";
            mapping.forEach((mapping, index) => {
              templates = `${index + 1}. ${mapping.emailTemplate.templateName}<br>`;
            });

						this.deleteDialogRef = this.dialog.open(ConfirmDialogComponent, {
							disableClose: true,
							data: {
								title: this.translate.instant('EMAIL-EDITOR.INFORMATION'),
								action: this.translate.instant('EMAIL-GENERAL.ACTIONS.OK'),
								message: this.translate.instant('EMAIL-EDITOR.EMAIL-VARIABLE.ERRORS.DELETE-WITH-TEMPLATE', 
                  {
                    propertyName: item.propertyName,
                    templates: templates
                  })
							}
						});
					} else {
						super.deleteItem(item);
					}
				});
			}
		});
	}


	/**
	 * Calls service method to delete item.
	 * @param item Item to be deleted.
	 */
	deleteItem(item: IEmailVariable) {
		let id = ServiceUtils.encodeIdByObject(item, this.primaryKeys);
		this.dataService.delete(id).subscribe(result => {
			if (result) {
				alert(this.translate.instant('EMAIL-EDITOR.DATA-SOURCE.ERRORS.DELETE'));
			} else {
				let r = result;
				const index: number = this.items.findIndex(x => ServiceUtils.encodeIdByObject(x, this.primaryKeys) == id);
				if (index !== -1) {
					this.items.splice(index, 1);
					this.items = [...this.items];
					this.changeDetectorRefs.detectChanges();
				}
			}
		}, error => {
		});
	}

}
