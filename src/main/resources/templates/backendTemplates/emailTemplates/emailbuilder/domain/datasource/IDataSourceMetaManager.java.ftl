package [=PackageName].domain.datasource;

import org.json.JSONException;
import org.json.JSONObject;

import [=PackageName].application.datasource.dto.PreviewDataSourceOutput;

public interface IDataSourceMetaManager {

	public PreviewDataSourceOutput getData(String query) throws JSONException;

}
