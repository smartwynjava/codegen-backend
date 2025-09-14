package [=PackageName].application.permalink;

import org.mapstruct.Mapper;
import org.mapstruct.Mapping;
import org.mapstruct.Mappings;

import [=PackageName].application.permalink.dto.*;
import [=PackageName].domain.permalink.Permalink;

@Mapper(componentModel = "spring")
public interface IPermalinkMapper {

   Permalink createPermalinkInputToPermalink(CreatePermalinkInput permalinkDto);
   
   CreatePermalinkOutput permalinkToCreatePermalinkOutput(Permalink entity);

    Permalink updatePermalinkInputToPermalink(UpdatePermalinkInput permalinkDto);

   UpdatePermalinkOutput permalinkToUpdatePermalinkOutput(Permalink entity);

   FindPermalinkByIdOutput permalinkToFindPermalinkByIdOutput(Permalink entity);


}
