import { NgModule } from '@angular/core';

import { ForgotPasswordComponent } from './forgot-password/forgot-password.component';
import { ResetPasswordComponent } from './reset-password/reset-password.component';
import { UpdatePasswordComponent } from './update-password/update-password.component';
import { UpdateProfileComponent } from './update-profile/update-profile.component';
<#if RegistrationModule>
import { RegisterComponent } from 'src/app/account/register/register.component';
import { ConfirmEmailComponent } from 'src/app/account/confirm-email/confirm-email.component';
import { RegisterCompleteComponent } from 'src/app/account/register/register-complete/register-complete.component';
</#if>
import { SharedModule } from 'src/app/common/shared';
import { routingModule } from './account.routing';

@NgModule({
  declarations: [
		ForgotPasswordComponent,
		UpdatePasswordComponent,
		ResetPasswordComponent,
		UpdateProfileComponent,
		<#if RegistrationModule>
		RegisterComponent,
		ConfirmEmailComponent,
		RegisterCompleteComponent,</#if>
  ],
  exports: [
		ForgotPasswordComponent,
		UpdatePasswordComponent,
		ResetPasswordComponent,
		UpdateProfileComponent,
		<#if RegistrationModule>
		RegisterComponent,
		ConfirmEmailComponent,
		RegisterCompleteComponent,</#if>
  ],
  imports: [
    routingModule,
    SharedModule
  ]
})
export class AccountModule { }
