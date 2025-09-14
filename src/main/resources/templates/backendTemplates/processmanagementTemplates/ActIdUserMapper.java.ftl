package [=PackageName].application.processmanagement;

import [=PackageName].domain.model.[=AuthenticationTable]Entity;
import [=PackageName].domain.processmanagement.users.ActIdUserEntity;
import org.springframework.stereotype.Component;

@Component
public class ActIdUserMapper {

	public ActIdUserEntity createUsersEntityToActIdUserEntity([=AuthenticationTable]Entity user) {
		if ( user == null ) {
			return null;
		}

		ActIdUserEntity actIdUser = new ActIdUserEntity();
	   <#if AuthenticationTable?? && AuthenticationFields??>
		actIdUser.setId(user.get[=AuthenticationFields.UserName.fieldName?cap_first]());
	   <#else>
		actIdUser.setId(user.getUserName());
	//	actIdUser.setFirst(user.getFirstName());
	//	actIdUser.setLast(user.getLastName());
	//	actIdUser.setEmail(user.getEmailAddress());
	//	actIdUser.setPwd(user.getPassword());
	   </#if>
		actIdUser.setRev(0L);
		actIdUser.setDisplayName(null);
		actIdUser.setPictureId(null);
		actIdUser.setTenantId(null);
		
		return actIdUser;
	}

}
