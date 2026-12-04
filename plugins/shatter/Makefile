TARGET  := shatter.so
SRC     := main.cpp Shatter.cpp Impact.cpp
STAMP   := .hyprland-version
VERSION := $(shell grep -h GIT_COMMIT_HASH $$(pkg-config --variable=includedir hyprland)/hyprland/src/version.h 2>/dev/null)

CXXFLAGS += -shared -fPIC -O2 -std=c++23 -fno-gnu-unique
CXXFLAGS += $(shell pkg-config --cflags hyprland pixman-1 libdrm)
LDLIBS   += -lGLESv2

all: $(TARGET)

$(STAMP): FORCE
	@echo '$(VERSION)' | cmp -s - $@ || echo '$(VERSION)' > $@

$(TARGET): $(SRC) globals.hpp Shatter.hpp Impact.hpp $(STAMP)
	$(CXX) $(CXXFLAGS) $(SRC) -o $@ $(LDLIBS)

clean:
	rm -f $(TARGET) $(STAMP)

FORCE:

.PHONY: all clean FORCE
