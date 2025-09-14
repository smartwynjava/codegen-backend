<mat-toolbar class="fc-tool-bar" color="primary" <#if AuthenticationType != "none">*ngIf="authenticationService.token"</#if>>
  <figure class="logo">
    <img src="../../../../assets/images/logo.png" alt="logo" />
  </figure>
  <button mat-icon-button class="menu-button" type="button" aria-label="Toggle sidenav" (click)="drawer.toggle()">
    <i class="material-icons">menu</i>
  </button>
  <figure class="mob-logo">
    <img src="../../../../assets/images/logo.png" alt="logo" />
  </figure>
  <span class="example-spacer" *ngIf="!(isSmallDevice$ | async)"></span>
  <span>
    <span [matMenuTriggerFor]="menu" class="profile-menu" <#if AuthenticationType != "none">*ngIf="authenticationService.token"</#if>>
      <mat-icon>account_circle</mat-icon>
      <#if AuthenticationType != "none"><span>{{username}}</span></#if>
    </span>
    <mat-menu #menu="matMenu">
    	<span *ngFor="let theme of themes">
          <button mat-menu-item (click)="changeTheme(theme, true)">{{theme}}</button>
      </span>
	  	<#if AuthenticationType != "none">
      <button mat-menu-item routerLink="/update-password">
        <mat-icon class="menu-item">vpn_key</mat-icon>
        &nbsp; Update Password
      </button>
      <button mat-menu-item routerLink="/update-profile">
        <mat-icon class="menu-item">person</mat-icon>
        &nbsp; Update Profile</button>
      <button mat-menu-item (click)="logout()">
        <mat-icon color="warn" class="menu-item">power_settings_new</mat-icon>
        &nbsp; Logout
      </button>
			</#if>
		</mat-menu>
  </span>
</mat-toolbar>
<mat-sidenav-container [ngClass]="<#if AuthenticationType != "none">{'sidenav-container': authenticationService.token, 'full-page': !authenticationService.token}<#else>'sidenav-container'</#if>">
  <mat-sidenav <#if AuthenticationType != "none">*ngIf="authenticationService.token"</#if> #drawer class="sidenav" fixedInViewport="true"
    [attr.role]="(isSmallDevice$ | async) ? 'dialog' : 'navigation'"
    [mode]="(isSmallDevice$ | async) ? 'over' : 'side'"
    [opened]="!(isSmallDevice$ | async)">

    <mat-nav-list class="nav-list">
      <a mat-list-item class="sidenav-list-item" routerLinkActive="active"  [routerLink]="['/dashboard']"><i class="material-icons">home</i> &nbsp;{{'MainNav.Home' | translate }}</a>
      
      <#if Internationalization>
      <mat-expansion-panel class="expansion-panel">
        <mat-expansion-panel-header class="subnav-header">
          <i class="material-icons">
            g_translate
            </i> &nbsp;{{'MainNav.Language' | translate}}
        </mat-expansion-panel-header>

        <mat-nav-list class="subnav">
          <mat-radio-group class="radio-group" [(ngModel)]="selectedLanguage">
            <mat-radio-button class="radio-button" *ngFor="let lang of translate.getLangs()"
              (click)="switchLanguage(lang)" [value]="lang">
             {{lang | translate}}
            </mat-radio-button>
          </mat-radio-group>

        </mat-nav-list>
      </mat-expansion-panel>
      </#if>

      <mat-expansion-panel class="expansion-panel">
        <mat-expansion-panel-header class="subnav-header">
          <i class="material-icons">
            dvr
            </i> &nbsp;{{'MainNav.Entities' | translate }}
        </mat-expansion-panel-header>

        <mat-nav-list class="subnav">

          <ng-container *ngFor="let entity of entityList">
            <a <#if AuthenticationType != "none">*ngIf="permissions[entity]"</#if> mat-list-item class="mat-sub-list-item" [class.active]="isActive(entity)" [routerLink]="[entity]">
             {{entity}}
            </a>
          </ng-container>

        </mat-nav-list>
      </mat-expansion-panel>
      <#if ProcessManagement>
       <mat-expansion-panel class="expansion-panel" *ngIf="permissions['access-task']">
         <mat-expansion-panel-header class="subnav-header">
           <i class="material-icons">
             swap_horizontal_circle
           </i> &nbsp; Processes
         </mat-expansion-panel-header>
         <mat-nav-list class="subnav">
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/processes','all']">All</a>
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/processes','running']">Open</a>
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/processes','completed']">Completed</a>
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/processes','all']">For me</a>
         </mat-nav-list>
       </mat-expansion-panel>
 
       <mat-expansion-panel class="expansion-panel" *ngIf="permissions['access-task']">
         <mat-expansion-panel-header class="subnav-header">
           <i class="material-icons">
             assignment
           </i> &nbsp;{{'MainNav.Task.Tasks' | translate }}
         </mat-expansion-panel-header>
         <mat-nav-list class="subnav">
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/tasks','all']">All</a>
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/tasks','involved']">For me</a>
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/tasks','candidate']">Candidate</a>
           <a mat-list-item class="mat-sub-list-item" [routerLink]="['/task-app/tasks','assignee']">Assignee</a>
         </mat-nav-list>
       </mat-expansion-panel>
       </#if>
	 

			<mat-expansion-panel class="expansion-panel" <#if AuthenticationType != "none">*ngIf="permissions['showTools']"</#if>>
        <mat-expansion-panel-header class="subnav-header">
          <i class="material-icons">
            build
          </i> &nbsp;{{'MainNav.Tools' | translate }}
        </mat-expansion-panel-header>

        <mat-nav-list class="subnav">
          
          <#if ReportingModule>
          	<mat-expansion-panel class="expansion-panel" *ngIf="permissions['showReport']">
	            <mat-expansion-panel-header class="subnav-header">
	              &nbsp;{{'MainNav.AdhocReports' | translate }}
	            </mat-expansion-panel-header>
	
	            <mat-nav-list class="subnav">
	
	              <a mat-list-item class="sidenav-sub-list-item" routerLinkActive="active" [routerLink]="'/reporting/schema'"> Generate Schema </a>
	              <a mat-list-item class="sidenav-sub-list-item" routerLinkActive="active" [routerLink]="'/reporting/myreports'"> My Reports </a>
	              <a mat-list-item class="sidenav-sub-list-item" routerLinkActive="active" [routerLink]="'/reporting/dashboard'"> My Dashboards </a>
	
	            </mat-nav-list>
	          </mat-expansion-panel>
          </#if>
          <#if EmailModule>
          <mat-expansion-panel class="expansion-panel"<#if AuthenticationType != "none"> *ngIf="permissions['showEmail']"</#if>>
            <mat-expansion-panel-header class="subnav-header">
              {{'MainNav.Email.Title' | translate }}
            </mat-expansion-panel-header>

            <mat-nav-list class="subnav">

              <a mat-list-item class="mat-sub-list-item" <#if AuthenticationType != "none">*ngIf="permissions['email']"</#if>
                routerLink="email/emailtemplate">{{'MainNav.Email.EmailTemplate' | translate }}
              </a>
              <a mat-list-item class="mat-sub-list-item" <#if AuthenticationType != "none">*ngIf="permissions['emailvariable']"</#if>
                routerLink="email/emailvariable">{{'MainNav.Email.EmailVariables' | translate }}
              </a>
              <a mat-list-item class="mat-sub-list-item" <#if AuthenticationType != "none">*ngIf="permissions['datasource']"</#if>
                routerLink="email/datasource">{{'MainNav.Email.DataSource' | translate }}
              </a>

            </mat-nav-list>
          </mat-expansion-panel>
          
          </#if>
          <#if SchedulerModule>
          <mat-expansion-panel class="expansion-panel" <#if AuthenticationType != "none">*ngIf="permissions['showScheduler']"</#if>>
            <mat-expansion-panel-header class="subnav-header">
              {{'MainNav.JobScheduling.Title' | translate }}
            </mat-expansion-panel-header>

            <mat-nav-list class="subnav">

              <a mat-list-item class="mat-sub-list-item" routerLinkActive="active" [routerLink]="['scheduler/jobs']" <#if AuthenticationType != "none">*ngIf="permissions['jobdetails']"</#if>>{{'MainNav.JobScheduling.Jobs' | translate }}
              </a>
              <a mat-list-item class="mat-sub-list-item" routerLinkActive="active" [routerLink]="['scheduler/executingJobs']" <#if AuthenticationType != "none">*ngIf="permissions['jobdetails']"</#if>>{{'MainNav.JobScheduling.ExecutingJobs' 
                | translate }} </a>
              <a mat-list-item class="mat-sub-list-item" routerLinkActive="active" [routerLink]="['scheduler/triggers']" <#if AuthenticationType != "none">*ngIf="permissions['triggerdetails']"</#if>>{{'MainNav.JobScheduling.Triggers' | 
                translate }} </a>
              <a mat-list-item class="mat-sub-list-item" routerLinkActive="active" [routerLink]="['scheduler/executionHistory']" <#if AuthenticationType != "none">*ngIf="permissions['jobdetails']"</#if>>{{'MainNav.JobScheduling.ExecutionHistory' 
                | translate }} </a>

            </mat-nav-list>
          </mat-expansion-panel>
          </#if>
        </mat-nav-list>
      </mat-expansion-panel>
      
      <mat-expansion-panel class="expansion-panel">
        <mat-expansion-panel-header class="subnav-header">
          <i class="material-icons">
            account_box
            </i> &nbsp;{{'MainNav.Administration' | translate }}
        </mat-expansion-panel-header>

        <#if AuthenticationType != "none">
        <mat-expansion-panel class="expansion-panel">
          <mat-expansion-panel-header class="subnav-header">
            {{'MainNav.AccessMgmt' | translate }}
          </mat-expansion-panel-header>

          <mat-nav-list class="subnav">
	          <ng-container *ngFor="let entity of authEntityList">
	            <a *ngIf="permissions[entity]" mat-list-item class="mat-sub-list-item" [class.active]="isActive('url')" [routerLink]="[entity]">
	             {{entity}}
	            </a>
	          </ng-container>
          </mat-nav-list>
        </mat-expansion-panel>
        </#if>
        <#if History>
		<a mat-list-item class="sidenav-list-item" routerLinkActive="active" [routerLink]="['entityHistory']" *ngIf="permissions['ENTITYHISTORY']">{{'MainNav.EntityHistory' | translate }}
        </a>
		</#if>
		<#if AuditTrail>
		<a mat-list-item class="sidenav-list-item" routerLinkActive="active" [routerLink] ="['apiHistory']" *ngIf="permissions['AUDITTRAIL']">{{'MainNav.APiHistory' | translate }}
        </a>
        </#if>
         <#if ProcessAdminApp>
         <mat-expansion-panel class="expansion-panel" *ngIf="permissions['access-admin']">
           <mat-expansion-panel-header class="subnav-header">
             {{'MainNav.ProcessAdmin.Title' | translate }}
           </mat-expansion-panel-header>
 
           <a mat-list-item class="mat-sub-list-item"
             href="/#/flowable-admin/engine">{{'MainNav.ProcessAdmin.ConfigurationEngine' | translate }} </a>
           <!-- Process Engine -->
           <mat-expansion-panel class="expansion-panel">
 
             <mat-expansion-panel-header class="subnav-header">
               {{'MainNav.ProcessAdmin.ProcessEngine' | translate }}
             </mat-expansion-panel-header>
 
             <mat-nav-list class="subnav">
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/deployments">{{'MainNav.ProcessAdmin.Deployments'|translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/process-definitions">{{'MainNav.ProcessAdmin.Definitions'|translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/process-instances">{{'MainNav.ProcessAdmin.Instances'|translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/tasks">{{'MainNav.ProcessAdmin.Tasks' |translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/jobs">{{'MainNav.ProcessAdmin.Jobs' |translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/event-subscriptions">{{'MainNav.ProcessAdmin.EventSubscriptions'|translate }}
               </a>
             </mat-nav-list>
  
           </mat-expansion-panel>
 
           <!-- App engine -->
           <mat-expansion-panel class="expansion-panel">
 
             <mat-expansion-panel-header class="subnav-header">
               {{'MainNav.ProcessAdmin.AppEngine' | translate }}
             </mat-expansion-panel-header>
 
             <mat-nav-list class="subnav">
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/app-deployments">{{'MainNav.ProcessAdmin.Deployments'|translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/app-definitions">{{'MainNav.ProcessAdmin.Definitions'|translate }} </a>
             </mat-nav-list>
 
           </mat-expansion-panel>
 
           <!-- Form engine -->
           <mat-expansion-panel class="expansion-panel">
 
             <mat-expansion-panel-header class="subnav-header">
               {{'MainNav.ProcessAdmin.FormEngine' | translate }}
             </mat-expansion-panel-header>
 
             <mat-nav-list class="subnav">
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/form-deployments">{{'MainNav.ProcessAdmin.Deployments'|translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/form-definitions">{{'MainNav.ProcessAdmin.Definitions'|translate }} </a>
               <a mat-list-item class="mat-sub-list-item"
                 href="/#/flowable-admin/form-instances">{{'MainNav.ProcessAdmin.Instances'|translate }} </a>
             </mat-nav-list>
 
           </mat-expansion-panel>
 
         </mat-expansion-panel>
         </#if>
      </mat-expansion-panel>
			<a mat-list-item class="sidenav-list-item" routerLink="swagger-ui">
        <i class="material-icons">
          settings
        </i> &nbsp;{{'MainNav.API' | translate }}</a>
    </mat-nav-list>
  </mat-sidenav>
  <mat-sidenav-content #navContent class="fc-sidenav-content">
    <#if ProcessManagement>
    <!-- container to load angularjs app for process admin app -->
    <div ng-view></div></#if>
    <!-- main content container start  -->
    <router-outlet></router-outlet>
    <!-- main content container Ends -->
  </mat-sidenav-content>
</mat-sidenav-container>