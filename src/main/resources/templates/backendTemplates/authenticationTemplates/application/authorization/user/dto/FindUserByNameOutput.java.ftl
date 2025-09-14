package [=PackageName].application.core.authorization.[=AuthenticationTable?uncap_first].dto;

import java.util.Date;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Find[=AuthenticationTable]By<#if AuthenticationFields??><#list AuthenticationFields as authKey,authValue><#if authKey== "UserName">[=authValue.fieldName?cap_first]</#if></#list><#else>Name</#if>Output {

	private Long id;
	<#if AuthenticationType =="oidc">
    private String scimId;
    </#if>
	<#if AuthenticationType =="database">
	private Boolean isActive;
	private Boolean shouldChangePasswordOnNextLogin;
	private String lastName;
	private int accessFailedCount;
	private String emailAddress;
	private Boolean isEmailConfirmed;
	private Boolean isLockoutEnabled;
	private Boolean isPhoneNumberConfirmed;
	private Date lastLoginTime;
	private Date lockoutEndDateUtc;
	private String firstName;
	private String phoneNumber;
	private Long profilePictureId;
    private String authenticationSource;
	</#if>
	private String userName;
}
