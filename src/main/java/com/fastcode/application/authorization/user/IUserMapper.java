package com.fastcode.application.authorization.user;

import com.fastcode.application.authorization.user.dto.*;
import com.fastcode.domain.model.UserEntity;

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
//    @Mappings({
//    	@Mapping(source = "role.id", target = "roleId"),
//    	@Mapping(source = "role.displayName", target = "roleDescriptiveField"),
//    	@Mapping(source = "entity.id", target = "id")
//    })
 //   @Mapping(source = "entity.organization.id", target = "tenantId")
    CreateUserOutput userEntityToCreateUserOutput(UserEntity entity);
 //   CreateUserOutput userEntityToCreateUserOutput(UserEntity entity, RoleEntity role);
    @Mappings({
    	@Mapping(source = "userProfile.gitlabUsername", target = "gitlabUsername"),
    	@Mapping(source = "userProfile.githubUsername", target = "githubUsername"),
    	@Mapping(source = "userProfile.userName", target = "userName"),
    	@Mapping(source = "userProfile.emailAddress", target = "emailAddress"),
    	@Mapping(source = "userProfile.phoneNumber", target = "phoneNumber"),
    	@Mapping(source = "userProfile.lastName", target = "lastName"),
    	@Mapping(source = "userProfile.firstName", target = "firstName")
    })
    UpdateUserInput findUserWithAllFieldsByIdOutputAndUserProfileToUpdateUserInput(FindUserWithAllFieldsByIdOutput user, UserProfile userProfile);
    
    UserEntity findUserWithAllFieldsByIdOutputToUserEntity(FindUserWithAllFieldsByIdOutput user);
    
    UserProfile updateUserOutputToUserProfile(UpdateUserOutput userDto);
    
    UserProfile findUserByIdOutputToUserProfile(FindUserByIdOutput user);
    
    UserEntity updateUserInputToUserEntity(UpdateUserInput userDto);
    
//    @Mappings({
////    	@Mapping(source = "role.id", target = "roleId"),
////    	@Mapping(source = "role.displayName", target = "roleDescriptiveField"),
//    	@Mapping(source = "entity.organization.id", target = "tenantId")
//    })
    UpdateUserOutput userEntityToUpdateUserOutput(UserEntity entity);
//    UpdateUserOutput userEntityToUpdateUserOutput(UserEntity entity,RoleEntity role);
    
//    @Mappings({
////    	@Mapping(source = "role.id", target = "roleId"),
////    	@Mapping(source = "role.displayName", target = "roleDescriptiveField"),
//    	@Mapping(source = "entity.organization.id", target = "tenantId")
//    })
    FindUserByIdOutput userEntityToFindUserByIdOutput(UserEntity entity);
//    FindUserByIdOutput userEntityToFindUserByIdOutput(UserEntity entity, RoleEntity role);
     
    FindUserByNameOutput userEntityToFindUserByNameOutput(UserEntity entity);

    @Mappings({
//    	@Mapping(source = "role.id", target = "roleId"),
//    	@Mapping(source = "role.displayName", target = "roleDescriptiveField"),
    	@Mapping(source = "entity.organization.id", target = "tenantId"),
 //   	@Mapping(source = "entity.version", target = "version")
    })
    FindUserWithAllFieldsByIdOutput userEntityToFindUserWithAllFieldsByIdOutput(UserEntity entity);
 //   FindUserWithAllFieldsByIdOutput userEntityToFindUserWithAllFieldsByIdOutput(UserEntity entity, RoleEntity role);
  
}