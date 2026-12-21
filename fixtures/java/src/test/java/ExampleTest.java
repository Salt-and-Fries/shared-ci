import org.junit.Test;
import static org.junit.Assert.assertEquals;

public class ExampleTest {
    @Test public void usesRequestedJavaVersion() {
        assertEquals(21, Runtime.version().feature());
    }
}
