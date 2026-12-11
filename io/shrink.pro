-injars bin
-injars /usr/lib/jvm/java-8-openjdk/jre/lib/rt.jar(!META-INF/**)
-outjars rt_small.jar

-dontobfuscate
-dontoptimize
-dontwarn

-keep class tech.hog.a {
    public static void main(java.lang.String[]);
}

-keep class java.lang.** { *; }
-keep class java.security.** { *; }
-keep class java.util.concurrent.atomic.** { *; }
-keep class sun.misc.** { *; }
-keep class sun.nio.** { *; }
-keep class sun.reflect.** { *; }
-keep class java.lang.invoke.** { *; }
-keep class * implements java.security.PrivilegedAction { *; }
-keep class * implements java.security.PrivilegedExceptionAction { *; }

-keepclasseswithmembers class * {
    native <methods>;
}

-printseeds seeds.txt
