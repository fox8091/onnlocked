API ?= 30

NDK_ROOT ?= $(or $(ANDROID_NDK_HOME),$(ANDROID_NDK_ROOT))
NDK_CC := $(NDK_ROOT)/toolchains/llvm/prebuilt/linux-$(shell uname -p)/bin/armv7a-linux-androideabi$(API)-clang

.PHONY: all clean

all: onnlocked

onnlocked:
	$(NDK_CC) onnlocked.c -o onnlocked

clean:
	rm -f onnlocked
