"""Single source of truth for the Android PRoot ELF dependency policy."""

NATIVE_FILES = (
    "libproot.so",
    "libproot-loader.so",
    "libtalloc.so",
    "libandroid-shmem.so",
)

# These are Android platform-provided libraries that are safe to leave unbundled.
# In particular, libc++_shared.so is NOT assumed to exist on every Android device;
# if a future native package needs it, the build must bundle and verify it explicitly.
ANDROID_SYSTEM_LIBS = frozenset({
    "libc.so", "libm.so", "libdl.so", "liblog.so", "libandroid.so",
    "libz.so", "libstdc++.so", "libgcc.so", "libunwind.so",
})

BUNDLED_LIBS = frozenset({"libtalloc.so", "libandroid-shmem.so"})


def unresolved_dependencies(needed):
    """Return every DT_NEEDED entry that is neither platform-provided nor bundled."""
    return sorted(set(needed) - ANDROID_SYSTEM_LIBS - BUNDLED_LIBS)
