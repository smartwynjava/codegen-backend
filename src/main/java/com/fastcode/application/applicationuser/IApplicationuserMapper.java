package com.fastcode.application.applicationuser;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.application.applicationuser.dto.*;
import com.fastcode.domain.model.ApplicationuserEntity;


@Mapper(componentModel = "spring")
public interface IApplicationuserMapper {

	ApplicationuserEntity createApplicationuserInputToApplicationuserEntity(CreateApplicationuserInput applicationuserDto);

	@Mappings({ 
		@Mapping(source = "user.userName", target = "userDescriptiveField"),                   
		@Mapping(source = "user.id", target = "userId"),  
		@Mapping(source = "application.name", target = "applicationDescriptiveField"),                   
		@Mapping(source = "application.id", target = "applicationId")                   
	}) 
	CreateApplicationuserOutput applicationAndUserEntityToCreateApplicationuserOutput(AppsEntity application, UserEntity user);

	ApplicationuserEntity updateApplicationuserInputToApplicationuserEntity(UpdateApplicationuserInput applicationuserDto);

	@Mappings({ 
		@Mapping(source = "user.userName", target = "userDescriptiveField"),                   
		@Mapping(source = "user.id", target = "userId"),  
		@Mapping(source = "application.name", target = "applicationDescriptiveField"),                   
		@Mapping(source = "application.id", target = "applicationId")                  
	}) 
	UpdateApplicationuserOutput applicationuserEntityToUpdateApplicationuserOutput(ApplicationuserEntity entity);

	@Mappings({ 
		@Mapping(source = "user.userName", target = "userDescriptiveField"),                   
		@Mapping(source = "user.id", target = "userId"),  
		@Mapping(source = "application.name", target = "applicationDescriptiveField"),                   
		@Mapping(source = "application.id", target = "applicationId")                  
	}) 
	FindApplicationuserByIdOutput applicationuserEntityToFindApplicationuserByIdOutput(ApplicationuserEntity entity);


	@Mappings({
		@Mapping(source = "applicationuser.applicationId", target = "applicationuserApplicationId"),
		@Mapping(source = "applicationuser.userId", target = "applicationuserUserId")
	})
	GetUserOutput userEntityToGetUserOutput(UserEntity user, ApplicationuserEntity applicationuser);


	@Mappings({
		@Mapping(source = "applicationuser.userId", target = "applicationuserUserId"),
		@Mapping(source = "applicationuser.applicationId", target = "applicationuserApplicationId"),
		@Mapping(source = "application.id", target = "id")
	})
	GetApplicationOutput applicationEntityToGetApplicationOutput(AppsEntity application, ApplicationuserEntity applicationuser);


}
