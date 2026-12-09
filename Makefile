# Builds Hues.app from the Xcode project.
#
# Prerequisites:
#   - Xcode (from the App Store) with the command line tools
#   - Accept the Xcode license once:  sudo xcodebuild -license accept

XCODEPROJ = Hues.xcodeproj
TARGET    = Hues
CONFIG    = Release
BUILDDIR  = build

.PHONY: build run clean

build:
	xcodebuild -project $(XCODEPROJ) -scheme $(TARGET) -configuration $(CONFIG) -derivedDataPath $(BUILDDIR) build
	rm -rf $(BUILDDIR)/$(TARGET).app
	cp -R $(BUILDDIR)/Build/Products/$(CONFIG)/$(TARGET).app $(BUILDDIR)/$(TARGET).app
	@echo "Built $(BUILDDIR)/$(TARGET).app"

run: build
	open $(BUILDDIR)/$(TARGET).app

clean:
	rm -rf $(BUILDDIR)
