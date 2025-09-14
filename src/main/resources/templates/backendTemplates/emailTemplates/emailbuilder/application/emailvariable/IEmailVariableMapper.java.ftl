package [=PackageName].application.emailvariable;

import org.mapstruct.Mapper;
import java.util.List;

import [=PackageName].application.datasource.dto.DataSourceMetaOutput;
import [=PackageName].domain.model.DataSourceMetaEntity;
import [=PackageName].application.emailvariable.dto.*;
import [=PackageName].domain.model.EmailVariableEntity;

@Mapper(componentModel = "spring")
public interface IEmailVariableMapper {

    EmailVariableEntity createEmailVariableInputToEmailVariableEntity(CreateEmailVariableInput emailDto);

    CreateEmailVariableOutput emailVariableEntityToCreateEmailVariableOutput(EmailVariableEntity entity);

    EmailVariableEntity updateEmailVariableInputToEmailVariableEntity(UpdateEmailVariableInput emailDto);

    UpdateEmailVariableOutput emailVariableEntityToUpdateEmailVariableOutput(EmailVariableEntity entity);

    FindEmailVariableByIdOutput emailVariableEntityToFindEmailVariableByIdOutput(EmailVariableEntity entity);

    FindEmailVariableByNameOutput emailVariableEntityToFindEmailVariableByNameOutput(EmailVariableEntity entity);
    
    List<DataSourceMetaOutput> dataSourceEntityToDataSourceMetaList(List<DataSourceMetaEntity> list);
    
}