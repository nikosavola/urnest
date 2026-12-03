# Default to listing available recipes
[private]
default:
    @just --list

BUILD_DIR := "build"
PACKAGE_CHECK := "ghcr.io/typst/package-check@sha256:713c0fd1d79258f6772802512259b5b06e744d3cc833ac2dcb34710a8a6d63ca"

# Keep in sync with the typstyle hook's args in .pre-commit-config.yaml.
LINE_WIDTH := "100"

# Run the Tytanic tests, then check the text the render test prints (needs tt and pdftotext)
[group('test')]
test:
    #!/usr/bin/env sh
    set -eu
    mkdir -p {{ BUILD_DIR }}
    tt run
    # Typst lists links before the show rule runs, so only the PDF text shows what a reader sees.
    typst compile --root . tests/render/test.typ {{ BUILD_DIR }}/render.pdf
    text=$(pdftotext -layout {{ BUILD_DIR }}/render.pdf -)
    for want in 'URN:NBN:fi:a-1' 'URN:NBN:fi:b-2' 'https://example.com/c' 'Sources' 'my thesis' '(A, 2001; B, 2002; C, 2003)'; do
        printf '%s' "$text" | grep -qF -- "$want" || { echo "render.pdf lacks '$want'" >&2; exit 1; }
    done
    if printf '%s' "$text" | grep -q 'urn\.fi'; then echo "render.pdf shows a resolver URL" >&2; exit 1; fi
    echo "tests passed"

# Run the property tests on random seeds, for more cases than `test` does. Needs only typst.
[group('test')]
soak runs="20" cases="1000":
    #!/usr/bin/env sh
    set -eu
    mkdir -p {{ BUILD_DIR }}
    for _ in $(seq 1 {{ runs }}); do
        seed=$(od -An -N4 -tu4 /dev/urandom | tr -d ' ')
        echo "seed $seed"
        for t in props-urn props-bibtex props-fuzz props-render; do
            typst compile --root . --input "seed=$seed" --input "cases={{ cases }}" \
                "tests/$t/test.typ" {{ BUILD_DIR }}/soak.pdf
        done
    done

# Format the Typst sources
[group('format')]
fmt:
    typstyle -i --line-width {{ LINE_WIDTH }} lib.typ src tests

# Render the README example to example/example.svg
[group('build')]
example:
    typst compile --root . example/example.typ example/example.svg
    # Typst writes no final newline, which the end-of-file hook wants.
    printf '\n' >> example/example.svg

# Assemble the Typst Universe bundle in build/packages/ and compile a document against it
[group('package')]
package:
    #!/usr/bin/env sh
    set -eu
    name=$(sed -n 's/^name = "\(.*\)"/\1/p' typst.toml)
    version=$(sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)
    root="{{ BUILD_DIR }}/packages"
    out="$root/preview/$name/$version"
    rm -rf "$root"
    mkdir -p "$out/example"
    cp typst.toml lib.typ README.md LICENSE "$out/"
    cp -r src "$out/src"
    # Excluded from the download but linked from the README.
    for img in $(grep -oE 'example/[a-z-]+\.(png|svg)' README.md | sort -u); do
        cp "$img" "$out/$img"
    done
    printf '#import "@preview/%s:%s": *\n@savola2023\n#urn-bibliography(read("/example/refs.bib"))\n' \
        "$name" "$version" > {{ BUILD_DIR }}/consumer.typ
    typst compile --root . --package-path "$root" {{ BUILD_DIR }}/consumer.typ {{ BUILD_DIR }}/consumer.pdf
    echo "Bundle in $out"

# Lint the bundle with typst-package-check, the linter Universe runs (needs docker)
[group('package')]
package-check: package
    #!/usr/bin/env sh
    set -eu
    name=$(sed -n 's/^name = "\(.*\)"/\1/p' typst.toml)
    version=$(sed -n 's/^version = "\(.*\)"/\1/p' typst.toml)
    # --offline skips the network checks, like whether the repository URL exists yet.
    docker run --rm --platform linux/amd64 -v "$PWD/{{ BUILD_DIR }}/packages/preview/$name/$version":/data \
        {{ PACKAGE_CHECK }} check --offline
