package [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference;

<#--import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference.[=AuthenticationTable]preferenceEntity;-->
<#--import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case]preference.I[=AuthenticationTable]preferenceRepository;-->
<#if AuthenticationType!="none" && UserInput??>
<#if CompositeKeyClasses?seq_contains(AuthenticationTable)>
import [=PackageName].domain.core.authorization.[=AuthenticationTable?lower_case].[=IdClass];
</#if>
</#if>
import com.querydsl.core.types.Predicate;

import java.util.Optional;

import lombok.NonNull;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Component;

@Component
@RequiredArgsConstructor
public class [=AuthenticationTable]preferenceManager implements I[=AuthenticationTable]preferenceManager {

	@NonNull private final I[=AuthenticationTable]preferenceRepository  _[=AuthenticationTable?lower_case]preferenceRepository;

	public [=AuthenticationTable]preference create([=AuthenticationTable]preference [=AuthenticationTable?lower_case]preference) {

		return _[=AuthenticationTable?lower_case]preferenceRepository.save([=AuthenticationTable?lower_case]preference);
	}
	
	public void delete([=AuthenticationTable]preference [=AuthenticationTable?lower_case]preference) {

		_[=AuthenticationTable?lower_case]preferenceRepository.delete([=AuthenticationTable?lower_case]preference);	
	}

	public [=AuthenticationTable]preference update([=AuthenticationTable]preference [=AuthenticationTable?lower_case]preference) {

		return _[=AuthenticationTable?lower_case]preferenceRepository.save([=AuthenticationTable?lower_case]preference);
	}
    <#if (AuthenticationType!="none" && !UserInput??)>
    
    public [=AuthenticationTable]preference findById(Long [=AuthenticationTable?lower_case]Id) {
		Optional<[=AuthenticationTable]preference> db[=AuthenticationTable]= _[=AuthenticationTable?lower_case]preferenceRepository.findById([=AuthenticationTable?lower_case]Id);
		if(db[=AuthenticationTable].isPresent()) {
			[=AuthenticationTable]preference existing[=AuthenticationTable] = db[=AuthenticationTable].get();
			return existing[=AuthenticationTable];
		} else {
			return null;
		}
	}
    <#elseif AuthenticationType!="none" && UserInput??>
    
    public [=AuthenticationTable]preference findById(<#if CompositeKeyClasses?seq_contains(ClassName)>[=IdClass] [=AuthenticationTable?lower_case]Id<#else><#list Fields as key,value><#if value.isPrimaryKey>[=value.fieldType]</#if></#list> [=AuthenticationTable?lower_case]Id</#if>) {
		Optional<[=AuthenticationTable]preference> db[=AuthenticationTable]= _[=AuthenticationTable?lower_case]preferenceRepository.findById([=AuthenticationTable?lower_case]Id);
		if(db[=AuthenticationTable].isPresent()) {
			[=AuthenticationTable]preference existing[=AuthenticationTable] = db[=AuthenticationTable].get();
			return existing[=AuthenticationTable];
		} else {
			return null;
		}
	}
	</#if>

	public Page<[=AuthenticationTable]preference> findAll(Predicate predicate, Pageable pageable) {

		return _[=AuthenticationTable?lower_case]preferenceRepository.findAll(predicate,pageable);
	}


}

