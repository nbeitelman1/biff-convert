# biff-convert

**Convert legacy BIFF `.xls` spreadsheets to modern `.xlsx` — in bulk, preserving folder structure.**

## The problem

Spreadsheets saved in the old BIFF format (the binary `.xls` format used by Excel in the 1990s and early 2000s) are a quiet archival hazard. Modern document pipelines, search indexers, and parsing libraries increasingly choke on them — files that opened fine decades ago fail ingestion today, and their contents effectively disappear from any system built on current tooling.

That is exactly what happened during a personal document-archive rescue: roughly a thousand legacy `.xls` files in the archive could not be read by the modern stack doing the indexing. They weren't corrupt. They were just old.

## How it works

`biff-convert` is a small Bash script built around LibreOffice's headless converter (`soffice`), which still understands BIFF:

1. Recursively finds every `.xls` file under an input directory.
2. Converts each file to `.xlsx` with `soffice --headless --convert-to xlsx`.
3. Mirrors the input folder structure in the output directory, so converted twins land next to where their originals sat in the tree.
4. Reports a simple count at the end: `converted C of N`.

The original version of this script ran the conversion inside a Docker container that already had LibreOffice installed; this published version is generalized to use a local `soffice` binary and plain input/output directory arguments, so it works anywhere LibreOffice runs.

## Usage

```bash
# Requires LibreOffice on PATH (soffice)
./biff-convert.sh [INPUT_DIR] [OUTPUT_DIR]

# Defaults: INPUT_DIR=./in  OUTPUT_DIR=./out
./biff-convert.sh ~/Downloads/old-spreadsheets ~/Downloads/converted
```

Environment variables:

- `SOFFICE` — path to the LibreOffice binary (default: `soffice`)
- `LOG_FILE` — if set, progress lines are also appended to this file

Run `./biff-convert.sh --help` for the built-in usage text.

## Field result

Built to rescue a personal document archive. In its first real run it staged **1,032 legacy `.xls` files and converted 1,032 of 1,032** to `.xlsx`, and the converted twins ingested cleanly into the archive system that had rejected the originals.

## Notes

- Original `.xls` files are never modified — conversion reads from the input tree and writes only to the output tree.
- Conversion fidelity is LibreOffice's: cell values and basic formatting carry over; exotic macros and very old BIFF quirks are best-effort.

## License

MIT — see [LICENSE](LICENSE).
