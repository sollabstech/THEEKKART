import java.nio.channels.Selector;
public class Sel {
  public static void main(String[] a) throws Exception {
    Selector s = Selector.open();
    System.out.println("SELECTOR OK: " + s.provider().getClass().getName());
    s.close();
  }
}
