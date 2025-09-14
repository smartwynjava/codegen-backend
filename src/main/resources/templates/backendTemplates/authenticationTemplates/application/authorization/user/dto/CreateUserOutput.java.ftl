package [=PackageName].application.authorization.user.dto;

import java.sql.Date;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class CreateUserOutput {

    private Long id;
    <#if AuthenticationType =="oidc">
    private String scimId;
    </#if>
    <#if AuthenticationType =="database">
    private Boolean isActive;
    private Boolean shouldChangePasswordOnNextLogin;
    private int accessFailedCount;
    private String emailAddress;
    private String emailConfirmationCode;
    private Boolean isEmailConfirmed;
    private Boolean isLockoutEnabled;
    private Boolean isPhoneNumberConfirmed;
    private Date lastLoginTime;
    private Date lockoutEndDateUtc;
    private String firstName;
    private String phoneNumber;
    private Long profilePictureId;
    private String signInToken;
    private Date signInTokenExpireTimeUtc;
    private String lastName;
    </#if>
    private String theme;
    private String language;
    private String userName;
}
