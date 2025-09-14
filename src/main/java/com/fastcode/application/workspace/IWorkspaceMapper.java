package com.fastcode.application.workspace;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

import com.fastcode.application.authorization.user.dto.FindUserByIdOutput;
import com.fastcode.application.workspace.dto.*;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;

@Mapper(componentModel = "spring")
public interface IWorkspaceMapper {

   WorkspaceEntity createWorkspaceInputToWorkspaceEntity(CreateWorkspaceInput workspaceDto);
   
   @Mappings({
	   @Mapping(source = "user.id", target = "creatorId")
   })
   CreateWorkspaceOutput workspaceEntityToCreateWorkspaceOutput(WorkspaceEntity entity);

   @Mappings({
	   @Mapping(source = "currentWorkspace.id", target = "id"),
	   @Mapping(source = "updateWorkspace.name", target = "name"),
	   @Mapping(source = "updateWorkspace.description", target = "description"),
	   @Mapping(source = "currentWorkspace.version", target = "version")
   })
   WorkspaceEntity updateWorkspaceInputToWorkspaceEntity(FindWorkspaceByIdOutput currentWorkspace,UpdateWorkspaceInput updateWorkspace);

   @Mappings({
	   @Mapping(source = "user.id", target = "creatorId")
   })
   UpdateWorkspaceOutput workspaceEntityToUpdateWorkspaceOutput(WorkspaceEntity entity);

   @Mappings({
	   @Mapping(source = "user.id", target = "creatorId")
   })
   FindWorkspaceByIdOutput workspaceEntityToFindWorkspaceByIdOutput(WorkspaceEntity entity);
   
   @Mappings({
	   @Mapping(source = "user.id", target = "creatorId")
   })
   FindWorkspaceByNameOutput workspaceEntityToFindWorkspaceByNameOutput(WorkspaceEntity entity);
   
   @Mappings({
	   @Mapping(source = "user.id", target = "id"),
	   @Mapping(source = "workspace.id", target = "workspaceId"),
	   @Mapping(source = "workspace.name", target = "workspaceName")
   })
   GetUserOutput userEntityToGetUserOutput(UserEntity user, WorkspaceEntity workspace);
   
 //  @Mappings({
//   	@Mapping(source = "role.id", target = "roleId"),
//   	@Mapping(source = "role.name", target = "roleDescriptiveField"),
 //  	@Mapping(source = "user.organization.id", target = "tenantId")
 //  })
   FindUserByIdOutput userEntityToFindUserByIdOutput(UserEntity user);
//   FindUserByIdOutput userEntityToFindUserByIdOutput(UserEntity user, RoleEntity role);

}
