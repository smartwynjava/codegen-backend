package [=PackageName].application.datasource;

import java.util.List;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

import [=PackageName].application.datasource.dto.CreateDataSourceInput;
import [=PackageName].application.datasource.dto.CreateDataSourceOutput;
import [=PackageName].application.datasource.dto.DataSourceMetaInput;
import [=PackageName].application.datasource.dto.FindDataSourceByIdOutput;
import [=PackageName].application.datasource.dto.FindDataSourceByNameOutput;
import [=PackageName].application.datasource.dto.UpdateDataSourceInput;
import [=PackageName].application.datasource.dto.UpdateDataSourceOutput;
import [=PackageName].domain.model.DataSourceEntity;
import [=PackageName].domain.model.DataSourceMetaEntity;

@Mapper(componentModel = "spring")
public interface DataSourceMapper {

	  DataSourceEntity createDataSourceInputToDataSourceEntity(CreateDataSourceInput emailDto);

	    CreateDataSourceOutput dataSourceEntityToCreateDataSourceOutput(DataSourceEntity entity);

	    DataSourceEntity updateDataSourceInputToDataSourceEntity(UpdateDataSourceInput emailDto);

	    UpdateDataSourceOutput dataSourceEntityToUpdateDataSourceOutput(DataSourceEntity entity);

	   
	    FindDataSourceByIdOutput dataSourceEntityToFindDataSourceByIdOutput(DataSourceEntity entity);

	    FindDataSourceByNameOutput dataSourceEntityToFindDataSourceByNameOutput(DataSourceEntity entity);
	    
	   
	    List<DataSourceMetaInput> dataSourceMetaEntityToDataSourceMetaInput(List<DataSourceMetaEntity> entities);
}
