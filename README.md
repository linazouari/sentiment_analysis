# Arabic Sentiment Analysis Report (R) — Formatted Word Package

This folder contains a Word-formatted version of the report
تقرير: تحليل المشاعر للدارجة بلغة R with a university cover header,
Arabic RTL typography, and a black-and-white academic layout.

## Files

| File | Description |
| --- | --- |
| تقرير_تحليل_المشاعر_للدارجة_بلغة_R.docx | Original source document (unchanged). |
| تقرير_تحليل_المشاعر_للدارجة_بلغة_R.pdf | Original PDF export. |
| تقرير_تحليل_المشاعر_للدارجة_بلغة_R_منسق.docx | Formatted Word document. |
| تقرير_تحليل_المشاعر_للدارجة_بلغة_R_منسق.pdf | Formatted PDF export. |

## Layout Details

- Page size: A4, 1" left/right/bottom margins, 1.45" top margin.
- Page border: single black 1.5 pt border around every page.
- Cover page:
  - Header with the University of Eloued logo in color on both sides.
  - Centered header lines: University of Eloued, Faculty of Exact Sciences,
    Department of Computer Science.
  - Project title and authors only (Lina Zouari Ahmed, Bey Heyam).
  - Thin black horizontal rule below the header.
- Typography:
  - Latin text: Times New Roman.
  - Arabic text: Simplified Arabic, RTL, with right-aligned headings and
    justified body paragraphs.
  - All document text is black; no document colors or shading.
- Content pages:
  - Original report text preserved unchanged.
  - One manual page break after the cover; content starts on page 2.
  - Rebuilt table with black borders, white cells, centered columns,
    bold repeating header row.
  - Centered page numbers in the footer.
- University logo: extracted from TP05_Report(1).pdf, cropped from its
  cover page, and kept in its original colors.

## Requirements

To rebuild or modify the document programmatically:

- Python 3.11+
- python-docx
- pymupdf
- Pillow
- WPS Office (optional, for DOCX-to-PDF export)

Install the Python packages:

pip install python-docx pymupdf Pillow

## Regenerating the PDF from the DOCX

Using WPS Office COM automation in PowerShell:

$doc = "C:\Users\LAPTA\OneDrive\Documents\work\تقرير_تحليل_المشاعر_للدارجة_بلغة_R_منسق.docx"
$pdf = "C:\Users\LAPTA\OneDrive\Documents\work\تقرير_تحليل_المشاعر_للدارجة_بلغة_R_منسق.pdf"

$wps = New-Object -ComObject KWPS.Application
$wps.Visible = $false
$d = $wps.Documents.Open($doc, $false, $true)
$d.ExportAsFixedFormat($pdf, 17)
$d.Close(0)
$wps.Quit()

## Notes

- The original DOCX is never overwritten.
- Text content is unchanged; only layout, fonts, header, table styling, and
  the added second author name (Bey Heyam) were applied.
- The only colored element is the university logo; everything else is black
  and white.
