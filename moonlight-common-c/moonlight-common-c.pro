#-------------------------------------------------
#
# Project created by QtCreator 2018-05-05T17:41:00
#
#-------------------------------------------------

QT -= core gui

TARGET = moonlight-common-c
TEMPLATE = lib

# Build a static library
CONFIG += staticlib

# Include global qmake defs
include(../globaldefs.pri)

win32 {
    contains(QT_ARCH, i386) {
        INCLUDEPATH += $$PWD/../libs/windows/include/x86
    }
    contains(QT_ARCH, x86_64) {
        INCLUDEPATH += $$PWD/../libs/windows/include/x64
    }
    contains(QT_ARCH, arm64) {
        INCLUDEPATH += $$PWD/../libs/windows/include/arm64
    }

    INCLUDEPATH += $$PWD/../libs/windows/include
    DEFINES += HAS_QOS_FLOWID=1 HAS_PQOS_FLOWID=1
}
macx:!disable-prebuilts {
    INCLUDEPATH += $$PWD/../libs/mac/include
}
unix:if(!macx|disable-prebuilts) {
    CONFIG += link_pkgconfig
    PKGCONFIG += openssl expat
}

COMMON_C_DIR = $$PWD/moonlight-common-c
ENET_DIR = $$COMMON_C_DIR/enet
VELVET_CORE = $$OUT_PWD/velvet-core
VELVET_PATCH = $$PWD/velvet-protocol.patch
QMAKE_INTERNAL_INCLUDED_FILES += $$VELVET_PATCH

# Patch a build-directory copy so the pinned upstream submodule stays pristine.
!build_pass {
    !mkpath($$VELVET_CORE/src): error("Cannot create the Velvet core build directory.")
    coreSource = $$system_quote($$system_path($$COMMON_C_DIR/src))
    coreDestination = $$system_quote($$system_path($$VELVET_CORE/src))
    equals(QMAKE_HOST.os, Windows) {
        !system(copy /Y $${coreSource}\\* $$coreDestination > NUL): error("Cannot copy the Moonlight core sources.")
    } else {
        !system(cp $${coreSource}/* $$coreDestination): error("Cannot copy the Moonlight core sources.")
    }
    !system(git -C $$system_quote($$system_path($$VELVET_CORE)) apply --no-index $$system_quote($$system_path($$VELVET_PATCH))) {
        error("Cannot apply the Velvet protocol patch to moonlight-common-c. Check the pinned submodule revision.")
    }
}

SOURCES += \
    $$ENET_DIR/callbacks.c \
    $$ENET_DIR/compress.c \
    $$ENET_DIR/host.c \
    $$ENET_DIR/list.c \
    $$ENET_DIR/packet.c \
    $$ENET_DIR/peer.c \
    $$ENET_DIR/protocol.c \
    $$ENET_DIR/unix.c \
    $$ENET_DIR/win32.c \
    $$COMMON_C_DIR/nanors/deps/obl/oblas_common.c \
    $$COMMON_C_DIR/nanors/deps/obl/oblas_lite.c \
    $$COMMON_C_DIR/nanors/rs.c \
    $$VELVET_CORE/src/AudioStream.c \
    $$VELVET_CORE/src/ByteBuffer.c \
    $$VELVET_CORE/src/Connection.c \
    $$VELVET_CORE/src/ConnectionTester.c \
    $$VELVET_CORE/src/ControlStream.c \
    $$VELVET_CORE/src/FakeCallbacks.c \
    $$VELVET_CORE/src/InputStream.c \
    $$VELVET_CORE/src/LinkedBlockingQueue.c \
    $$VELVET_CORE/src/Misc.c \
    $$VELVET_CORE/src/Pairing.c \
    $$VELVET_CORE/src/Platform.c \
    $$VELVET_CORE/src/PlatformCrypto.c \
    $$VELVET_CORE/src/PlatformSockets.c \
    $$VELVET_CORE/src/RtpAudioQueue.c \
    $$VELVET_CORE/src/RtpVideoQueue.c \
    $$VELVET_CORE/src/RtspConnection.c \
    $$VELVET_CORE/src/RtspParser.c \
    $$VELVET_CORE/src/SdpGenerator.c \
    $$VELVET_CORE/src/SimpleStun.c \
    $$VELVET_CORE/src/VideoDepacketizer.c \
    $$VELVET_CORE/src/VideoFormats.c \
    $$VELVET_CORE/src/VideoStream.c
HEADERS += \
    $$VELVET_CORE/src/Limelight.h
INCLUDEPATH += \
    $$ENET_DIR/include \
    $$VELVET_CORE/src \
    $$COMMON_C_DIR/nanors \
    $$COMMON_C_DIR/nanors/deps \
    $$COMMON_C_DIR/nanors/deps/obl
DEFINES += HAS_SOCKLEN_T

CONFIG(debug, debug|release) {
    # Enable asserts on debug builds
    DEFINES += LC_DEBUG
}

# Enable support for C11 atomics on MSVC
*-msvc {
    QMAKE_CFLAGS += -std:c11 -experimental:c11atomics
}

# Disable unused parameter warnings on GCC and Clang
*-g++|*-clang* {
    QMAKE_CFLAGS_WARN_ON += -Wno-unused-parameter
}
