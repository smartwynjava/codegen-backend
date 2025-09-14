package [=PackageName].application.reportversion.dto;

import java.util.Date;
import java.math.BigInteger;
import java.math.BigDecimal;
import java.time.*;
import lombok.Getter;
import lombok.Setter;

@Getter @Setter
public class Get[=AuthenticationTable]Output {
	
   <#list Fields as key,value>
    private [=value.fieldType] [=key?uncap_first];
   </#list>

   	private String reportVersion;

}