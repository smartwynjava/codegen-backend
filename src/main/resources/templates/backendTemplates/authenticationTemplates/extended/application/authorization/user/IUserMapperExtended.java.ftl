package [=ExtendedPackageName].application.authorization.user;

import [=PackageName].application.authorization.user.IUserMapper;
import org.mapstruct.Mapper;

@Mapper(componentModel = "spring")
public interface IUserMapperExtended extends IUserMapper {

   //Add your custom code here 
}