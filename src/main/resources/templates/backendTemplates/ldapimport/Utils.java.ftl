package [=PackageName];

import java.sql.Timestamp;
import java.text.DateFormat;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.TimeZone;

import static org.springframework.context.i18n.LocaleContextHolder.setTimeZone;

public class Utils {
	
	public static Timestamp getDateFromLDAP(String strDate, String format) {
		Date date = null;
		SimpleDateFormat formatter = new SimpleDateFormat(format);

		formatter.setTimeZone(TimeZone.getTimeZone("GMT"));

		strDate = strDate.trim();

		try {
			date = formatter.parse(strDate);
		}
		catch (ParseException pe) {
			System.out.println("Error: " + pe.toString());
		}

		System.out.println(strDate + "\n");
		System.out.println(format+ "\n");
		System.out.println(date+ "\n");
		System.out.println(date.getTime()+ "\n");

		return new Timestamp(date.getTime());
	}
	
	public static java.sql.Date convertUtilToSql(java.util.Date uDate) {
        java.sql.Date sDate = new java.sql.Date(uDate.getTime());
        return sDate;
    }

}
