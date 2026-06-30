.PHONY: all ipa xcodeproj clean

all: ipa

ipa:
	@chmod +x build.sh
	@./build.sh build

xcodeproj:
	@python3 generate_xcodeproj.py

clean:
	@chmod +x build.sh
	@./build.sh clean
	@rm -rf HWInfo.xcodeproj
	@echo "Cleaned up all build and project artifacts."
