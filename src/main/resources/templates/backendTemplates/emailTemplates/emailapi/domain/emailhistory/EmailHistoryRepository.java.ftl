package [=PackageName].domain.emailhistory;

import [=PackageName].domain.emailhistory.EmailHistory;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface EmailHistoryRepository extends JpaRepository<EmailHistory, Long> {

}

