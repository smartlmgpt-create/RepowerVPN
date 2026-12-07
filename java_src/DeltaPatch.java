package io.polyvpn;

import java.io.BufferedInputStream;
import java.io.BufferedOutputStream;
import java.io.DataInputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.RandomAccessFile;
import java.util.zip.InflaterInputStream;

public final class DeltaPatch {

    private static final long MAX_OUTPUT_SIZE = 256L * 1024L * 1024L;
    private static final int MAX_COMMANDS = 100000;

    private DeltaPatch() {}

    public static void apply(File baseFile, File patchFile, File outputFile, long expectedOutputSize)
            throws IOException {
        if (expectedOutputSize <= 0 || expectedOutputSize > MAX_OUTPUT_SIZE) {
            throw new IOException("invalid output size");
        }

        try (DataInputStream patch = new DataInputStream(
                     new BufferedInputStream(new FileInputStream(patchFile)));
             RandomAccessFile base = new RandomAccessFile(baseFile, "r");
             BufferedOutputStream output = new BufferedOutputStream(new FileOutputStream(outputFile))) {
            byte[] magic = new byte[4];
            patch.readFully(magic);
            if (magic[0] != 'R' || magic[1] != 'P' || magic[2] != 'D' || magic[3] != '1') {
                throw new IOException("unsupported patch format");
            }

            long expectedBaseSize = patch.readLong();
            long targetSize = patch.readLong();
            int blockSize = patch.readInt();
            int commandCount = patch.readInt();
            if (expectedBaseSize != base.length()
                    || targetSize != expectedOutputSize
                    || blockSize < 4096
                    || blockSize > 1024 * 1024
                    || commandCount < 1
                    || commandCount > MAX_COMMANDS) {
                throw new IOException("patch does not match installed APK");
            }

            byte[] buffer = new byte[16384];
            long written = 0;
            for (int i = 0; i < commandCount; i++) {
                int type = patch.readUnsignedByte();
                if (type == 0) {
                    long offset = patch.readLong();
                    int length = patch.readInt();
                    if (offset < 0 || length <= 0 || offset > base.length() - length
                            || written > targetSize - length) {
                        throw new IOException("invalid copy command");
                    }
                    base.seek(offset);
                    copyExact(base, output, buffer, length);
                    written += length;
                } else if (type == 1) {
                    int outputLength = patch.readInt();
                    int compression = patch.readUnsignedByte();
                    int storedLength = patch.readInt();
                    if (outputLength <= 0
                            || storedLength <= 0
                            || written > targetSize - outputLength
                            || (compression != 0 && compression != 1)) {
                        throw new IOException("invalid data command");
                    }

                    LimitedInputStream limited = new LimitedInputStream(patch, storedLength);
                    InputStream data = compression == 1
                            ? new InflaterInputStream(new NonClosingInputStream(limited))
                            : limited;
                    int remaining = outputLength;
                    while (remaining > 0) {
                        int count = data.read(buffer, 0, Math.min(buffer.length, remaining));
                        if (count < 0) {
                            throw new IOException("truncated data command");
                        }
                        output.write(buffer, 0, count);
                        remaining -= count;
                    }
                    if (data.read() != -1 || limited.remaining() != 0) {
                        throw new IOException("data command length mismatch");
                    }
                    if (compression == 1) {
                        data.close();
                    }
                    written += outputLength;
                } else {
                    throw new IOException("unknown patch command");
                }
            }

            if (written != targetSize || patch.read() != -1) {
                throw new IOException("patch output length mismatch");
            }
        } catch (IOException e) {
            if (outputFile.exists() && !outputFile.delete()) {
                e.addSuppressed(new IOException("could not remove incomplete APK"));
            }
            throw e;
        }
    }

    private static void copyExact(RandomAccessFile input, BufferedOutputStream output, byte[] buffer, int length)
            throws IOException {
        int remaining = length;
        while (remaining > 0) {
            int count = input.read(buffer, 0, Math.min(buffer.length, remaining));
            if (count < 0) {
                throw new IOException("truncated copy command");
            }
            output.write(buffer, 0, count);
            remaining -= count;
        }
    }

    private static final class LimitedInputStream extends InputStream {
        private final InputStream input;
        private int remaining;

        LimitedInputStream(InputStream input, int length) {
            this.input = input;
            this.remaining = length;
        }

        @Override
        public int read() throws IOException {
            if (remaining == 0) {
                return -1;
            }
            int value = input.read();
            if (value >= 0) {
                remaining--;
            }
            return value;
        }

        @Override
        public int read(byte[] buffer, int offset, int length) throws IOException {
            if (remaining == 0) {
                return -1;
            }
            int count = input.read(buffer, offset, Math.min(length, remaining));
            if (count > 0) {
                remaining -= count;
            }
            return count;
        }

        int remaining() {
            return remaining;
        }
    }

    private static final class NonClosingInputStream extends InputStream {
        private final InputStream input;

        NonClosingInputStream(InputStream input) {
            this.input = input;
        }

        @Override
        public int read() throws IOException {
            return input.read();
        }

        @Override
        public int read(byte[] buffer, int offset, int length) throws IOException {
            return input.read(buffer, offset, length);
        }

        @Override
        public void close() {
        }
    }
}
