set shell := ["bash", "-euo", "pipefail", "-c"]

default:
    @just --list

build:
    swift build --product wedie

test:
    env -u SDKROOT DEVELOPER_DIR="$(env -u DEVELOPER_DIR /usr/bin/xcode-select -p)" /usr/bin/xcrun swift test

check: build test

app:
    ./Scripts/build-app.sh

run:
    ./Scripts/run-app.sh

dmg:
    ./Scripts/build-dmg.sh

clean:
    swift package clean
    rm -rf .build/wedie.app .build/wedie.iconset dist/Wedie.dmg
