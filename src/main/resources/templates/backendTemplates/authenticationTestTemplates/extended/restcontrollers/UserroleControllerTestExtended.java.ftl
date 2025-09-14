package [=ExtendedPackageName].restcontrollers;

import org.junit.runner.RunWith;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.junit4.SpringJUnit4ClassRunner;

import [=PackageName].restcontrollers.[=AuthenticationTable]roleControllerTest;

@RunWith(SpringJUnit4ClassRunner.class)
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT,
				properties = "spring.profiles.active=test")
public class [=AuthenticationTable]roleControllerTestExtended extends [=AuthenticationTable]roleControllerTest {
 	
 	//Add your custom code here
}
