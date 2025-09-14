package com.fastcode.application.apps;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

import com.fastcode.application.apps.dto.*;
import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.domain.model.AppsEntity;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;

@Mapper(componentModel = "spring")
public interface IAppsMapper {

   AppsEntity createAppsInputToAppsEntity(CreateAppsInput appsDto);
   
   @Mappings({
	   @Mapping(source = "user.id", target = "creatorId")
   })
   CreateAppsOutput appsEntityToCreateAppsOutput(AppsEntity entity);
   
   @Mappings({
	   @Mapping(source = "currentApp.id", target = "id"),
	   @Mapping(source = "updatedApp.name", target = "name"),
	   @Mapping(source = "updatedApp.description", target = "description"),
	   @Mapping(source = "currentApp.version" , target = "version"),
	   @Mapping(source = "currentApp.processAdminApp", target = "processAdminApp"),
   })
   AppsEntity updateAppsInputToAppsEntity(FindAppsByIdOutput currentApp,UpdateAppsInput updatedApp);

   @Mappings({
	   @Mapping(source = "user.id", target = "creatorId")
   })
   UpdateAppsOutput appsEntityToUpdateAppsOutput(AppsEntity entity);

   @Mappings({
	   @Mapping(source = "user.id", target = "creatorId"),
	   @Mapping(source = "workspace.id", target = "workspaceId")
	//   @Mapping(source = "organization.id", target = "tenantId")
   })
   FindAppsByIdOutput appsEntityToFindAppsByIdOutput(AppsEntity entity);
   
   @Mappings({
   @Mapping(source = "workspace.id", target = "id"),
   @Mapping(source = "entity.id", target = "appsId"),
   @Mapping(source = "workspace.name", target = "name")
   })
   GetWorkspaceOutput workspaceEntityToGetworkspaceOutput(WorkspaceEntity workspace, AppsEntity entity);

   @Mappings({
	   @Mapping(source = "user.id", target = "id"),
	   @Mapping(source = "app.id", target = "appId"),
	   @Mapping(source = "app.name", target = "appName")
   })
   GetUserOutput userEntityToGetUserOutput(UserEntity user,AppsEntity app);

   AppsEntity generationInfoToAppsEntity(GenerationInfo info);
   
   FindUserByIdOutput userEntityToGetAvailableUserOutput(UserEntity user);

}
