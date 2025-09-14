package [=PackageName].application.resourceviewer;

import [=PackageName].application.permalink.dto.*;
import [=PackageName].application.resourceviewer.dto.ResourceOutput;

public interface IResourceViewerAppService {

	public ResourceOutput getData(FindPermalinkByIdOutput output);
	boolean isAuthorized(FindPermalinkByIdOutput output, String password);

}

