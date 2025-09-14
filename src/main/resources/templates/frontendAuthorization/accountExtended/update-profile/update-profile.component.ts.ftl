import { Component, OnInit } from '@angular/core';
import { FormBuilder } from '@angular/forms';

import { ErrorService } from 'src/app/core/services/error.service';

import { [=AuthenticationTable]ExtendedService } from 'src/app/extended/admin/user-management/[=ModuleName]/index';
import { TranslateService } from '@ngx-translate/core';
import { Router } from '@angular/router';
import { UpdateProfileComponent } from 'src/app/account/update-profile/update-profile.component';

@Component({
	selector: 'app-update-profile',
	templateUrl: './update-profile.component.html',
	styleUrls: ['./update-profile.component.scss']
})
export class UpdateProfileExtendedComponent extends UpdateProfileComponent implements OnInit {

	constructor(
		public formBuilder: FormBuilder,
		public [=AuthenticationTable?uncap_first]Service: [=AuthenticationTable]ExtendedService,
		public errorService: ErrorService,
		public translate: TranslateService,
		public router: Router,
	) {
		super( formBuilder, [=AuthenticationTable?uncap_first]Service, errorService, translate, router)
	}

}
