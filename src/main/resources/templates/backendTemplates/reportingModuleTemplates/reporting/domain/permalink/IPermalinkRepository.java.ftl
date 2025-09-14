package [=PackageName].domain.permalink;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.querydsl.QuerydslPredicateExecutor;
import org.springframework.stereotype.Repository;
import java.util.UUID;

import [=PackageName].domain.permalink.Permalink;

@Repository("permalinkRepository")
public interface IPermalinkRepository extends JpaRepository<Permalink, UUID>,QuerydslPredicateExecutor<Permalink> {

}
