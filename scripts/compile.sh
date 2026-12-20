#!/bin/sh

# Get relative path of the root directory of the project
rdir=`git rev-parse --git-dir`
rel_path="$(dirname "$rdir")"
# Change to that path and run the file
cd $rel_path/src/latex2sympy2_extended

# Create gen directory if it doesn't exist
mkdir -p gen

# Run ANTLR on the grammar file
java -jar ../../antlr-4.13.2-complete.jar PS.g4 -o gen/antlr4_13_2
java -jar ../../antlr-4.11.0-complete.jar PS.g4 -o gen/antlr4_11_0
java -jar ../../antlr-4.9.3-complete.jar PS.g4 -o gen/antlr4_9_3

# Run galop on the grammar file: PSGalopLexer.py and PSGalopParser.py next to each runtime's
# ANTLR output, the lexer and parser antlr_parser.py uses (PSGalopParser subclasses ANTLR's PSParser).
# Set GALOP to a galop binary, or the release below is downloaded and its checksum checked.
GALOP_VERSION=0.16.0
if [ -z "$GALOP" ]; then
    case "$(uname -s)" in
        Linux*) os=linux; ext= ;;
        Darwin*) os=darwin; ext= ;;
        MINGW*|MSYS*|CYGWIN*) os=windows; ext=.exe ;;
        *) echo "galop: no release binary for $(uname -s); set GALOP" >&2; exit 1 ;;
    esac
    case "$(uname -m)" in
        x86_64|amd64) arch=amd64 ;;
        arm64|aarch64) arch=arm64 ;;
        *) echo "galop: no release binary for $(uname -m); set GALOP" >&2; exit 1 ;;
    esac
    asset=galop-$os-$arch$ext
    dir=../../.galop/$GALOP_VERSION
    GALOP=$dir/$asset
    if [ ! -x "$GALOP" ]; then
        url=https://github.com/martianoff/galop/releases/download/$GALOP_VERSION
        mkdir -p $dir
        curl -fsSL -o $dir/$asset $url/$asset && curl -fsSL -o $dir/checksums.txt $url/checksums-sha256.txt || exit 1
        sum=$( (sha256sum $dir/$asset 2>/dev/null || shasum -a 256 $dir/$asset) | cut -d' ' -f1)
        if ! grep -q "^$sum  $asset\$" $dir/checksums.txt; then
            echo "galop: checksum mismatch for $asset" >&2; rm -f $dir/$asset; exit 1
        fi
        chmod +x $GALOP
    fi
fi
for out in gen/antlr4_13_2 gen/antlr4_11_0 gen/antlr4_9_3; do
    $GALOP -Dlanguage=Python3 -Dflavor=antlr -Xexact-output-dir -o $out PS.g4 || exit 1
done
