package [=DocmgmtPackageName].application.file;

import [=DocmgmtPackageName].application.file.dto.*;
import [=DocmgmtPackageName].domain.file.File;
import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

@Mapper(componentModel = "spring")
public interface IFileMapper {

    <#-- @Mappings({
            @Mapping(target="versionp", source="fileDto.versiono"),
    })-->
   File createFileInputToFile(CreateFileInput fileDto);

    <#--@Mappings({
            @Mapping(target="versiono", source="entity.versionp"),
    })-->
   CreateFileOutput fileToCreateFileOutput(File entity);

   <#-- @Mappings({
            @Mapping(target="versionp", source="fileDto.versiono"),
    }) -->
    File updateFileInputToFile(UpdateFileInput fileDto);

    <#--@Mappings({
            @Mapping(target="versiono", source="entity.versionp"),
    }) -->
   	UpdateFileOutput fileToUpdateFileOutput(File entity);

   <#-- @Mappings({
            @Mapping(target="versiono", source="entity.versionp"),
    }) -->
   	FindFileByIdOutput fileToFindFileByIdOutput(File entity);

}
