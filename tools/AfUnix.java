import java.net.*;
import java.nio.channels.*;
import java.nio.file.*;
public class AfUnix {
  public static void main(String[] a) throws Exception {
    Path p = Paths.get(System.getProperty("java.io.tmpdir"), "afx-" + System.nanoTime() + ".sock");
    UnixDomainSocketAddress addr = UnixDomainSocketAddress.of(p);
    ServerSocketChannel ssc = ServerSocketChannel.open(StandardProtocolFamily.UNIX);
    ssc.bind(addr);
    SocketChannel c = SocketChannel.open(StandardProtocolFamily.UNIX);
    boolean ok = c.connect(addr);
    SocketChannel s = ssc.accept();
    System.out.println("AF_UNIX OK connected=" + ok);
    c.close(); s.close(); ssc.close(); Files.deleteIfExists(p);
  }
}
