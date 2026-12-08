# data_grid_view

A Flutter widget similar to Winform/ASP.NET DataGridView, with sorting, row selection, XLS/PDF export and direct printing support.

## Features

* Table format with row headers and column headers
* Sortable columns (tap a header: ascending → descending → unsorted) with a Material sorting icon
* Row selection highlight and `onRowClick` callback
* Zebra striping and theme-aware colors (follows your `ColorScheme`, light and dark)
* Empty state with a customizable message (`emptyMessage`)
* Export buttons with icons: PDF (`showExportPDFButton`) and XLS (`showExportExcelButton`)
* Direct printing and print preview
* Extra columns support (`additonalColumnsLeft` / `additonalColumnsRight`), including text, icon and button cells
* Footer totals row, per-column header texts, widths and alignments
* Mobile list view (`autoMobileView`) for phone screens

## Usage

```dart
DataGridView(
  data: myRows, // List<Map<String, dynamic>>
  onRowClick: (rowIndex, row) { ... },
  showExportExcelButton: true,
  showExportPDFButton: true,
)
```

See the [example](example/lib/main.dart) for a complete demo (sorting, export, selection, footer, empty state).

