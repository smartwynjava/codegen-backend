package com.fastcode.domain.model;

import org.hibernate.validator.constraints.Length;

import lombok.EqualsAndHashCode;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import javax.persistence.*;
import javax.validation.constraints.Email;
import javax.validation.constraints.NotNull;

import java.util.Date;
import java.util.HashSet;
import java.util.Set;

@Entity
@Table(name = "User", schema = "sample")
@Getter @Setter
@EqualsAndHashCode(onlyExplicitlyIncluded = true)
@NoArgsConstructor
public class UserEntity extends AbstractEntity {
	
	
//	@Override
//	public int hashCode() {
//		final int prime = 31;
//		int result = super.hashCode();
//		result = prime * result + ((id == null) ? 0 : id.hashCode());
//		return result;
//	}
//
//	@Override
//    public boolean equals(Object o) {
//        if (this == o) return true;
// 
//        if (!(o instanceof UserEntity))
//            return false;
// 
//        UserEntity other = (UserEntity) o;
// 
//        return id != null &&
//               id.equals(other.getId());
//    }

	@Id
	@EqualsAndHashCode.Include()
	@Column(name = "Id", nullable = false)
	@GeneratedValue(strategy = GenerationType.IDENTITY)
	private Long id;

	@Basic
	@Column(name = "FirstName", nullable = false, length = 32)
	@NotNull
	@Length(max = 32, message = "The field must be less than 32 characters")
	private String firstName;

	@Basic
	@Column(name = "LastName", nullable = false, length = 32)
	@NotNull
	@Length(max = 32, message = "The field must be less than 32 characters")
	private String lastName;

	@Basic
	@Column(name = "EmailAddress", nullable = false, length = 256)
	@Email
	@NotNull
	@Length(max = 256, message = "The field must be less than 256 characters")
	private String emailAddress;

	@Basic
	@Column(name = "userName", nullable = false, length =255)
	private String userName;

//	@Basic
//	@Column(name = "Tenant", nullable = false, length = 32)
//	@Length(max = 32, message = "The field must be less than 32 characters")
//	private String tenant;

	@Basic
	@Column(name = "IsActive", nullable = false)
	private Boolean isActive;

	@Basic
	@Column(name = "Password", nullable = false, length = 128)
	private String password;

//	@Basic
//	@Column(name = "PasswordResetCode", nullable = true, length = 328)
//	private String passwordResetCode;
//
//	@Basic
//	@Column(name = "PasswordTokenExpiration", nullable = true)
//	private Date passwordTokenExpiration;

	@Basic
	@Column(name = "ShouldChangePasswordOnNextLogin", nullable = true)
	private Boolean shouldChangePasswordOnNextLogin;

	@Basic
	@Column(name = "PhoneNumber", nullable = true, length = 32)
	private String phoneNumber;

	@Basic
	@Column(name = "ProfilePictureId", nullable = true)
	private Long profilePictureId;

	@Basic
	@Column(name = "LastLoginTime", nullable = true)
	private Date lastLoginTime;

	@Basic
	@Column(name = "AccessFailedCount", nullable = true)
	private Integer accessFailedCount;

	@Basic
	@Column(name = "AuthenticationSource", nullable = true, length = 64)
	private String authenticationSource;

	@Basic
	@Column(name = "IsEmailConfirmed", nullable = true)
	private Boolean isEmailConfirmed;

	@Basic
	@Column(name = "EmailConfirmationCode", nullable = true, length = 328)
	private String emailConfirmationCode;

	@Basic
	@Column(name = "IsLockoutEnabled", nullable = true)
	private Boolean isLockoutEnabled;

	@Basic
	@Column(name = "LockoutEndDateUtc", nullable = true)
	private Date lockoutEndDateUtc;

	@Basic
	@Column(name = "IsPhoneNumberConfirmed", nullable = true)
	private String isPhoneNumberConfirmed;

	@Basic
	@Column(name = "TwoFactorEnabled", nullable = true)
	private Boolean isTwoFactorEnabled;
	
	@Basic
	@Column(name = "CreatedAt", nullable = true)
	private Date createdAt;
	
	@ManyToOne
	@JoinColumn(name = "tenantId")
	private OrganizationEntity organization;
	
//	@Basic
//	@Column(name = "AccountVerificationToken", nullable = true, length = 328)
//	private String accountVerificationToken;
//	
//	@Basic
//	@Column(name = "AccountVerificationToken", nullable = true)
//	private Date accountVerficationTokenExpiration;

//	@OneToOne(mappedBy = "user", cascade = CascadeType.ALL)
//	private CoderUserInfoEntity coderUserInfo;
	
	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<UserpermissionEntity> userpermissionSet = new HashSet<UserpermissionEntity>();

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<UserroleEntity> userroleSet = new HashSet<UserroleEntity>(); 

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<WorkspaceEntity> workspace = new HashSet<WorkspaceEntity>();

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<AppsEntity> apps = new HashSet<AppsEntity>();

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<ApplicationuserEntity> applicationuserSet = new HashSet<ApplicationuserEntity>();

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<WorkspaceuserEntity> workspaceuserSet = new HashSet<WorkspaceuserEntity>(); 

	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<GitAccountEntity> gitAccount = new HashSet<GitAccountEntity>();
	
	@OneToMany(mappedBy = "user", cascade = CascadeType.ALL) 
	private Set<TokenverificationEntity> tokenverificationSet = new HashSet<TokenverificationEntity>();
	
	public void addTokenVerification(TokenverificationEntity tokenVerification) {
		tokenverificationSet.add(tokenVerification);
		tokenVerification.setUser(this);
	}

	public void removeTokenVerificationEntity(TokenverificationEntity tokenVerification) {
		tokenverificationSet.remove(tokenVerification);
		tokenVerification.setUser(null);
	}

	public void addUserpermission(UserpermissionEntity userpermission) {
		userpermissionSet.add(userpermission);
		userpermission.setUser(this);
	}

	public void removeUserpermission(UserpermissionEntity userpermission) {
		userpermissionSet.remove(userpermission);
		userpermission.setUser(null);
	}

	public void addUserrole(UserroleEntity userrole) {
		userroleSet.add(userrole);
		userrole.setUser(this);
	}

	public void removeUserrole(UserroleEntity userrole) {
		userroleSet.remove(userrole);
		userrole.setUser(null);
	}
	
	public void addWorkspace(WorkspaceEntity workspaceEntity) {
		workspace.add(workspaceEntity);
		workspaceEntity.setUser(this);
	}

	public void removeWorkspace(UserroleEntity userrole) {
		userroleSet.remove(userrole);
		userrole.setUser(null);
	}
	
	public void addApplicationuser(ApplicationuserEntity applicationuser) {
		applicationuserSet.add(applicationuser);
		applicationuser.setUser(this);
	}

	public void removeApplicationuser(ApplicationuserEntity applicationuser) {
		applicationuserSet.remove(applicationuser);
		applicationuser.setUser(null);
	}

	public void addWorkspaceuser(WorkspaceuserEntity workspaceuser) {
		workspaceuserSet.add(workspaceuser);
		workspaceuser.setUser(this);
	}

	public void removeWorkspaceuser(WorkspaceuserEntity workspaceuser) {
		workspaceuserSet.remove(workspaceuser);
		workspaceuser.setUser(null);
	}
	
	public void addApps(AppsEntity appsEntity) {
		apps.add(appsEntity);
		appsEntity.setUser(this);
	}

	public void removeApps(AppsEntity appsEntity) {
		apps.remove(appsEntity);
		appsEntity.setUser(null);
	}
	
	public void addGitAccount(GitAccountEntity gitAccountEntity) {
		gitAccount.add(gitAccountEntity);
		gitAccountEntity.setUser(this);
	}

	public void removeGitAccount(GitAccountEntity gitAccountEntity) {
		gitAccount.remove(gitAccountEntity);
		gitAccountEntity.setUser(null);
	}

}
