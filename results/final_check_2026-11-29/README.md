# Fresh-directory verification, 29 November 2026

The `timing/` and `memory/` directories retain the main summary, CSV, status and metadata files as plain text. Each `raw_logs.zip` contains every original file from that completed run, including the same summary files and all individual stdout, stderr, build and exit logs. The archives reduce the number of files uploaded through GitHub's web interface; no measured values were changed.

The sources and scripts were copied to a new directory within the existing Ubuntu WSL installation, then rebuilt and run. This verifies the workflow on the same machine, not on an independent clean machine. See `docs/final_validation.md` and `docs/final_report.md` at the repository root.
