package [=PackageName].domain.authorization.user;

import [=PackageName].domain.model.UserEntity;
import com.querydsl.core.types.Predicate;
import org.springframework.stereotype.Component;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

@Component("userManager")
public interface IUserManager {
   
    public UserEntity create(UserEntity user);

    public void delete(UserEntity user);

    public UserEntity update(UserEntity user);

    public UserEntity findById(Long id);
    
    public UserEntity findByUserName(String userName);
    <#if AuthenticationType == "database">
    public UserEntity findByEmailAddress(String emailAddress);
    
  //  public UserEntity findByPasswordResetCode(String passwordResetCode);
    </#if>
    public Page<UserEntity> findAll(Predicate predicate, Pageable pageable);
  
}


