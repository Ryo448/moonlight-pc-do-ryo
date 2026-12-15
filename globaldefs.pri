# Support debug and release builds from command line for CI
CONFIG += debug_and_release

# Ensure symbols are always generated
CONFIG += force_debug_info

# Disable asserts on release builds
CONFIG(release, debug|release) {
    DEFINES += NDEBUG
}

# Enable CFG, EHCont, PAC, and CET
*-msvc {
    # Store debug information in object files with the VS 2026 toolset.
    # This avoids C1902 when the compiler cannot use its PDB server.
    greaterThan(QMAKE_MSC_VER, 1949):!skip-local-runtime {
        QMAKE_CFLAGS -= -FS
        QMAKE_CXXFLAGS -= -FS
        QMAKE_CFLAGS_DEBUG -= -Zi
        QMAKE_CFLAGS_DEBUG += -Z7
        QMAKE_CXXFLAGS_DEBUG -= -Zi
        QMAKE_CXXFLAGS_DEBUG += -Z7
        QMAKE_CFLAGS_RELEASE_WITH_DEBUGINFO -= -Zi
        QMAKE_CFLAGS_RELEASE_WITH_DEBUGINFO += -Z7
        QMAKE_CXXFLAGS_RELEASE_WITH_DEBUGINFO -= -Zi
        QMAKE_CXXFLAGS_RELEASE_WITH_DEBUGINFO += -Z7
    }

    QMAKE_CFLAGS += -guard:cf -guard:ehcont
    QMAKE_CXXFLAGS += -guard:cf -guard:ehcont
    QMAKE_LFLAGS += -guard:cf -guard:ehcont

    contains(QT_ARCH, x86_64) {
        QMAKE_LFLAGS += -cetcompat
    }

    contains(QT_ARCH, arm64) {
        QMAKE_CFLAGS += -guard:signret
        QMAKE_CXXFLAGS += -guard:signret
    }
}

# Enable ASan for Linux or macOS
#CONFIG += sanitizer sanitize_address

# Enable ASan for Windows
#QMAKE_CFLAGS += -fsanitize=address
#QMAKE_CXXFLAGS += -fsanitize=address
#QMAKE_LFLAGS += -incremental:no

# Propagate environment variable flags
QMAKE_CFLAGS   += $$(CFLAGS)
QMAKE_CXXFLAGS += $$(CXXFLAGS)
QMAKE_LFLAGS   += $$(LDFLAGS)
