package [=PackageName].domain.irepository;

import org.springframework.data.jpa.repository.JpaRepository;

import [=PackageName].domain.model.EmailVariableTypeEntity;

public interface IEmailVariableTypeRepository extends JpaRepository<EmailVariableTypeEntity, Long> {

}