from importlib.metadata import version, PackageNotFoundError

try:
    antlr_version = version("antlr4-python3-runtime")
except PackageNotFoundError:
    antlr_version = ""

# galop's drop-in lexer and parser (https://github.com/martianoff/galop): PSGalopParser subclasses
# ANTLR's generated PSParser and returns its contexts, and PSGalopLexer gives PSLexer's tokens, so
# the converter is unchanged. Generated next to each runtime's ANTLR output by scripts/compile.sh.
if antlr_version.startswith("4.13.2"):
    from latex2sympy2_extended.gen.antlr4_13_2.PSGalopParser import PSGalopParser as PSParser
    from latex2sympy2_extended.gen.antlr4_13_2.PSGalopLexer import PSGalopLexer as PSLexer
elif antlr_version.startswith("4.11"):
    from latex2sympy2_extended.gen.antlr4_11_0.PSGalopParser import PSGalopParser as PSParser
    from latex2sympy2_extended.gen.antlr4_11_0.PSGalopLexer import PSGalopLexer as PSLexer
elif antlr_version.startswith("4.9.3"):
    from latex2sympy2_extended.gen.antlr4_9_3.PSGalopParser import PSGalopParser as PSParser
    from latex2sympy2_extended.gen.antlr4_9_3.PSGalopLexer import PSGalopLexer as PSLexer
else:
    raise ImportError(
        f"Unsupported ANTLR version {antlr_version}, "
        "only 4.9.3, 4.11.0, and 4.13.2 runtime versions are supported."
    )