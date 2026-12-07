package io.polyvpn;

import java.io.File;

public final class DeltaPatchSelfTest {
    public static void main(String[] args) throws Exception {
        if (args.length != 4) {
            throw new IllegalArgumentException("base patch output output-size");
        }
        DeltaPatch.apply(new File(args[0]), new File(args[1]), new File(args[2]), Long.parseLong(args[3]));
    }
}
