package [=PackageName].domain.model;

<#if ReportingModule>
import [=PackageName].reporting.domain.model.*;
</#if>
import org.hibernate.validator.constraints.Length;
import javax.persistence.*;
import javax.validation.constraints.Email;
import javax.validation.constraints.NotNull;
import java.io.Serializable;
import java.util.Date;
import java.util.HashSet;
import java.util.Set;
import lombok.Getter;
import lombok.Setter;
import lombok.NoArgsConstructor;
import lombok.EqualsAndHashCode;

@Entity
@Table(name = "f_user")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class  UserEntity extends AbstractEntity {

	@Id
	@EqualsAndHashCode.Include()
    @Column(name = "id", nullable = false)
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    
    @Basic
    @Column(name = "user_name", nullable = false, length = 32, unique = true)
    @NotNull
    @Length(max = 32, message = "The field must be less than 32 characters")
    private String userName;
    
    <#if AuthenticationType == "database">
    @Basic
    @Column(name = "is_active", nullable = false)
    private Boolean isActive;
    
    @Basic
    @Column(name = "password", nullable = false, length = 128)
    private String password;
    
    @Basic
    @Column(name = "should_change_password_on_next_login", nullable = true)
    private Boolean shouldChangePasswordOnNextLogin;
    
    @Basic
    @Column(name = "phone_number", nullable = true, length = 32)
    private String phoneNumber;
    
    @Basic
    @Column(name = "profile_picture_id", nullable = true)
    private Long profilePictureId;
    
    @Basic
    @Column(name = "last_login_time", nullable = true)
    private Date lastLoginTime;
    
    @Basic
    @Column(name = "access_failed_count", nullable = true)
    private Integer accessFailedCount;
    
    @Basic
    @Column(name = "authentication_source", nullable = true, length = 64)
    private String authenticationSource;
    
    @Basic
    @Column(name = "is_email_confirmed", nullable = true)
    private Boolean isEmailConfirmed;
    
    @Basic
    @Column(name = "email_confirmation_code", nullable = true, length = 328)
    private String emailConfirmationCode;
    
    @Basic
    @Column(name = "is_lockout_enabled", nullable = true)
    private Boolean isLockoutEnabled;
    
    @Basic
    @Column(name = "lockout_end_date_utc", nullable = true)
    private Date lockoutEndDateUtc;
    
    @Basic
    @Column(name = "is_phone_number_confirmed", nullable = true)
    private String isPhoneNumberConfirmed;
    
    @Basic
    @Column(name = "two_factor_enabled", nullable = true)
    private Boolean isTwoFactorEnabled;
    
    @Basic
    @Column(name = "first_name", nullable = false, length = 32)
    @NotNull
    @Length(max = 32, message = "The field must be less than 32 characters")
    private String firstName;
    
    @Basic
    @Column(name = "last_name", nullable = false, length = 32)
    @NotNull
    @Length(max = 32, message = "The field must be less than 32 characters")
    private String lastName;
    
    @Basic
    @Column(name = "email_address", nullable = false, length = 256)
    @Email
    @NotNull
    @Length(max = 256, message = "The field must be less than 256 characters")
    private String emailAddress;
    
    </#if>
    <#if AuthenticationType == "oidc">
    @Basic
    @Column(name = "scim_id", nullable = false, length = 36, unique = true)
    private String scimId;
    
    </#if>
    @OneToOne(mappedBy = "user", cascade = CascadeType.ALL) 
	private UserpreferenceEntity userpreference;
	
<#if AuthenticationType == "database" || (AuthenticationType != "database" && UserOnly)>
   @OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
    private Set<UserpermissionEntity> userpermissionsSet = new HashSet<UserpermissionEntity>();

    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
    private Set<UserroleEntity> userrolesSet = new HashSet<UserroleEntity>(); 
    
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<TokenverificationEntity> tokenverificationsSet = new HashSet<TokenverificationEntity>();
	
	public void addTokenVerifications(TokenverificationEntity tokenVerification) {
		tokenverificationsSet.add(tokenVerification);
		tokenVerification.setUser(this);
	}

	public void removeTokenVerifications(TokenverificationEntity tokenVerification) {
		tokenverificationsSet.remove(tokenVerification);
		tokenVerification.setUser(null);
	}
	
    public void addUserpermissions(UserpermissionEntity userpermission) {
		userpermissionsSet.add(userpermission);
		userpermission.setUser(this);
	}

	public void removeUserpermissions(UserpermissionEntity userpermission) {
		userpermissionsSet.remove(userpermission);
		userpermission.setUser(null);
	}

	public void addUserroles(UserroleEntity userrole) {
		userrolesSet.add(userrole);
		userrole.setUser(this);
	}

	public void removeUserroles(UserroleEntity userrole) {
		userrolesSet.remove(userrole);
		userrole.setUser(null);
	}
</#if>

<#if ReportingModule>
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
  	private Set<DashboardEntity> dashboardsSet = new HashSet<DashboardEntity>(); 
  	
  	@OneToMany(mappedBy = "user",cascade = CascadeType.ALL) 
	private Set<DashboardversionEntity> dashboardversionsSet = new HashSet<DashboardversionEntity>(); 
  
  	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
  	private Set<ReportEntity> reportsSet = new HashSet<ReportEntity>(); 
  	
  	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
  	private Set<ReportversionEntity> reportversionsSet = new HashSet<ReportversionEntity>(); 
  	
  	<#if IncludeSharing>
	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
  	private Set<ReportuserEntity> reportusersSet = new HashSet<ReportuserEntity>();
  	
  	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
  	private Set<DashboarduserEntity> dashboardusersSet = new HashSet<DashboarduserEntity>(); 
	
	public void addReportusers(ReportuserEntity reportUser) {
		reportusersSet.add(reportUser);
		reportUser.setUser(this);
	}

	public void removeReportusers(ReportuserEntity reportUser) {
		reportusersSet.remove(reportUser);
		reportUser.setUser(null);
	}
	
	public void addDashboardusers(DashboarduserEntity dashboarduser) {
		dashboardusersSet.add(dashboarduser);
		dashboarduser.setUser(this);
	}

	public void removeDashboardusers(DashboarduserEntity dashboarduser) {
		dashboardusersSet.remove(dashboarduser);
		dashboarduser.setUser(null);
	}
	
	</#if>
	public void addReportversions(ReportversionEntity reportVersion) {
		reportversionsSet.add(reportVersion);
		reportVersion.setUser(this);
	}

	public void removeReportversions(ReportversionEntity reportVersion) {
		reportversionsSet.remove(reportVersion);
		reportVersion.setUser(null);
	}
	
	public void addReports(ReportEntity report) {
		reportsSet.add(report);
		report.setUser(this);
	}

	public void removeReports(ReportEntity report) {
		reportsSet.remove(report);
		report.setUser(null);
	}
	
	public void addDashboardversions(DashboardversionEntity dashboardVersion) {
		dashboardversionsSet.add(dashboardVersion);
		dashboardVersion.setUser(this);
	}

	public void removeDashboardversions(DashboardversionEntity dashboardVersion) {
		dashboardversionsSet.remove(dashboardVersion);
		dashboardVersion.setUser(null);
	}
	
	public void addDashboards(DashboardEntity dashboard) {
		dashboardsSet.add(dashboard);
		dashboard.setUser(this);
	}

	public void removeDashboards(DashboardEntity dashboard) {
		dashboardsSet.remove(dashboard);
		dashboard.setUser(null);
	}
	
</#if>
}
