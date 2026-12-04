# Cross-platform GNU Make build: Linux/Termux and Windows (MinGW).
#
# Termux dependencies:
#   pkg install clang make pkg-config libpng libjpeg-turbo
# Linux cross-compiler package (compiler only; WIC avoids cross image libraries):
#   x86_64-w64-mingw32-g++
# On Windows, use MSYS2/MinGW with GNU Make and a C++ compiler.

CXX ?= c++
CXXFLAGS ?= -O3 -Wall -Wextra -pedantic -std=c++17
SOURCE := photo2icon.cpp

BUILD_DIR := build

# Windows decodes images with the OS-provided Windows Imaging Component (WIC).
# Linux and Termux decode using libpng and libjpeg.
ifeq ($(OS),Windows_NT)
  EXEEXT ?= .exe
  LDLIBS += -lole32 -luuid -lwindowscodecs
else
  EXEEXT ?=
  PKG_CONFIG ?= pkg-config
  IMAGE_CFLAGS := $(shell $(PKG_CONFIG) --cflags libpng libjpeg 2>/dev/null)
  IMAGE_LIBS := $(shell $(PKG_CONFIG) --libs libpng libjpeg 2>/dev/null)
  CPPFLAGS += $(IMAGE_CFLAGS)
  ifeq ($(strip $(IMAGE_LIBS)),)
    IMAGE_LIBS = -lpng -ljpeg
  endif
  LDLIBS += $(IMAGE_LIBS)
endif

TARGET := $(BUILD_DIR)/photo2icon$(EXEEXT)

# Cross-compile a Windows executable from Linux/Termux using MinGW-w64.
MINGW_CXX ?= x86_64-w64-mingw32-g++
MINGW_CXXFLAGS ?= $(CXXFLAGS)
MINGW_CPPFLAGS ?=
MINGW_LDFLAGS ?=
MINGW_LDLIBS ?= -lole32 -luuid -lwindowscodecs
MINGW_TARGET := $(BUILD_DIR)/photo2icon.exe

.PHONY: all windows clean test

all: $(TARGET)

$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

$(TARGET): $(SOURCE) | $(BUILD_DIR)
	$(CXX) $(CPPFLAGS) $(CXXFLAGS) $(LDFLAGS) -o $@ $< $(LDLIBS)

windows: $(MINGW_TARGET)

$(MINGW_TARGET): $(SOURCE) | $(BUILD_DIR)
	$(MINGW_CXX) $(MINGW_CPPFLAGS) $(MINGW_CXXFLAGS) $(MINGW_LDFLAGS) -o $@ $< $(MINGW_LDLIBS)

clean:
	$(RM) -r $(BUILD_DIR)

test: $(TARGET)
	PHOTO2ICON_BIN=./$(TARGET) python3 -m unittest discover -s tests -v
