package com.vastusetu.security.jwt;

import com.vastusetu.common.exception.BusinessException;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.security.KeyFactory;
import java.security.PrivateKey;
import java.security.PublicKey;
import java.security.spec.PKCS8EncodedKeySpec;
import java.security.spec.X509EncodedKeySpec;
import java.util.Base64;
import org.springframework.core.io.Resource;
import org.springframework.core.io.ResourceLoader;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.util.StreamUtils;

/**
 * Loads RSA-4096 public and private keys from PEM files (classpath: or file:). Keys are loaded
 * once at startup; the same instance is reused for all token operations.
 */
@Component
public class JwtKeyLoader {

    private final ResourceLoader resourceLoader;

    public JwtKeyLoader(ResourceLoader resourceLoader) {
        this.resourceLoader = resourceLoader;
    }

    public PublicKey loadPublicKey(String location) {
        String pem = readPem(location);
        byte[] der = decodePem(pem, "PUBLIC KEY");
        try {
            return KeyFactory.getInstance("RSA").generatePublic(new X509EncodedKeySpec(der));
        } catch (Exception e) {
            throw new BusinessException(
                    "JWT_KEY_LOAD_FAILED",
                    "Failed to parse RSA public key from " + location,
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    e);
        }
    }

    public PrivateKey loadPrivateKey(String location) {
        String pem = readPem(location);
        byte[] der = decodePem(pem, "PRIVATE KEY");
        try {
            return KeyFactory.getInstance("RSA").generatePrivate(new PKCS8EncodedKeySpec(der));
        } catch (Exception e) {
            throw new BusinessException(
                    "JWT_KEY_LOAD_FAILED",
                    "Failed to parse RSA private key from " + location,
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    e);
        }
    }

    private String readPem(String location) {
        Resource resource = resourceLoader.getResource(location);
        try (InputStream in = resource.getInputStream()) {
            return StreamUtils.copyToString(in, StandardCharsets.UTF_8);
        } catch (IOException e) {
            throw new BusinessException(
                    "JWT_KEY_NOT_FOUND",
                    "Cannot read key from " + location,
                    HttpStatus.INTERNAL_SERVER_ERROR,
                    e);
        }
    }

    private byte[] decodePem(String pem, String label) {
        String stripped =
                pem.replace("-----BEGIN " + label + "-----", "")
                        .replace("-----END " + label + "-----", "")
                        .replaceAll("\\s+", "");
        return Base64.getDecoder().decode(stripped);
    }
}
