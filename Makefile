APP := build/Voyager Follow.app
FLAGS := -target $(shell uname -m)-apple-macosx27.3 -swift-version 6 -package-name VoyagerFollow -warnings-as-errors
SOURCES := $(wildcard Sources/*.swift)
.PHONY: all test run
all: build/signed

build/WindowPlacement.o: Sources/WindowPlacement/Placement.swift Makefile
	mkdir -p build
	xcrun swiftc $(FLAGS) -O -parse-as-library -module-name WindowPlacement -emit-module -emit-object $< -o $@

build/signed: $(SOURCES) build/WindowPlacement.o Info.plist Makefile
	mkdir -p "$(APP)/Contents/MacOS"
	plutil -lint Info.plist
	cp Info.plist "$(APP)/Contents/"
	xcrun swiftc $(FLAGS) -O -I build $(SOURCES) build/WindowPlacement.o -o "$(APP)/Contents/MacOS/VoyagerFollow"
	codesign --force --sign - "$(APP)"
	codesign --verify --strict "$(APP)"
	touch $@

test: build/WindowPlacement.o
	xcrun swiftc $(FLAGS) -I build Tests/main.swift build/WindowPlacement.o -o build/tests
	./build/tests

run: all
	open "$(APP)"
