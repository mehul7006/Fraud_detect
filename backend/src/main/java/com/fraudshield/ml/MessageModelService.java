package com.fraudshield.ml;

import com.fraudshield.service.BlocklistSyncService;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.util.HexFormat;
import java.util.concurrent.atomic.AtomicReference;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.stream.Stream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

/**
 * 14.3: on-device scam-message model updates without an app release. ml/messages/train_msg.py writes
 * {@code msg-v<N>.bin} (format FSMSG1, read by MessageClassifier.kt); the newest N in {@code fraudshield.models.dir}
 * is published. The phone replaces its model only when the ECDSA signature (same key as 12.5) over
 * {@link #canonical} verifies, the file's SHA-256 matches, and N is HIGHER than what it has (no rollback to an older,
 * weaker model). The app ships with v1. No file = version 0 (phones keep their model).
 */
@Service
public class MessageModelService {
    private static final Logger log = LoggerFactory.getLogger(MessageModelService.class);
    private static final Pattern NAME = Pattern.compile("msg-v(\\d{1,9})\\.bin");
    static final int MAX_BYTES = 32 << 20;

    public record Meta(long version, long size, String sha256, int classes, int buckets, String signature) {}
    private record Loaded(Path path, long mtime, byte[] bytes, Meta meta) {}

    private final Path dir;
    private final BlocklistSyncService signer; // null in plain unit tests
    private final AtomicReference<Loaded> current = new AtomicReference<>();
    private final AtomicReference<String> rejected = new AtomicReference<>();

    public MessageModelService(@Value("${fraudshield.models.dir:models}") String dir, BlocklistSyncService signer) {
        this.dir = Path.of(dir);
        this.signer = signer;
        Meta m = meta();
        if (m.version() > 0) log.info("Message model v{} published ({} bytes)", m.version(), m.size());
        else log.info("Message model: no msg-v<N>.bin in {} (phones keep the model they have)", this.dir.toAbsolutePath());
    }

    public static String canonical(long version, long size, String sha256) {
        return "fraudshield-model-v1\nmessage\n" + version + "\n" + size + "\n" + sha256;
    }

    public Meta meta() {
        Loaded l = load();
        return l == null ? new Meta(0, 0, null, 0, 0, null) : l.meta();
    }

    public byte[] file() {
        Loaded l = load();
        return l == null ? null : l.bytes();
    }

    private Loaded load() {
        Path newest = null;
        long best = 0;
        if (Files.isDirectory(dir)) {
            try (Stream<Path> s = Files.list(dir)) {
                for (Path p : (Iterable<Path>) s::iterator) {
                    Matcher m = NAME.matcher(p.getFileName().toString());
                    if (m.matches() && Long.parseLong(m.group(1)) > best) { best = Long.parseLong(m.group(1)); newest = p; }
                }
            } catch (IOException e) {
                log.warn("models dir unreadable: {}", e.getMessage());
            }
        }
        Loaded c = current.get();
        if (newest == null) return c; // removed from disk: keep serving the last good one
        try {
            long mtime = Files.getLastModifiedTime(newest).toMillis();
            if (c != null && c.path().equals(newest) && c.mtime() == mtime) return c;
            String key = newest + "@" + mtime;
            if (key.equals(rejected.get())) return c; // already found broken: do not re-read it on every request
            byte[] b = Files.readAllBytes(newest);
            try {
                Loaded l = new Loaded(newest, mtime, b, check(best, b));
                current.set(l);
                return l;
            } catch (IllegalStateException e) {
                rejected.set(key);
                throw e;
            }
        } catch (IOException | IllegalStateException e) {
            log.warn("Message model {} unusable: {}", newest.getFileName(), e.getMessage());
            return c;
        }
    }

    /** Validates the whole FSMSG1 layout (so a truncated / wrong file is never published) and builds the signed meta. */
    Meta check(long version, byte[] b) {
        if (b.length > MAX_BYTES) throw new IllegalStateException("model too large");
        if (b.length < 14 || !new String(b, 0, 6, StandardCharsets.US_ASCII).equals("FSMSG1"))
            throw new IllegalStateException("not an FSMSG1 model");
        ByteBuffer bb = ByteBuffer.wrap(b).order(ByteOrder.LITTLE_ENDIAN);
        bb.position(6);
        int buckets = bb.getInt(), n = bb.getInt();
        if (buckets <= 0 || buckets > 1 << 22 || n < 2 || n > 64) throw new IllegalStateException("bad header");
        boolean genuine = false;
        for (int i = 0; i < n; i++) {
            if (!bb.hasRemaining()) throw new IllegalStateException("truncated class names");
            int len = bb.get() & 0xFF;
            if (bb.remaining() < len) throw new IllegalStateException("truncated class names");
            byte[] name = new byte[len];
            bb.get(name);
            if (new String(name, StandardCharsets.UTF_8).equals("GENUINE")) genuine = true;
        }
        if (!genuine) throw new IllegalStateException("model has no GENUINE class");
        long expected = 4L * n + 4L * n * buckets;
        if (bb.remaining() != expected) throw new IllegalStateException("size does not match " + n + " classes x " + buckets);
        String sha;
        try {
            sha = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(b));
        } catch (Exception e) {
            throw new IllegalStateException(e);
        }
        String sig = signer == null ? null : signer.sign(canonical(version, b.length, sha));
        return new Meta(version, b.length, sha, n, buckets, sig);
    }
}
