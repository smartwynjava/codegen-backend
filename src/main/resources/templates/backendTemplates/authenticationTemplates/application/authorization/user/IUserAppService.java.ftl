package [=PackageName].application.authorization.user;

import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;

import [=PackageName].application.authorization.user.dto.*;
import [=PackageName].domain.model.Q[=AuthenticationTable]Entity;
import [=PackageName].domain.model.UserpreferenceEntity;
import [=PackageName].domain.model.UserEntity;
import [=CommonModulePackage].search.SearchCriteria;
import [=CommonModulePackage].search.SearchFields;
import com.querydsl.core.BooleanBuilder;

import java.util.List;
import java.util.Map;

@Service("userAppService")
public interface IUserAppService {

	public CreateUserOutput create(CreateUserInput user);

    public void delete(Long id);

    public UpdateUserOutput update(Long userId, UpdateUserInput input);
    
    public UserpreferenceEntity createDefaultUserPreference(UserEntity user);
    
    public UserpreferenceEntity updateTheme(UserEntity user, String theme);
    
    public UserpreferenceEntity updateLanguage(UserEntity user, String language);
    
    public UserEntity getUser();
    
    public UserProfile getProfile(FindUserByIdOutput user);
    
    <#if AuthenticationType == "database">
    public UserProfile updateUserProfile(FindUserWithAllFieldsByIdOutput user, UserProfile userProfile);
    
    public FindUserByNameOutput findByEmailAddress(String emailAddress);
    
    public void updateUserData(FindUserWithAllFieldsByIdOutput user);
    
    </#if>
    public FindUserByIdOutput findById(Long id);
    
    public FindUserByNameOutput findByUserName(String userName);
    
    public FindUserWithAllFieldsByIdOutput findWithAllFieldsById(Long userId);

    public List<FindUserByIdOutput> find(SearchCriteria search, Pageable pageable) throws Exception;
    
    public BooleanBuilder search(SearchCriteria search) throws Exception;

    public void checkProperties(List<String> list) throws Exception;
    
    public BooleanBuilder searchKeyValuePair(QUserEntity user, Map<String,SearchFields> map,Map<String,String> joinColumns);
    
    public Map<String,String> parseUserpermissionsJoinColumn(String keysString);
    
    public Map<String,String> parseUserrolesJoinColumn(String keysString);
    
}
