public class Target {
    private int counter;

    public String value() {
        return added();
    }

    private String added() {
        counter++;
        return "v2:" + counter;
    }
}
