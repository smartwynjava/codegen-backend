package com.fastcode.application.workspaceuser;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;
import com.fastcode.domain.model.UserEntity;
import com.fastcode.domain.model.WorkspaceEntity;
import com.fastcode.application.workspaceuser.dto.*;
import com.fastcode.domain.model.WorkspaceuserEntity;

@Mapper(componentModel = "spring")
public interface IWorkspaceuserMapper {

   WorkspaceuserEntity createWorkspaceuserInputToWorkspaceuserEntity(CreateWorkspaceuserInput workspaceuserDto);
   
   @Mappings({ 
   @Mapping(source = "user.userName", target = "userDescriptiveField"),                   
   @Mapping(source = "user.id", target = "userId"),  
   @Mapping(source = "workspace.name", target = "workspaceDescriptiveField"),                   
   @Mapping(source = "workspace.id", target = "workspaceId")                   
   }) 
   CreateWorkspaceuserOutput workspaceuserEntityToCreateWorkspaceuserOutput(WorkspaceuserEntity entity);

   WorkspaceuserEntity updateWorkspaceuserInputToWorkspaceuserEntity(UpdateWorkspaceuserInput workspaceuserDto);

   @Mappings({ 
   @Mapping(source = "user.userName", target = "userDescriptiveField"),                   
   @Mapping(source = "user.id", target = "userId"),  
   @Mapping(source = "workspace.name", target = "workspaceDescriptiveField"),                   
   @Mapping(source = "workspace.id", target = "workspaceId")                  
   }) 
   UpdateWorkspaceuserOutput workspaceuserEntityToUpdateWorkspaceuserOutput(WorkspaceuserEntity entity);

   @Mappings({ 
   @Mapping(source = "user.userName", target = "userDescriptiveField"),                   
   @Mapping(source = "user.id", target = "userId"),  
   @Mapping(source = "workspace.name", target = "workspaceDescriptiveField"),                   
   @Mapping(source = "workspace.id", target = "workspaceId")                  
   })
   FindWorkspaceuserByIdOutput workspaceuserEntityToFindWorkspaceuserByIdOutput(WorkspaceuserEntity entity);

   @Mappings({
   @Mapping(source = "workspaceuser.workspaceId", target = "workspaceuserWorkspaceId"),
   @Mapping(source = "workspaceuser.userId", target = "workspaceuserUserId")
   })
   GetUserOutput userEntityToGetUserOutput(UserEntity user, WorkspaceuserEntity workspaceuser);
 
   @Mappings({
   @Mapping(source = "workspaceuser.userId", target = "workspaceuserUserId"),
   @Mapping(source = "workspaceuser.workspaceId", target = "workspaceuserWorkspaceId"),
   @Mapping(source = "workspace.id", target = "id")
   })
   GetWorkspaceOutput workspaceEntityToGetWorkspaceOutput(WorkspaceEntity workspace, WorkspaceuserEntity workspaceuser);
 
}
