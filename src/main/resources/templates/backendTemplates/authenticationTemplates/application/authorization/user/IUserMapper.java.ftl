package [=PackageName].application.authorization.user;

import [=PackageName].application.authorization.user.dto.*;
import [=PackageName].domain.model.UserEntity;
import [=PackageName].domain.model.UserpreferenceEntity;


import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

@Mapper(componentModel = "spring")
public interface IUserMapper {

    /*
    CreateUserInput => User
    User => CreateUserOutput
    UpdateUserInput => User
    User => UpdateUserOutput
    User => FindUserByIdOutput
    Permission => GetPermissionOutput
    Role => GetRoleOutput
     */

    UserEntity createUserInputToUserEntity(CreateUserInput userDto);
    
	  @Mappings({
	  	@Mapping(source = "entity.id", target = "id"),
	  	@Mapping(source = "entity.userName", target = "userName")
	  })
    CreateUserOutput userEntityToCreateUserOutput(UserEntity entity, UserpreferenceEntity userPreference);
    <#if AuthenticationType == "database">
    @Mappings({
    	@Mapping(source = "userProfile.userName", target = "userName"),
    	@Mapping(source = "userProfile.emailAddress", target = "emailAddress"),
    	@Mapping(source = "userProfile.phoneNumber", target = "phoneNumber"),
    	@Mapping(source = "userProfile.lastName", target = "lastName"),
    	@Mapping(source = "userProfile.firstName", target = "firstName")
    })
    UpdateUserInput findUserWithAllFieldsByIdOutputAndUserProfileToUpdateUserInput(FindUserWithAllFieldsByIdOutput user, UserProfile userProfile);
    
    UserProfile updateUserOutputToUserProfile(UpdateUserOutput userDto);
    
    </#if>
    UserProfile findUserByIdOutputToUserProfile(FindUserByIdOutput user);
    
    UserEntity updateUserInputToUserEntity(UpdateUserInput userDto);
    
    UserEntity findUserWithAllFieldsByIdOutputToUserEntity(FindUserWithAllFieldsByIdOutput user);

    UpdateUserOutput userEntityToUpdateUserOutput(UserEntity entity);

     @Mappings({
	   @Mapping(source = "entity.id", target = "id"),
	   @Mapping(source = "entity.userName", target = "userName"),
	   @Mapping(source = "entity.versiono", target = "versiono")
	   })
    FindUserByIdOutput userEntityToFindUserByIdOutput(UserEntity entity, UserpreferenceEntity userPreference);
     
    FindUserByNameOutput userEntityToFindUserByNameOutput(UserEntity entity);

    FindUserWithAllFieldsByIdOutput userEntityToFindUserWithAllFieldsByIdOutput(UserEntity entity);
  
}