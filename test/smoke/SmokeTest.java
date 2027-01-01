import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;

/**
 * Replaces the running version 1 of Target with version 2, which has an extra method and an extra field.
 *
 * direct:   redefine through java.lang.instrument and expect it to work
 * standard: the same, but expect the JVM to reject it (enhanced redefinition is off)
 * agent:    overwrite the class file and expect HotswapAgent to reload it
 */
public class SmokeTest {
    private static final long AGENT_TIMEOUT_MS = 30_000;

    public static void main(String[] args) throws Exception {
        String mode = args[0];
        Path newClass = Path.of(args[1]);
        Path loadedClass = Path.of(args[2]);

        Target target = new Target();
        check("v1", target.value());

        switch (mode) {
            case "direct":
                RedefineAgent.redefine(Target.class, Files.readAllBytes(newClass));
                checkVersion2(target, target.value());
                break;
            case "standard":
                try {
                    RedefineAgent.redefine(Target.class, Files.readAllBytes(newClass));
                } catch (UnsupportedOperationException expected) {
                    check("v1", target.value());
                    break;
                }
                throw new AssertionError("Standard redefinition accepted a new method and field");
            case "agent":
                Files.copy(newClass, loadedClass, StandardCopyOption.REPLACE_EXISTING);
                long deadline = System.currentTimeMillis() + AGENT_TIMEOUT_MS;
                String value = target.value();
                while (value.equals("v1") && System.currentTimeMillis() < deadline) {
                    Thread.sleep(100);
                    value = target.value();
                }
                checkVersion2(target, value);
                break;
            default:
                throw new IllegalArgumentException(mode);
        }
        System.out.println("SMOKE TEST PASSED: " + mode);
    }

    private static void checkVersion2(Target existing, String firstValue) throws Exception {
        // The old instance must see the new method, and its new field must be usable.
        check("v2:1", firstValue);
        check("v2:2", existing.value());
        check("v2:1", new Target().value());
        Target.class.getDeclaredMethod("added");
        Target.class.getDeclaredField("counter");
    }

    private static void check(String expected, String actual) {
        if (!expected.equals(actual)) {
            throw new AssertionError("Expected " + expected + " but got " + actual);
        }
    }
}
