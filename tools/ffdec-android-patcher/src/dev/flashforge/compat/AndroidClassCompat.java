package dev.flashforge.compat;

import java.net.URL;
import java.security.CodeSource;
import java.security.PermissionCollection;
import java.security.Permissions;
import java.security.Permission;
import java.util.Enumeration;
import java.security.Principal;
import java.security.ProtectionDomain;
import java.security.cert.Certificate;

/**
 * Android ART may return a null ProtectionDomain (or a domain with no CodeSource)
 * for classes converted from embedded JARs into DEX. Desktop FFDec code sometimes
 * dereferences Class.getProtectionDomain().getCodeSource(). This bridge provides a
 * non-null, conservative domain without granting any permissions.
 */
public final class AndroidClassCompat {
    private AndroidClassCompat() { }

    public static ProtectionDomain protectionDomain(Class<?> owner) {
        ProtectionDomain original = null;
        try {
            if (owner != null) original = owner.getProtectionDomain();
        } catch (Throwable ignored) {
            // Fall through to the synthetic read-only compatibility domain.
        }

        if (original != null) {
            try {
                if (original.getCodeSource() != null) return original;
            } catch (Throwable ignored) {
                // Android's synthetic ProtectionDomain can expose incomplete metadata.
            }
        }

        URL location = resolveContainer(owner);
        CodeSource source = new CodeSource(location, (Certificate[]) null);
        // Copy only the permissions explicitly present in the original domain.
        // Never pass a null PermissionCollection here: on some runtimes that asks
        // the global Policy for permissions and can unexpectedly broaden access.
        Permissions safePermissions = new Permissions();
        Principal[] principals = null;
        ClassLoader loader = null;
        if (original != null) {
            try {
                PermissionCollection originalPermissions = original.getPermissions();
                if (originalPermissions != null) {
                    Enumeration<Permission> elements = originalPermissions.elements();
                    while (elements.hasMoreElements()) safePermissions.add(elements.nextElement());
                }
            } catch (Throwable ignored) { }
            try { principals = original.getPrincipals(); } catch (Throwable ignored) { }
            try { loader = original.getClassLoader(); } catch (Throwable ignored) { }
        }
        safePermissions.setReadOnly();
        return original != null
                ? new ProtectionDomain(source, safePermissions, loader, principals)
                : new ProtectionDomain(source, safePermissions);
    }

    private static URL resolveContainer(Class<?> owner) {
        if (owner != null) {
            try {
                String classResource = "/" + owner.getName().replace('.', '/') + ".class";
                URL candidate = containerUrl(owner.getResource(classResource));
                if (candidate != null) return candidate;
            } catch (Throwable ignored) { }

            try {
                ClassLoader loader = owner.getClassLoader();
                if (loader != null) {
                    URL candidate = containerUrl(loader.getResource("META-INF/flashforge-ffdec.properties"));
                    if (candidate != null) return candidate;
                }
            } catch (Throwable ignored) { }
        }
        try { return new URL("file:/"); } catch (Exception impossible) { return null; }
    }

    private static URL containerUrl(URL resource) {
        if (resource == null) return null;
        try {
            String external = resource.toExternalForm();
            if (external.startsWith("jar:")) {
                int bang = external.indexOf("!/");
                if (bang > 4) return new URL(external.substring(4, bang));
            }
            if (external.startsWith("file:")) {
                int marker = external.indexOf("/META-INF/");
                if (marker > 0) return new URL(external.substring(0, marker));
                if (external.endsWith(".class")) {
                    int slash = external.lastIndexOf('/');
                    if (slash > 5) return new URL(external.substring(0, slash + 1));
                }
                return resource;
            }
        } catch (Throwable ignored) { }
        return null;
    }
}
