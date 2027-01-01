import java.lang.instrument.ClassDefinition;
import java.lang.instrument.Instrumentation;

/** Gives the smoke test direct access to class redefinition, without HotswapAgent. */
public class RedefineAgent {
    private static Instrumentation instrumentation;

    public static void premain(String args, Instrumentation inst) {
        instrumentation = inst;
    }

    static void redefine(Class<?> type, byte[] bytecode) throws Exception {
        instrumentation.redefineClasses(new ClassDefinition(type, bytecode));
    }
}
