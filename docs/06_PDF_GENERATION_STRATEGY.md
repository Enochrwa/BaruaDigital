# 6. PDF Generation Strategy

## 6.1 Goals

- Zero-cost, self-hosted PDF rendering (no PDF-as-a-service APIs).
- Professional, print-ready output (correct margins, page breaks, fonts).
- Works for both simple letters (single column, formal letterhead) and structured
  documents (contracts/agreements with sections, numbered clauses, signature
  blocks).
- Mobile-friendly **preview** in the browser before download.

## 6.2 Primary engine: WeasyPrint

[WeasyPrint](https://weasyprint.org/) converts HTML + CSS to PDF and is the
primary engine because:

- Templates are authored once as HTML/CSS (familiar, easy to style with
  Tailwind-like utility classes translated to print CSS).
- Supports `@page` rules for margins, headers/footers, page numbers — important
  for multi-page contracts and agreements.
- Pure Python, no headless browser required (unlike Puppeteer/Playwright), which
  keeps memory footprint low enough for free-tier containers (Render/Railway
  free plans have limited RAM).

### Rendering pipeline

1. `services/document_service.py` renders the template `body` (with placeholders
   substituted) into a Jinja2 HTML layout specific to the template's `category`
   (e.g., `letter_layout.html`, `contract_layout.html`, `agreement_layout.html`).
2. The HTML includes a `<style>` block (or linked print CSS) defining page size
   (A4), margins, font (a widely available, embeddable font such as DejaVu Sans
   or Noto Sans — important for Kinyarwanda/French diacritics).
3. `pdf/generator.py` calls `weasyprint.HTML(string=html).write_pdf()` and returns
   bytes.
4. The API streams the bytes back with
   `Content-Type: application/pdf` and
   `Content-Disposition: attachment; filename="<slug>-<date>.pdf"`.

## 6.3 Fallback engine: ReportLab

[ReportLab](https://www.reportlab.com/opensource/) is kept as a fallback for:

- Environments where WeasyPrint's system dependencies (Pango, Cairo, GDK-Pixbuf)
  cannot be installed (some constrained free-tier build images).
- Very simple single-column letters where a programmatic `canvas`/`Platypus`
  flowable approach is sufficient and faster to render.

`pdf/generator.py` exposes a single interface:

```python
class PDFGenerator(Protocol):
    def render(self, html: str, context: dict) -> bytes: ...
```

with `WeasyPrintGenerator` as the default implementation and
`ReportLabGenerator` as an alternative selected via configuration
(`PDF_ENGINE=weasyprint|reportlab`), so the choice is an environment variable, not
a code change.

## 6.4 Layout templates

Stored in `backend/app/pdf/layouts/` as Jinja2 HTML templates, one per document
"shape":

- `letter_layout.html` — single recipient block, date, body paragraphs,
  signature block. Used by job applications, complaint letters, requests, etc.
- `contract_layout.html` — title, numbered clauses/sections, party blocks,
  signature lines for two parties. Used by employment contracts, rental
  agreements.
- `formal_notice_layout.html` — header with reference number, recipient,
  subject line, body, official closing. Used by legal notices, government
  requests.

Each template's metadata includes a `layout` field referencing one of these.

## 6.5 Preview vs. download

- **Preview**: the frontend requests `/documents/{id}/pdf?inline=true`, which sets
  `Content-Disposition: inline`, and renders it in an `<iframe>` or
  `<embed type="application/pdf">` — works on desktop and most mobile browsers.
- **Download**: same endpoint without `inline=true` sets
  `Content-Disposition: attachment`.
- **Print**: browser-native print of the preview iframe, or direct "Print" button
  that opens the PDF in a new tab (`window.open`) and calls `window.print()`.

## 6.6 Performance and caching

- PDFs are generated on demand; typical letter-length documents render in well
  under a second with WeasyPrint.
- For free-tier CPU constraints, the API can optionally cache the rendered PDF
  bytes for a `generated_documents` row (e.g., in a `pdf_cache` bytea column or
  short-lived in-memory LRU) and invalidate on edit — deferred to post-MVP if
  load testing shows it's needed.

## 6.7 Internationalization in PDFs

- Use a font that covers Latin Extended characters needed for Kinyarwanda and
  French (e.g., **Noto Sans**), embedded via `@font-face` in the print CSS so
  rendering is consistent across environments without relying on system fonts.
- Date/number formatting is locale-aware via a small `utils/i18n.py` helper
  (e.g., `14 June 2026` vs `14 juin 2026` vs `14 Kamena 2026`).
