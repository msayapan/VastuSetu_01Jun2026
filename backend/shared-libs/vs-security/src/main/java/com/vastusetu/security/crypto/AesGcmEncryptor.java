package com.vastusetu.security.crypto;

import com.vastusetu.common.exception.BusinessException;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

/**
 * AES-256-GCM encryption for PII at rest (Aadhaar, GST, KYC document references). Per security
 * doc, all highly-sensitive fields must be encrypted before insert.
 *
 * <p>Format of ciphertext: {@code base64(IV || ciphertext || tag)} — IV is 12 bytes, tag is 16
 * bytes.
 *
 * <p>Key is loaded from env {@code VASTUSETU_DATA_ENCRYPTION_KEY} (Base64-encoded 32-byte key).
 * Rotate by re-encrypting affected rows out-of-band.
 */
@Component
public class AesGcmEncryptor {

    private static final int IV_LENGTH_BYTES = 12;
    private static final int TAG_LENGTH_BITS = 128;

    private final SecretKey key;
    private final SecureRandom random = new SecureRandom();

    public AesGcmEncryptor(@Value("${vastusetu.encryption.key}") String base64Key) {
        byte[] raw = Base64.getDecoder().decode(base64Key);
        if (raw.length != 32) {
            throw new BusinessException(
                    "INVALID_ENCRYPTION_KEY",
                    "VASTUSETU_DATA_ENCRYPTION_KEY must be 32 bytes (Base64-encoded)",
                    HttpStatus.INTERNAL_SERVER_ERROR);
        }
        this.key = new SecretKeySpec(raw, "AES");
    }

    public String encrypt(String plaintext) {
        if (plaintext == null) {
            return null;
        }
        try {
            byte[] iv = new byte[IV_LENGTH_BYTES];
            random.nextBytes(iv);

            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.ENCRYPT_MODE, key, new GCMParameterSpec(TAG_LENGTH_BITS, iv));
            byte[] ciphertext = cipher.doFinal(plaintext.getBytes(StandardCharsets.UTF_8));

            byte[] combined = new byte[iv.length + ciphertext.length];
            System.arraycopy(iv, 0, combined, 0, iv.length);
            System.arraycopy(ciphertext, 0, combined, iv.length, ciphertext.length);
            return Base64.getEncoder().encodeToString(combined);
        } catch (Exception e) {
            throw new BusinessException(
                    "ENCRYPTION_FAILED",
                    "Failed to encrypt PII",
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    e);
        }
    }

    public String decrypt(String base64Ciphertext) {
        if (base64Ciphertext == null) {
            return null;
        }
        try {
            byte[] combined = Base64.getDecoder().decode(base64Ciphertext);
            byte[] iv = new byte[IV_LENGTH_BYTES];
            byte[] ciphertext = new byte[combined.length - IV_LENGTH_BYTES];
            System.arraycopy(combined, 0, iv, 0, IV_LENGTH_BYTES);
            System.arraycopy(combined, IV_LENGTH_BYTES, ciphertext, 0, ciphertext.length);

            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE, key, new GCMParameterSpec(TAG_LENGTH_BITS, iv));
            byte[] plain = cipher.doFinal(ciphertext);
            return new String(plain, StandardCharsets.UTF_8);
        } catch (Exception e) {
            throw new BusinessException(
                    "DECRYPTION_FAILED",
                    "Failed to decrypt PII",
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    e);
        }
    }
}
