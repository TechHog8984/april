import java.security.AccessController;
import java.security.PrivilegedAction;

import java.util.Arrays;

class test {
  static enum BasicType {
    L_TYPE('L', Object.class),
    I_TYPE('I', int.class),
    J_TYPE('J', long.class),
    F_TYPE('F', float.class),
    D_TYPE('D', double.class),
    V_TYPE('V', void.class);

    static final BasicType[] ALL_TYPES = BasicType.values();
    static final BasicType[] ARG_TYPES = Arrays.copyOf(ALL_TYPES, ALL_TYPES.length-1);

    static final int ARG_TYPE_LIMIT = ARG_TYPES.length;
    static final int TYPE_LIMIT = ALL_TYPES.length;

    private final char btChar;
    private final Class<?> btClass;

    private BasicType(char btChar, Class<?> btClass) {
      this.btChar = btChar;
      this.btClass = btClass;
    }
  }
  static class Name {
    int i;
    BasicType type;
    Name(int i, BasicType type) {
      this.i = i;
      this.type = type;
    }
  }
  static final int INTERNED_ARGUMENT_LIMIT = 10;
  private static final Name[][] INTERNED_ARGUMENTS
          = new Name[BasicType.ARG_TYPE_LIMIT][INTERNED_ARGUMENT_LIMIT];
  static {
      for (BasicType type : BasicType.ARG_TYPES) {
          int ord = type.ordinal();
          for (int i = 0; i < INTERNED_ARGUMENTS[ord].length; i++) {
              INTERNED_ARGUMENTS[ord][i] = new Name(i, type);
          }
      }
  }

  public static void main(String[] args) {
    for (BasicType a : BasicType.ARG_TYPES) {
      System.out.println(a);
    }

    System.out.println("ARG_TYPE_LIMIT: " + BasicType.ARG_TYPE_LIMIT);
    System.out.println("INTERNED_ARGUMENTS length: " + INTERNED_ARGUMENTS.length);
    System.out.println("INTERNED_ARGUMENTS[0] length: " + INTERNED_ARGUMENTS[0].length);
    PrivilegedAction<Integer> action = () -> staticmethod();

    String a = args.toString();

    int num = AccessController.doPrivileged(action);
    System.out.println(num);
  }

  private static int staticmethod() {
    return 42;
  }
}
