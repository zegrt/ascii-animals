# Web reference tools

The scripts that run the original [ascii-spiders](https://github.com/stackedlol/ascii-spiders) (MIT) under node, on
the port's seeded random stream, live under the git tag `tools/web-reference-2026-12`. They produced the reference
numbers `OceanChecks` compares the port against (`webMathMatchesOriginal`, `orbWebMatchesOriginal`,
`webWorldMatchesOriginal`, `Sources/OceanChecks/WebWorldReference.swift`) and the side-by-side parity page. Those
numbers stay in the checks; the scripts are only needed to regenerate them.

To restore them, with their own README and steps:

```sh
git checkout tools/web-reference-2026-12 -- Tools/web-reference
```
