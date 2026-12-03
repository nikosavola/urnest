# Default to listing available recipes
[private]
default:
    @just --list

BUILD_DIR := "build"

# Keep in sync with the typstyle hook's args in .pre-commit-config.yaml.
LINE_WIDTH := "100"

# Run the unit tests (a failing assertion fails the compile)
[group('test')]
test:
    mkdir -p {{ BUILD_DIR }}
    typst compile --root . tests/unit.typ {{ BUILD_DIR }}/unit.pdf

# Format the Typst sources
[group('format')]
fmt:
    typstyle -i --line-width {{ LINE_WIDTH }} lib.typ src tests
