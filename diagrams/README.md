# Architecture Diagrams

The primary sanitized topology diagram is maintained as version-controlled **Mermaid** in the repository root [README.md](../README.md) so it renders cleanly on GitHub and stays diffable alongside `terraform/`.

## Excluded Raw Source Graphics

Two raw PNG files from the source archive were intentionally excluded during sanitization:

1. Original Eraser architecture export — contained institutional resource-group/VNet naming labels (`ISMT_*`) directly inside the rasterized image.
2. Original implementation flowchart PNG — AI-generated graphic containing visible label typos (e.g., `"Deploy NSG S Tiay"`, `"Load Labaar Dabancer"`).

To produce a clean static SVG/PNG export from the sanitized Mermaid diagram, render the block in [README.md](../README.md) via `mermaid-cli` (`mmdc`) or the GitHub Mermaid exporter.
