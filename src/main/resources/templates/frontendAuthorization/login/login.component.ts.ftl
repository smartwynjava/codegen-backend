import { Component, OnInit } from '@angular/core';
import { ActivatedRoute, Router } from '@angular/router';
<#if AuthenticationType != "oidc"> 
import { FormBuilder, FormGroup, Validators, ValidationErrors, ValidatorFn } from '@angular/forms';
import { ILogin } from './ilogin';
</#if>
import { AuthenticationService } from 'src/app/core/services/authentication.service';
<#if RegistrationModule>
import { RegisterService } from 'src/app/account/register/register.service';
import { ErrorService } from 'src/app/core/services/error.service';
</#if>
    
@Component({
  selector: 'app-login',
  templateUrl: './login.component.html',
  styleUrls: ['./login.component.scss']
})
export class LoginComponent implements OnInit {
	<#if AuthenticationType != "oidc"> 
  itemForm: FormGroup;
  errorMessage = '';
  iLogin: ILogin = {} as ILogin;
  loading = false;
  submitted = false;
  </#if>
  returnUrl: string = 'dashboard';
  constructor(
	<#if AuthenticationType != "oidc"> 
    public formBuilder: FormBuilder,
  	</#if>
    public route: ActivatedRoute,
    public router: Router,
    public authenticationService: AuthenticationService,
	<#if RegistrationModule>
    public registerService: RegisterService,
    public errorService: ErrorService,</#if>
  ) { }

  ngOnInit() {
  
    <#if AuthenticationType != "oidc"> 
    this.setForm();
    </#if>
    this.returnUrl = 'dashboard';
    if (this.route.snapshot.queryParams) {
      this.returnUrl = this.route.snapshot.queryParams['returnUrl'] || 'dashboard';
    }

    if(this.authenticationService.token){
      if (!this.authenticationService.isTokenExpired(this.authenticationService.token)) {
        this.router.navigate([this.returnUrl]);
        return;
      }
      else {
        this.authenticationService.logout();
      }
    }
  }
	<#if AuthenticationType == "oidc"> 
  onSubmit() {
    this.authenticationService.login();
  }
  <#else>
  setForm(){
  	this.itemForm = this.formBuilder.group({
      userName: ['', Validators.required],
      password: ['', Validators.required]     
    }, { validators: this.validateEmailAndPassword });
  }
  // convenience getter for easy access to form fields
  get f() { return this.itemForm.controls; }
  validateEmailAndPassword: ValidationErrors = (control: FormGroup): ValidationErrors | null => {
    const name = control.get('userName');
    const alterEgo = control.get('password');
    return null;
  };

  onSubmit() {
    this.submitted = true;

    this.iLogin.userName = this.itemForm.value.userName;
    this.iLogin.password = this.itemForm.value.password;

    this.loading = true;
    this.authenticationService.login(this.iLogin)
      .subscribe(
        res => {
          this.loading = false;
          if (res.status === 'EmailNotConfirmed'){
            this.itemForm.setErrors({ emailNotConfirmedError: true });
          } else {
            this.authenticationService.permissionsChange.next();
            this.authenticationService.getProfile();
            this.router.navigate([this.returnUrl]);
          }
        },
        error => {
          this.itemForm.setErrors({ passwordUserNameError: true });
          this.loading = false;
        });
  }
  onBack(): void {
    this.router.navigate(['/']);
  }
  
	<#if RegistrationModule>
	resendConfirmation() {
		this.registerService.resendVerificationEmail(this.itemForm.get(['userName'])?.value, location.origin).subscribe(res => {
			this.errorService.showError('Verification link sent. Check your email.');
		});
	}
	</#if>
	</#if>

}
