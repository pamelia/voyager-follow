APP := build/Voyager Follow.app
FLAGS := -target $(shell uname -m)-apple-macosx27.3 -warnings-as-errors
SOURCES := $(wildcard Sources/*.swift)
.PHONY: all test run
all: build/signed

build/signed: $(SOURCES) Info.plist Makefile
	mkdir -p "$(APP)/Contents/MacOS"
	plutil -lint Info.plist
	cp Info.plist "$(APP)/Contents/"
	xcrun swiftc $(FLAGS) -O $(SOURCES) -o "$(APP)/Contents/MacOS/VoyagerFollow"
	codesign --force --sign - "$(APP)"
	codesign --verify --strict "$(APP)"
	touch $@

test:
	mkdir -p build
	xcrun swiftc $(FLAGS) Sources/Placement.swift Tests/main.swift -o build/tests
	./build/tests

run: all
	open "$(APP)"
