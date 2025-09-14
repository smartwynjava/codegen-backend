package [=PackageName].application.emailtemplate.dto;

import java.util.List;

import [=PackageName].application.datasource.dto.FindDataSourceByIdOutput;
import [=PackageName].application.datasource.dto.FindDataSourceMetaOutputForMapping;
import [=PackageName].application.emailvariable.dto.FindEmailVariableByIdOutput;

public class FindEmailTemplateMappingDTO {

	private FindEmailVariableByIdOutput mergeField;

	private List<FindDataSourceMetaOutputForMapping> dataSourceMetaList;
	
}