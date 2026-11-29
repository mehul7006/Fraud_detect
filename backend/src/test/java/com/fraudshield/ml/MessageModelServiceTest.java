package com.fraudshield.ml;

import static org.junit.jupiter.api.Assertions.*;

import com.fraudshield.service.BlocklistSyncService;
import java.io.ByteArrayOutputStream;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyFactory;
import java.security.MessageDigest;
import java.security.Signature;
import java.security.spec.X509EncodedKeySpec;
import java.util.Arrays;
import java.util.Base64;
import java.util.HexFormat;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

/** 14.3: the newest valid model is published with a signature the phone can check; broken files never are. */
public class MessageModelServiceTest {
    @TempDir Path dir;

    /** A tiny FSMSG1 model in the same layout as train_msg.py writes. */
    static byte[] model(int buckets, String... classes) throws Exception {
        ByteArrayOutputStream o = new ByteArrayOutputStream();
        o.write("FSMSG1".getBytes(StandardCharsets.US_ASCII));
        o.write(ByteBuffer.allocate(8).order(ByteOrder.LITTLE_ENDIAN).putInt(buckets).putInt(classes.length).array());
        for (String c : classes) { o.write(c.length()); o.write(c.getBytes(StandardCharsets.UTF_8)); }
        o.write(new byte[4 * classes.length + 4 * classes.length * buckets]);
        return o.toByteArray();
    }

    @Test
    void newest_version_is_published_and_signed() throws Exception {
        Files.write(dir.resolve("msg-v1.bin"), model(8, "GENUINE", "BANK_KYC_BLOCK"));
        Files.write(dir.resolve("msg-v3.bin"), model(16, "GENUINE", "BANK_KYC_BLOCK", "JOB_TASK"));
        Files.write(dir.resolve("msg-v2.bin"), model(8, "GENUINE", "JOB_TASK"));
        Files.write(dir.resolve("notes.txt"), "ignored".getBytes());
        var signer = new BlocklistSyncService(null, "");
        var s = new MessageModelService(dir.toString(), signer);

        var m = s.meta();
        assertEquals(3, m.version(), "highest msg-v<N>.bin wins, not the newest file on disk");
        assertEquals(3, m.classes());
        assertEquals(16, m.buckets());
        assertEquals(s.file().length, m.size());
        assertEquals(HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(s.file())), m.sha256());

        var key = KeyFactory.getInstance("EC").generatePublic(new X509EncodedKeySpec(Base64.getDecoder().decode(signer.publicKeyBase64())));
        var v = Signature.getInstance("SHA256withECDSA");
        v.initVerify(key);
        v.update(MessageModelService.canonical(m.version(), m.size(), m.sha256()).getBytes(StandardCharsets.UTF_8));
        assertTrue(v.verify(Base64.getDecoder().decode(m.signature())));
        // the version is inside the signed text: a v1 file cannot be passed off as v4
        v.initVerify(key);
        v.update(MessageModelService.canonical(4, m.size(), m.sha256()).getBytes(StandardCharsets.UTF_8));
        assertFalse(v.verify(Base64.getDecoder().decode(m.signature())));
    }

    @Test
    void broken_models_are_refused_and_the_last_good_one_kept() throws Exception {
        var s = new MessageModelService(dir.toString(), null);
        assertEquals(0, s.meta().version(), "nothing published");
        assertNull(s.file());

        byte[] good = model(8, "GENUINE", "LOTTERY_PRIZE");
        assertThrows(IllegalStateException.class, () -> s.check(2, Arrays.copyOf(good, good.length - 4)), "truncated");
        assertThrows(IllegalStateException.class, () -> s.check(2, "FSBL1-not-a-model".getBytes()), "wrong magic");
        assertThrows(IllegalStateException.class, () -> s.check(2, model(8, "SCAM", "LOTTERY_PRIZE")), "no GENUINE class");

        Files.write(dir.resolve("msg-v2.bin"), good);
        assertEquals(2, s.meta().version());
        Files.write(dir.resolve("msg-v5.bin"), Arrays.copyOf(good, 20)); // a half-copied new upload
        assertEquals(2, s.meta().version(), "a broken newer file never replaces the good one");
    }
}
