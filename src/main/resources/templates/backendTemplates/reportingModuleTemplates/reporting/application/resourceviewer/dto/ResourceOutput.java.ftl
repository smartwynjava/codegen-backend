package [=PackageName].application.resourceviewer.dto;

import [=PackageName].application.permalink.dto.FindPermalinkByIdOutput;

import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class ResourceOutput {

	FindPermalinkByIdOutput resourceInfo;
	Object data;

}
