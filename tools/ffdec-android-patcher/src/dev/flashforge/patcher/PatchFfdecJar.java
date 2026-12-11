package dev.flashforge.patcher;

import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.nio.file.Files;
import java.util.Enumeration;
import java.util.jar.JarEntry;
import java.util.jar.JarFile;
import java.util.jar.JarOutputStream;

import org.objectweb.asm.ClassReader;
import org.objectweb.asm.ClassVisitor;
import org.objectweb.asm.ClassWriter;
import org.objectweb.asm.MethodVisitor;
import org.objectweb.asm.Opcodes;
import org.objectweb.asm.Handle;
import org.objectweb.asm.ConstantDynamic;

/** Rewrites FFDec's desktop ProtectionDomain lookup to an Android-safe bridge. */
public final class PatchFfdecJar {
    private static final String TARGET_OWNER = "java/lang/Class";
    private static final String TARGET_NAME = "getProtectionDomain";
    private static final String TARGET_DESC = "()Ljava/security/ProtectionDomain;";
    private static final String HELPER_OWNER = "dev/flashforge/compat/AndroidClassCompat";
    private static final String HELPER_NAME = "protectionDomain";
    private static final String HELPER_DESC = "(Ljava/lang/Class;)Ljava/security/ProtectionDomain;";

    private PatchFfdecJar() { }

    public static void main(String[] args) throws Exception {
        if (args.length != 2) {
            throw new IllegalArgumentException("Usage: PatchFfdecJar <input.jar> <compat-classes-dir>");
        }
        File jar = new File(args[0]).getCanonicalFile();
        File compatDir = new File(args[1]).getCanonicalFile();
        File helper = new File(compatDir, HELPER_OWNER + ".class");
        if (!jar.isFile() || !helper.isFile()) throw new IllegalStateException("Input JAR or Android compatibility class is missing");

        File temp = new File(jar.getParentFile(), jar.getName() + ".android-patched.tmp");
        int rewrittenCalls = 0;
        int rewrittenClasses = 0;
        try (JarFile input = new JarFile(jar);
             JarOutputStream output = new JarOutputStream(new FileOutputStream(temp))) {
            Enumeration<JarEntry> entries = input.entries();
            while (entries.hasMoreElements()) {
                JarEntry old = entries.nextElement();
                String name = old.getName();
                if (name.equals(HELPER_OWNER + ".class")) continue;
                byte[] bytes;
                try (InputStream stream = input.getInputStream(old)) {
                    bytes = readAll(stream);
                }
                if (name.endsWith(".class") && !name.equals("module-info.class")) {
                    PatchResult patched = patchClass(bytes);
                    if (patched.calls > 0) {
                        bytes = patched.bytes;
                        rewrittenCalls += patched.calls;
                        rewrittenClasses++;
                    }
                }
                JarEntry next = new JarEntry(name);
                next.setTime(0L);
                if (old.getComment() != null) next.setComment(old.getComment());
                output.putNextEntry(next);
                output.write(bytes);
                output.closeEntry();
            }

            JarEntry helperEntry = new JarEntry(HELPER_OWNER + ".class");
            helperEntry.setTime(0L);
            output.putNextEntry(helperEntry);
            output.write(Files.readAllBytes(helper.toPath()));
            output.closeEntry();
        }

        if (rewrittenCalls == 0) {
            temp.delete();
            throw new IllegalStateException("No Class.getProtectionDomain() call sites were found; refusing to produce an unpatched FFDec JAR");
        }
        if (!temp.isFile() || temp.length() == 0L) throw new IllegalStateException("Patched FFDec JAR is empty");
        Files.move(temp.toPath(), jar.toPath(), java.nio.file.StandardCopyOption.REPLACE_EXISTING);
        try (JarFile verify = new JarFile(jar)) {
            if (verify.getJarEntry(HELPER_OWNER + ".class") == null) throw new IllegalStateException("Android compatibility helper was not packaged");
        }
        System.out.println("FFDec Android ART compatibility patch:");
        System.out.println("  rewrittenProtectionDomainCalls=" + rewrittenCalls);
        System.out.println("  rewrittenClasses=" + rewrittenClasses);
        System.out.println("  helper=" + HELPER_OWNER.replace('/', '.'));
        System.out.println("  output=" + jar.getAbsolutePath());
    }

    private static PatchResult patchClass(byte[] input) {
        ClassReader reader = new ClassReader(input);
        ClassWriter writer = new ClassWriter(reader, 0);
        final int[] count = new int[] { 0 };
        ClassVisitor visitor = new ClassVisitor(Opcodes.ASM9, writer) {
            @Override
            public MethodVisitor visitMethod(int access, String name, String descriptor,
                                             String signature, String[] exceptions) {
                MethodVisitor delegate = super.visitMethod(access, name, descriptor, signature, exceptions);
                return new MethodVisitor(Opcodes.ASM9, delegate) {
                    @Override
                    public void visitMethodInsn(int opcode, String owner, String methodName,
                                                String methodDescriptor, boolean isInterface) {
                        if (isTarget(opcode, owner, methodName, methodDescriptor)) {
                            count[0]++;
                            super.visitMethodInsn(Opcodes.INVOKESTATIC, HELPER_OWNER,
                                    HELPER_NAME, HELPER_DESC, false);
                        } else {
                            super.visitMethodInsn(opcode, owner, methodName, methodDescriptor, isInterface);
                        }
                    }

                    @Override
                    public void visitLdcInsn(Object value) {
                        Object patched = patchConstant(value, count);
                        super.visitLdcInsn(patched);
                    }

                    @Override
                    public void visitInvokeDynamicInsn(String name, String descriptor, Handle bootstrapMethodHandle,
                                                       Object... bootstrapMethodArguments) {
                        Handle patchedBootstrap = patchHandle(bootstrapMethodHandle, count);
                        Object[] patchedArguments = new Object[bootstrapMethodArguments.length];
                        for (int index = 0; index < bootstrapMethodArguments.length; index++) {
                            patchedArguments[index] = patchConstant(bootstrapMethodArguments[index], count);
                        }
                        super.visitInvokeDynamicInsn(name, descriptor, patchedBootstrap, patchedArguments);
                    }
                };
            }
        };
        reader.accept(visitor, 0);
        return count[0] == 0 ? new PatchResult(input, 0) : new PatchResult(writer.toByteArray(), count[0]);
    }

    private static boolean isTarget(int opcode, String owner, String name, String descriptor) {
        return opcode == Opcodes.INVOKEVIRTUAL && TARGET_OWNER.equals(owner)
                && TARGET_NAME.equals(name) && TARGET_DESC.equals(descriptor);
    }

    private static Object patchConstant(Object value, int[] count) {
        if (value instanceof Handle) return patchHandle((Handle) value, count);
        if (value instanceof ConstantDynamic) {
            ConstantDynamic dynamic = (ConstantDynamic) value;
            Handle bootstrap = patchHandle(dynamic.getBootstrapMethod(), count);
            Object[] arguments = new Object[dynamic.getBootstrapMethodArgumentCount()];
            for (int i = 0; i < arguments.length; i++) {
                arguments[i] = patchConstant(dynamic.getBootstrapMethodArgument(i), count);
            }
            return new ConstantDynamic(dynamic.getName(), dynamic.getDescriptor(), bootstrap, arguments);
        }
        return value;
    }

    private static Handle patchHandle(Handle handle, int[] count) {
        if (handle != null && handle.getTag() == Opcodes.H_INVOKEVIRTUAL
                && TARGET_OWNER.equals(handle.getOwner()) && TARGET_NAME.equals(handle.getName())
                && TARGET_DESC.equals(handle.getDesc())) {
            count[0]++;
            return new Handle(Opcodes.H_INVOKESTATIC, HELPER_OWNER, HELPER_NAME, HELPER_DESC, false);
        }
        return handle;
    }

    private static byte[] readAll(InputStream input) throws Exception {
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        byte[] buffer = new byte[64 * 1024];
        int count;
        while ((count = input.read(buffer)) >= 0) output.write(buffer, 0, count);
        return output.toByteArray();
    }

    private static final class PatchResult {
        final byte[] bytes;
        final int calls;
        PatchResult(byte[] bytes, int calls) { this.bytes = bytes; this.calls = calls; }
    }
}
