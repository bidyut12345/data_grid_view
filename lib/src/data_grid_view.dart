library data_grid_view;

import 'dart:io';
import 'dart:math';

import 'package:data_grid_view/src/data_grid_view_cell.dart';
import 'package:data_grid_view/src/data_grid_view_column.dart';
import 'package:data_grid_view/src/data_grid_view_controller.dart';
import 'package:data_grid_view/src/data_grid_view_header_cells.dart';
import 'package:data_grid_view/src/generate_pdf.dart';
import 'package:data_grid_view/src/generate_rowheight_columnwidth.dart';
import 'package:data_grid_view/src/generate_xls.dart';
import 'package:data_grid_view/src/print_preview.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:linked_scroll_controller/linked_scroll_controller.dart';
import 'package:collection/collection.dart';
import 'package:pdf/pdf.dart';

export 'data_grid_view_column.dart';
export 'data_grid_view_cell.dart';

double _extraCellPadding = 2.0;

class DataGridView extends StatefulWidget {
  const DataGridView({
    Key? key,
    required this.data,
    this.isFooter = false,
    this.isRowheader = true,
    this.defaultColumnWidth = 20,
    this.defaultRowHeight = 30,
    this.defaultRowHeaderWidth = 45,
    this.additonalColumnsLeft,
    this.autoGenerateColumns = true,
    this.additonalColumnsRight,
    this.autoGenerateColumnDetails,
    this.scrollBarThickness = 40,
    this.maxColumnWidth = 300,
    this.showExportExcelButton = false,
    this.showExportPDFButton = false,
    this.columnHeaderColor,
    this.rowHeaderColor,
    this.dataColumnHeadertexts,
    this.dataColumnWidths,
    this.hiddenDataColumns,
    this.controller,
    this.textColor,
    this.headerAlignment = Alignment.center,
    this.cellAlignment = Alignment.center,
    this.headerFontSize = 16,
    this.cellFontSize = 14,
    this.cellPadding = const EdgeInsets.all(5),
    this.headerPadding = const EdgeInsets.all(5),
    this.footerPadding = const EdgeInsets.all(5),
    this.dataColumnAlignments,
    this.dataColumnPadding,
    this.allowFilter = false,
    this.fieldTypes,
    // this.dateFormat = "dd/MM/yyyy",
    this.autoMobileView = true,
    this.mobileView,
    this.headerTextColor,
    this.footerData,
    this.isLandscapePreview = false,
    this.onPreviewClose,
    this.isHtmlView = false,
    this.hideHorizontalScroll = false,
    this.scrollbarAboveContent = true,
    this.itemsPerPage = 250,
    this.mobileItemsPerPage = 50,
    this.onRowClick,
    this.cellFormat,
    this.mobileRowBuilder,
    this.maxRowHeight = 100,
    this.emptyMessage = "No data available",
  }) : super(key: key);

  final List<Map<String, dynamic>> data;
  final bool isFooter;
  final bool autoGenerateColumns;
  final bool isRowheader;
  final double defaultColumnWidth;
  final double maxColumnWidth;
  final double defaultRowHeight;
  final double defaultRowHeaderWidth;
  final double maxRowHeight;
  final String emptyMessage;
  final List<DataGridViewColumn>? additonalColumnsLeft;
  final List<DataGridViewColumn>? additonalColumnsRight;
  final List<DataGridViewColumn>? autoGenerateColumnDetails;
  final double scrollBarThickness;
  final bool showExportExcelButton;
  final bool showExportPDFButton;
  final Color? columnHeaderColor;
  final Color? rowHeaderColor;
  final Map<String, String>? dataColumnHeadertexts;
  final Map<String, String>? footerData;
  final Map<String, Alignment>? dataColumnAlignments;
  final Map<String, EdgeInsets>? dataColumnPadding;
  final Map<String, double>? dataColumnWidths;
  final List<String>? hiddenDataColumns;
  final DataGridViewController? controller;
  final Color? textColor;
  final Color? headerTextColor;
  final Alignment headerAlignment;
  final Alignment cellAlignment;
  final EdgeInsets cellPadding;
  final EdgeInsets headerPadding;
  final EdgeInsets footerPadding;
  final Map<String, String>? fieldTypes;

  final double headerFontSize;
  final double cellFontSize;
  final bool allowFilter;
  // final String dateFormat;
  // final bool showS
  final bool autoMobileView;
  final bool? mobileView;
  final bool isLandscapePreview;
  final Function? onPreviewClose;
  final bool isHtmlView;
  final bool hideHorizontalScroll;
  final bool scrollbarAboveContent;
  final int itemsPerPage;
  final int? mobileItemsPerPage;
  final Function(int rowIndex, Map<String, dynamic>)? onRowClick;
  final String Function(int rowIndex, String fieldName, dynamic value)? cellFormat;

  final Widget Function(int rowIndex, Map<String, dynamic> rowdata, List<Widget> actions)? mobileRowBuilder;

  @override
  State<DataGridView> createState() => _DataGridViewState();
}

class _DataGridViewState extends State<DataGridView> {
  late LinkedScrollControllerGroup horizontalMainScrollController;
  late LinkedScrollControllerGroup verticalMainScrollController;
  late ScrollController columnHeaderVerticalController;
  late ScrollController rowsVerticalController;
  late ScrollController footerVerticalController;

  late ScrollController rowHeaderVerticalController;
  late ScrollController listViewVerticalController;
  late ScrollController verticalScrollbarController;

  final ScrollController _mobileScrollController = ScrollController();

  List<Map<String, dynamic>> filterdata = [];
  bool isMobileView = false;

  int get currentItemsPerPage {
    if (isMobileView) {
      if (widget.mobileItemsPerPage != null) {
        return widget.mobileItemsPerPage!;
      }
      return widget.itemsPerPage > 50 ? 50 : widget.itemsPerPage;
    }
    return widget.itemsPerPage;
  }

  @override
  void initState() {
    super.initState();
    filterdata = widget.data;

    if (!widget.isHtmlView) {
      horizontalMainScrollController = LinkedScrollControllerGroup();
      verticalMainScrollController = LinkedScrollControllerGroup();
      columnHeaderVerticalController = horizontalMainScrollController.addAndGet();
      rowsVerticalController = horizontalMainScrollController.addAndGet();
      footerVerticalController = horizontalMainScrollController.addAndGet();
      rowHeaderVerticalController = verticalMainScrollController.addAndGet();
      listViewVerticalController = verticalMainScrollController.addAndGet();
      verticalScrollbarController = verticalMainScrollController.addAndGet();
    }
    if (widget.controller != null) {
      widget.controller?.resetFilterAndSort = () {
        sortData = {};
        filterIinfo = {};
      };
      widget.controller?.generatePdf =
          ({String fileName = "Report.pdf", double scale = 1.0, String reportHeaderText = "Report"}) async {
        await _generatePDF(fileName: fileName, scale: scale, reportHeaderText: reportHeaderText);
      };
      widget.controller?.generateXls = ({String fileName = "Report.xlsx", String reportHeaderText = "Report"}) async {
        await _generateXls(fileName: fileName, reportHeaderText: reportHeaderText);
      };
      widget.controller?.printPreview =
          ({double scale = 1.0, String reportHeaderText = "Report", String reportSubHeaderText = ""}) {
        _printPreview(scale: scale, reportHeaderText: reportHeaderText, reportSubHeaderText: reportSubHeaderText);
      };
    }
    // debugPrint("DataGridView initstate");
    if (widget.autoMobileView) {
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        isMobileView = true;
      }
    }
    if (widget.mobileView != null) {
      isMobileView = widget.mobileView!;
    }
  }

  _generatePDF(
      {String fileName = "Report.pdf",
      double scale = 1.0,
      String reportHeaderText = "Report",
      String reportSubHeaderText = ""}) {
    savePdf(
      widget,
      filterdata,
      reportHeaderText,
      reportSubHeaderText,
      PdfPageFormat.a4.copyWith(marginLeft: 20, marginTop: 20, marginRight: 20, marginBottom: 20),
      columnWidths,
      widget.defaultColumnWidth,
      fileName,
      widget.hiddenDataColumns ?? [],
      scale: scale,
    );
  }

  _printPreview({double scale = 1.0, String reportHeaderText = "Report", String reportSubHeaderText = ""}) {
    reporttitle = reportHeaderText;
    reportsubtitle = reportSubHeaderText;
    showPrintPreview = !showPrintPreview;
    previewScale = scale;
    setState(() {});
  }

  String filename = "";
  String reporttitle = "";
  String reportsubtitle = "";
  double previewScale = 1.0;
  Future _generateXls({String fileName = "Report.xlsx", String reportHeaderText = "Report"}) async {
    await generateExcel(filterdata, fileName, reportHeaderText, widget.hiddenDataColumns, widget.footerData);
  }

  Map<String, double> columnWidths = {};
  Map<int, double> rowHeights = {};
  double headerHeight = 0;

  int? _selectedRowIndex;

  // Resolved colors that fall back to the active theme when not explicitly provided.
  Color get _effTextColor => widget.textColor ?? Theme.of(context).colorScheme.onSurface;
  Color get _effHeaderColor => widget.columnHeaderColor ?? Theme.of(context).dividerColor;
  Color get _effRowHeaderColor => widget.rowHeaderColor ?? _effHeaderColor;
  Color get _effStripeColor => Theme.of(context).colorScheme.onSurface.withOpacity(0.045);

  @override
  void dispose() {
    _mobileScrollController.dispose();
    super.dispose();
  }

  bool showPrintPreview = false;
  @override
  Widget build(BuildContext context) {
    // if (!widget.isHtmlView) {
    //   horizontalMainScrollController = LinkedScrollControllerGroup();
    //   verticalMainScrollController = LinkedScrollControllerGroup();
    //   columnHeaderVerticalController = horizontalMainScrollController.addAndGet();
    //   rowsVerticalController = horizontalMainScrollController.addAndGet();
    //   footerVerticalController = horizontalMainScrollController.addAndGet();
    //   rowHeaderVerticalController = verticalMainScrollController.addAndGet();
    //   listViewVerticalController = verticalMainScrollController.addAndGet();
    //   verticalScrollbarController = verticalMainScrollController.addAndGet();
    // }
    // debugPrint("DataGridView Build");
    headerHeight = widget.defaultRowHeight;
    bool isScrollVisible = (kIsWeb ? true : Platform.isLinux || Platform.isMacOS || Platform.isWindows);
    double scrollBarThickness = isScrollVisible ? widget.scrollBarThickness : 5;
    getFiltereData();
    applySort();
    if (showPrintPreview) {
      return PrintPreviewDataGrid(
        dg: widget,
        reportTitle: reporttitle,
        reportSubTitle: reportsubtitle,
        filterData: filterdata,
        columnWidths: columnWidths,
        filename: filename,
        isLandscapePreview: widget.isLandscapePreview,
        scale: previewScale,
        onclose: () {
          showPrintPreview = !showPrintPreview;
          if (widget.onPreviewClose != null) {
            widget.onPreviewClose!();
          }
          setState(() {});
        },
      );
    }
    // if (widget.isHtmlView && filterdata.isNotEmpty) {
    //   return DgWebView(
    //     dg: widget,
    //     filterdata: filterdata,
    //   );
    // }
    if (isMobileView) {
      final int perPage = currentItemsPerPage;
      final int totalItems = filterdata.length;
      final int totalPages = (totalItems <= 0 || perPage <= 0) ? 1 : (totalItems / perPage).ceil();
      if (currentPageNumber >= totalPages) {
        currentPageNumber = 0;
      }
      final int startIndex = currentPageNumber * perPage;
      final int endIndex = min(startIndex + perPage, totalItems);
      final int pageItemCount = max(0, endIndex - startIndex);

      return showPages(
        child: ListView.builder(
          controller: _mobileScrollController,
          itemCount: pageItemCount,
          // separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, indexInPage) {
            final int rowIndex = startIndex + indexInPage;
            final row = filterdata[rowIndex];
            var actions = (widget.additonalColumnsLeft
                        ?.where((element) => element.columnType == ColumnType.iconButtonColumn)
                        .map(
                          (e) => IconButton.outlined(
                            icon: Icon(e.iconData),
                            onPressed: () {
                              if (e.onCellPressed != null) {
                                e.onCellPressed!(
                                    rowIndex,
                                    0,
                                    (e.onClickReturnFieldNames ?? [])
                                        .map((cellname) => filterdata[rowIndex][cellname])
                                        .toList(),
                                    context);
                              }
                            },
                          ),
                        )
                        .toList() ??
                    []) +
                (widget.additonalColumnsRight
                        ?.map(
                          (e) => IconButton.outlined(
                            icon: Icon(e.iconData),
                            onPressed: () {
                              if (e.onCellPressed != null) {
                                e.onCellPressed!(
                                    rowIndex,
                                    0,
                                    (e.onClickReturnFieldNames ?? [])
                                        .map((cellname) => filterdata[rowIndex][cellname])
                                        .toList(),
                                    context);
                              }
                            },
                          ),
                        )
                        .toList() ??
                    []);
            if (widget.mobileRowBuilder != null) {
              return widget.mobileRowBuilder!(rowIndex, row, actions);
            } else {
              return ListTile(
                dense: true,
                onTap: () {
                  if (widget.onRowClick != null) {
                    widget.onRowClick!(rowIndex, row);
                  }
                },
                title: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: row.keys.map((e) {
                          var str = row[e].toString();
                          if (str == "null") {
                            str = "";
                          }
                          if (widget.hiddenDataColumns?.contains(e) ?? false) {
                            return Container();
                          }
                          return Row(
                            children: [
                              Expanded(
                                  flex: 3,
                                  child: Text(widget.dataColumnHeadertexts?[e] ?? e,
                                      style: const TextStyle(fontWeight: FontWeight.bold))),
                              Expanded(flex: 5, child: Text(str)),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                    Column(children: actions.map((e) => Padding(padding: const EdgeInsets.all(2), child: e)).toList()),
                  ],
                ),
              );
            }
          },
        ),
      );
    }
    return showPages(
      child: Column(
        key: ValueKey("MainData"),
        children: [
          if (widget.showExportPDFButton || widget.showExportExcelButton)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.showExportPDFButton)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.picture_as_pdf),
                      label: const Text("Generate PDF"),
                      onPressed: () async {
                        _generatePDF();
                      },
                    ),
                  ),
                if (widget.showExportExcelButton)
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.table_chart),
                      label: const Text("Generate Excel"),
                      onPressed: () async {
                        await _generateXls();
                      },
                    ),
                  ),
              ],
            ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, contrains) {
                if ((filterdata.length / currentItemsPerPage) < currentPageNumber) {
                  currentPageNumber = 0;
                }
                var data = generateColumnWidthAndRowHeight(
                  filterdata.sublist(currentPageNumber * currentItemsPerPage,
                      min((currentPageNumber + 1) * currentItemsPerPage, filterdata.length)),
                  widget,
                  contrains.maxWidth,
                  scrollBarThickness,
                );
                columnWidths = data[0] ?? {};
                rowHeights = data[1] ?? {};
                headerHeight = data[2] ?? widget.defaultRowHeight;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (filterdata.isNotEmpty)
                      Column(
                        children: [
                          //Header
                          SizedBox(
                            height: headerHeight,
                            child: Row(
                              mainAxisSize: MainAxisSize.max,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                //Row Header Column
                                widget.isRowheader
                                    ? Padding(
                                        padding: EdgeInsets.only(top: 1),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: _effHeaderColor,
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(5),
                                              // topRight: Radius.circular(5),
                                              bottomLeft: Radius.circular(5),
                                              // bottomRight: Radius.circular(5),
                                            ),
                                          ),
                                          clipBehavior: Clip.antiAlias,
                                          child: DataGridViewCell(
                                            rowIndex: -1,
                                            // color: widget.columnHeaderColor,
                                            text: "",
                                            cellWidth: widget.defaultRowHeaderWidth,
                                            cellHeight: headerHeight,
                                            style: TextStyle(
                                              // fontWeight: FontWeight.bold,
                                              fontSize: widget.headerFontSize,
                                              color: widget.headerTextColor ?? _effTextColor,
                                            ),
                                            extraCellheight: _extraCellPadding,
                                            alignment: widget.headerAlignment,
                                            padding: widget.cellPadding,
                                            isHeader: true,
                                          ),
                                        ),
                                      )
                                    : Container(),
                                //Column Header
                                Expanded(
                                  child: SingleChildScrollView(
                                    controller: columnHeaderVerticalController,
                                    physics: const AlwaysScrollableScrollPhysics(),
                                    scrollDirection: Axis.horizontal,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: _effHeaderColor,
                                        borderRadius: BorderRadius.only(
                                          topLeft: (widget.isRowheader) ? Radius.zero : Radius.circular(5),
                                          topRight: Radius.circular(5),
                                          bottomLeft: (widget.isRowheader) ? Radius.zero : Radius.circular(5),
                                          bottomRight: Radius.circular(5),
                                        ),
                                      ),
                                      clipBehavior: Clip.antiAlias,
                                      child: Row(
                                        children: [
                                          ...headerCells(context, widget, _extraCellPadding, sortData, columnWidths,
                                              setState,
                                              showSortingPopupMenu, (fieldname) {
                                            if (sortData.containsKey(fieldname)) {
                                              if (sortData[fieldname] == "ASC") {
                                                sortData = {};
                                                sortData.addAll({fieldname: "DESC"});
                                              } else {
                                                sortData = {};
                                              }
                                            } else {
                                              sortData = {};
                                              sortData.addAll({fieldname: "ASC"});
                                            }
                                            setState(() {});
                                          }, headerHeight),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                if (isScrollVisible && !widget.scrollbarAboveContent)
                                  SizedBox(width: scrollBarThickness),
                                //Right hand side scrollbar leave space
                                // SizedBox(width: scrollBarThickness),
                              ],
                            ),
                          ),
                          //Rows
                          Expanded(
                            child: Row(
                              children: [
                                // Row Header
                                widget.isRowheader
                                    ? SizedBox(
                                        width: widget.defaultRowHeaderWidth,
                                        child: ScrollConfiguration(
                                          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                                          child: ListView(
                                            controller: rowHeaderVerticalController,
                                            physics: const AlwaysScrollableScrollPhysics(),
                                            children: [
                                              ...List.generate(
                                                  min(filterdata.length - (currentPageNumber * currentItemsPerPage),
                                                      currentItemsPerPage), (index_) {
                                                var rowIndex = (currentPageNumber * currentItemsPerPage) + index_;
                                                // var rheight =
                                                //     (rowHeights[index_] ?? widget.defaultRowHeight) + _extraCellPadding;
                                                var rheight = getRowHeight(rowIndex);
                                                return Container(
                                                  constraints: BoxConstraints(maxHeight: widget.maxRowHeight),
                                                  child: DataGridViewCell(
                                                    rowIndex: rowIndex,
                                                    color: _effRowHeaderColor,
                                                    text: (rowIndex + 1).toString(),
                                                    cellHeight: rheight,
                                                    cellWidth: widget.defaultRowHeaderWidth,
                                                    isHeader: true,
                                                    extraCellheight: _extraCellPadding,
                                                    style: TextStyle(
                                                        fontSize: widget.cellFontSize, color: _effTextColor),
                                                    alignment: Alignment.center,
                                                    padding: widget.cellPadding,
                                                  ),
                                                );
                                              }),
                                              ...[
                                                Container(
                                                  // color: Colors.red,
                                                  height: scrollBarThickness + 3,
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                      )
                                    : Container(),
                                //Rows main data
                                Expanded(
                                  child: Stack(
                                    fit: StackFit.loose,
                                    alignment: Alignment.topRight,
                                    children: [
                                      Container(
                                        // color: Colors.red,
                                        alignment: Alignment.topLeft,
                                        padding: EdgeInsets.only(
                                            right: (isScrollVisible && !widget.scrollbarAboveContent)
                                                ? scrollBarThickness
                                                : 0),
                                        child: Scrollbar(
                                          controller: rowsVerticalController,
                                          thumbVisibility: isScrollVisible && !widget.hideHorizontalScroll,
                                          thickness: scrollBarThickness,
                                          child: SingleChildScrollView(
                                            controller: rowsVerticalController,
                                            scrollDirection: Axis.horizontal,
                                            physics: const AlwaysScrollableScrollPhysics(),
                                            child: SizedBox(
                                              //Row
                                              width: columnWidths.values.toList().sum +
                                                  (columnWidths.values.toList().length * 25) +
                                                  (widget.additonalColumnsLeft ?? [])
                                                      .map((e) => e.columnWidth ?? widget.defaultColumnWidth)
                                                      .toList()
                                                      .sum +
                                                  (widget.additonalColumnsRight ?? [])
                                                      .map((e) => e.columnWidth ?? widget.defaultColumnWidth)
                                                      .toList()
                                                      .sum, // + ((!widget.hideHorizontalScroll) ? scrollBarThickness : 0),
                                              child: ScrollConfiguration(
                                                behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                                                child: ListView.builder(
                                                  //Cells
                                                  // cacheExtent: 5000,
                                                  itemCount: min(
                                                          filterdata.length - (currentPageNumber * currentItemsPerPage),
                                                          currentItemsPerPage) +
                                                      1,
                                                  controller: listViewVerticalController,
                                                  physics: const AlwaysScrollableScrollPhysics(),
                                                  itemBuilder: (context, rowIndex_) {
                                                    if (rowIndex_ >=
                                                        min(
                                                            filterdata.length -
                                                                (currentPageNumber * currentItemsPerPage),
                                                            currentItemsPerPage)) {
                                                      return SizedBox(
                                                        // color: Colors.red,
                                                        width: columnWidths.values.toList().sum +
                                                            ((!widget.hideHorizontalScroll) ? scrollBarThickness : 0),
                                                        height: scrollBarThickness + 3,
                                                      );
                                                    }
                                                    var rowIndex =
                                                        (currentPageNumber * currentItemsPerPage) + rowIndex_;
                                                    int cellIndec = -1;
                                                    var rheight = getRowHeight(rowIndex);
                                                    return Container(
                                                      constraints: BoxConstraints(maxHeight: widget.maxRowHeight),
                                                      // color: Colors.red,
                                                      height: rheight,
                                                      child: TextButton(
                                                        onPressed: () {
                                                          setState(() {
                                                            _selectedRowIndex = rowIndex;
                                                          });
                                                          if (widget.onRowClick != null)
                                                            widget.onRowClick!(rowIndex, filterdata[rowIndex]);
                                                        },
                                                        style: TextButton.styleFrom().copyWith(
                                                          backgroundColor:
                                                              MaterialStateProperty.resolveWith<Color?>((states) {
                                                            if (_selectedRowIndex == rowIndex) {
                                                              return Theme.of(context).colorScheme.primary
                                                                  .withOpacity(0.12);
                                                            }
                                                            if (states.contains(MaterialState.hovered)) {
                                                              return Colors.blue.withOpacity(0.1);
                                                            }
                                                            // else if (states.contains(MaterialState.pressed)) {
                                                            //   return Colors.yellow;
                                                            // }
                                                            return Colors.transparent;
                                                          }),
                                                          // foregroundColor: MaterialStateProperty.resolveWith<Color?>(
                                                          //   (states) {
                                                          //     if (states.contains(MaterialState.hovered)) {
                                                          //       return Colors.green;
                                                          //     }
                                                          //     return Colors.black;
                                                          //   },
                                                          // ),
                                                          padding: MaterialStateProperty.all(EdgeInsets.zero),
                                                          shape: MaterialStateProperty.all(RoundedRectangleBorder(
                                                              borderRadius: BorderRadius.circular(1))),
                                                        ),
                                                        child: Row(
                                                          children:
                                                              //Additional Column Left Cells
                                                              [
                                                            ...(widget.additonalColumnsLeft ?? []).map((e) {
                                                              cellIndec++;
                                                              return (e.cellWidget != null)
                                                                  ? Container(
                                                                      // color: Colors.red,
                                                                      decoration: BoxDecoration(
                                                                        // color: Colors.red,
                                                                        color: rowIndex >= 0 && rowIndex % 2 == 1
                                                                            ? _effStripeColor
                                                                            : null,
                                                                        border: const Border.symmetric(
                                                                          horizontal: BorderSide(
                                                                            color: Colors.grey,
                                                                            width: 0.1,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      width: e.columnWidth ?? widget.defaultColumnWidth,
                                                                      child: e.cellWidget!(rowIndex))
                                                                  : DataGridViewCell(
                                                                      rowIndex: rowIndex,
                                                                      text: e.cellText == null
                                                                          ? ""
                                                                          : (e.cellText!(rowIndex) ?? ""),
                                                                      color: null,
                                                                      toolTip: e.toolTip,
                                                                      cellHeight: rheight,
                                                                      cellWidth:
                                                                          e.columnWidth ?? widget.defaultColumnWidth,
                                                                      onCellPressed: e.onCellPressed == null
                                                                          ? null
                                                                          : () {
                                                                              if (e.onCellPressed != null) {
                                                                                e.onCellPressed!(
                                                                                  rowIndex,
                                                                                  cellIndec,
                                                                                  (e.onClickReturnFieldNames ?? [])
                                                                                      .map((cellname) =>
                                                                                          filterdata[rowIndex]
                                                                                              [cellname])
                                                                                      .toList(),
                                                                                  context,
                                                                                );
                                                                              }
                                                                            },
                                                                      columnType: e.columnType,
                                                                      iconData: e.iconData,
                                                                      extraCellheight: _extraCellPadding,
                                                                      style: TextStyle(
                                                                          fontSize: widget.cellFontSize,
                                                                          color: _effTextColor),
                                                                      alignment: e.alignment ??
                                                                          widget.dataColumnAlignments?[
                                                                              e.columnName ?? ""] ??
                                                                          widget.cellAlignment,
                                                                      padding: widget.cellPadding,
                                                                    );
                                                            }),
                                                            //Main Cells
                                                            ...List.generate(filterdata.first.keys.length, (cellIndex) {
                                                              cellIndec++;
                                                              String cellName =
                                                                  filterdata.first.keys.toList()[cellIndex].toString();
                                                              if ((widget.hiddenDataColumns ?? []).contains(cellName)) {
                                                                return Container();
                                                              }
                                                              return DataGridViewCell(
                                                                rowIndex: rowIndex,
                                                                text: widget.cellFormat == null
                                                                    ? filterdata[rowIndex][cellName].toString().trim()
                                                                    : widget.cellFormat!(rowIndex, cellName,
                                                                        filterdata[rowIndex][cellName]),
                                                                color: null,
                                                                cellHeight: rheight,
                                                                cellWidth: (columnWidths[cellName] ??
                                                                        widget.defaultColumnWidth) +
                                                                    25,
                                                                visible: !(widget.hiddenDataColumns ?? [])
                                                                    .contains(cellName),
                                                                extraCellheight: _extraCellPadding,
                                                                style: TextStyle(
                                                                    fontSize: widget.cellFontSize,
                                                                    color: _effTextColor),
                                                                alignment: widget.dataColumnAlignments?[cellName] ??
                                                                    widget.cellAlignment,
                                                                padding: widget.cellPadding,
                                                              );
                                                            }).map((e) =>
                                                                widget.hideHorizontalScroll ? Expanded(child: e) : e),
                                                            //Additional Columns Right Cells
                                                            ...(widget.additonalColumnsRight ?? []).map((e) {
                                                              cellIndec++;
                                                              return DataGridViewCell(
                                                                rowIndex: rowIndex,
                                                                text: e.cellText == null
                                                                    ? ""
                                                                    : (e.cellText!(rowIndex) ?? ""),
                                                                color: null,
                                                                toolTip: e.toolTip,
                                                                cellHeight: rheight,
                                                                cellWidth: e.columnWidth ?? widget.defaultColumnWidth,
                                                                onCellPressed: e.onCellPressed == null
                                                                    ? null
                                                                    : () {
                                                                        if (e.onCellPressed != null) {
                                                                          e.onCellPressed!(
                                                                            rowIndex,
                                                                            cellIndec,
                                                                            (e.onClickReturnFieldNames ?? [])
                                                                                .map((cellname) =>
                                                                                    filterdata[rowIndex][cellname])
                                                                                .toList(),
                                                                            context,
                                                                          );
                                                                        }
                                                                      },
                                                                columnType: e.columnType,
                                                                iconData: e.iconData,
                                                                extraCellheight: _extraCellPadding,
                                                                style: TextStyle(
                                                                    fontSize: widget.cellFontSize,
                                                                    color: _effTextColor),
                                                                alignment: e.alignment ??
                                                                    widget.dataColumnAlignments?[e.columnName ?? ""] ??
                                                                    widget.cellAlignment,
                                                                padding: widget.cellPadding,
                                                              );
                                                            }),

                                                            //Right hand side scrollbar leave space
                                                          ],
                                                        ),
                                                      ),
                                                    );

                                                    // List<Widget> ll = [];

                                                    // ll.addAll(List.generate(
                                                    //     , (rowIndex_) {
                                                    //   }));
                                                    // //Last Row
                                                    // ll.add();
                                                    // return ll;
                                                  },
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),

                                      //Verical scroll spacer
                                      Container(
                                        // color: Colors.green.withOpacity(0.1),
                                        width: scrollBarThickness + 3,
                                        child: ScrollConfiguration(
                                          behavior: ScrollConfiguration.of(context)
                                              .copyWith(scrollbars: !widget.hideHorizontalScroll),
                                          child: Scrollbar(
                                            controller: verticalScrollbarController,
                                            thumbVisibility: isScrollVisible,
                                            thickness: scrollBarThickness,
                                            child: ScrollConfiguration(
                                              behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
                                              child: ListView(
                                                controller: verticalScrollbarController,
                                                physics: const AlwaysScrollableScrollPhysics(),
                                                children: List.generate(
                                                        min(
                                                            filterdata.length -
                                                                (currentPageNumber * currentItemsPerPage),
                                                            currentItemsPerPage), (
                                                      rowIndex_,
                                                    ) {
                                                      var rowIndex =
                                                          (currentPageNumber * currentItemsPerPage) + rowIndex_;
                                                      return SizedBox(
                                                        height: getRowHeight(rowIndex),
                                                        // height: (rowHeights[rowIndex] ?? widget.defaultRowHeight) +
                                                        //     (_extraCellPadding * 2),
                                                      );
                                                    }) +
                                                    [
                                                      SizedBox(
                                                        width:
                                                            ((!widget.hideHorizontalScroll) ? scrollBarThickness : 0),
                                                        height: scrollBarThickness + 3,
                                                      ),
                                                    ],
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            // DataGridViewBody(
                            //   scrollController: _bodyController,
                            //   cellWidth: widget.defaultColumnWidth,
                            //   cellHeight: widget.defaultRowHeight,
                            //   defaultRowHeaderWidth: widget.defaultRowHeaderWidth,
                            //   autoGenerateColumns: widget.autoGenerateColumns,
                            //   columns: widget.columns,
                            //   data: filterdata,
                            //   isRowHeader: widget.isRowheader,
                            // ),
                          ),
                          //Footer
                          if (widget.isFooter)
                            SizedBox(
                              height: widget.defaultRowHeight + 10,
                              child: Row(
                                mainAxisSize: MainAxisSize.max,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  //Row Header Column Footer
                                  widget.isRowheader
                                      ? DataGridViewCell(
                                          rowIndex: -1,
                                          color: _effHeaderColor,
                                          text: "",
                                          cellWidth: widget.defaultRowHeaderWidth,
                                          cellHeight: widget.defaultRowHeight,
                                          style: TextStyle(
                                            // fontWeight: FontWeight.bold,
                                            fontSize: widget.headerFontSize,
                                            color: widget.headerTextColor ?? _effTextColor,
                                          ),
                                          extraCellheight: _extraCellPadding,
                                          alignment: widget.cellAlignment,
                                          padding: widget.cellPadding,
                                        )
                                      : Container(),
                                  //Column Footer
                                  Expanded(
                                    child: SingleChildScrollView(
                                      controller: footerVerticalController,
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      scrollDirection: Axis.horizontal,
                                      child: Container(
                                        decoration: BoxDecoration(
                                            color: _effHeaderColor, borderRadius: BorderRadius.circular(5)),
                                        clipBehavior: Clip.antiAlias,
                                        child: Row(
                                          children: [
                                            ...(widget.additonalColumnsLeft ?? []).map(
                                              (e) => DataGridViewCell(
                                                rowIndex: -1,
                                                // color: widget.columnHeaderColor,
                                                text: "",
                                                cellWidth: e.columnWidth ?? widget.defaultColumnWidth,
                                                cellHeight: widget.defaultRowHeight,
                                                style: TextStyle(
                                                  // fontWeight: FontWeight.bold,
                                                  fontSize: widget.headerFontSize,
                                                  color: widget.headerTextColor ?? _effTextColor,
                                                ),
                                                extraCellheight: _extraCellPadding,
                                                alignment: widget.dataColumnAlignments?[e.columnName ?? ""] ??
                                                    widget.cellAlignment,
                                                padding: widget.footerPadding,
                                              ),
                                            ),
                                            ...(widget.data.isEmpty
                                                ? []
                                                : widget.data.first.keys.map((fieldname) {
                                                    return DataGridViewCell(
                                                      rowIndex: -1,
                                                      // color: widget.columnHeaderColor,
                                                      text: ((widget.footerData ?? {})[fieldname] ?? ""),
                                                      cellWidth:
                                                          (columnWidths[fieldname] ?? widget.defaultColumnWidth) + 25,
                                                      visible: !(widget.hiddenDataColumns ?? []).contains(fieldname),
                                                      cellHeight: widget.defaultRowHeight,
                                                      style: TextStyle(
                                                        // fontWeight: FontWeight.bold,
                                                        fontSize: widget.headerFontSize,
                                                        color: widget.headerTextColor ?? _effTextColor,
                                                      ),
                                                      extraCellheight: _extraCellPadding,
                                                      alignment: widget.dataColumnAlignments?[fieldname] ??
                                                          widget.cellAlignment,
                                                      padding: widget.footerPadding,
                                                    );
                                                  })),
                                            ...(widget.additonalColumnsRight ?? []).map(
                                              (e) => DataGridViewCell(
                                                rowIndex: -1,
                                                // color: widget.columnHeaderColor,
                                                text: "",
                                                cellWidth: e.columnWidth ?? widget.defaultColumnWidth,
                                                cellHeight: widget.defaultRowHeight,
                                                style: TextStyle(
                                                  // fontWeight: FontWeight.bold,
                                                  fontSize: widget.headerFontSize,
                                                  color: _effTextColor,
                                                ),
                                                extraCellheight: _extraCellPadding,
                                                alignment: widget.headerAlignment,
                                                padding: widget.footerPadding,
                                              ),
                                            ),
                                            SizedBox(width: scrollBarThickness),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  //Right hand side scrollbar leave space
                                  // SizedBox(width: scrollBarThickness),
                                ],
                              ),
                            ),
                        ],
                      )
                    else
                      Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 48,
                              color: Theme.of(context).disabledColor,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              widget.emptyMessage,
                              style: TextStyle(color: Theme.of(context).disabledColor),
                            ),
                          ],
                        ),
                      ),
                    // Align(
                    //     alignment: Alignment.topLeft,
                    //     child: Text(
                    //       contrains.maxWidth.toString() + " - " + columnWidths.values.sum.toString(),
                    //       style: TextStyle(color: Colors.green, fontSize: 8),
                    //     )),
                  ],
                );
              },
            ),
          ),
          // DataGridViewHeader(
          //   scrollController: _footController,
          // ),
        ],
      ),
    );
  }

  double getRowHeight(int rowIndex) {
    return (rowHeights[rowIndex] ?? widget.defaultRowHeight) + _extraCellPadding;
  }

  int currentPageNumber = 0;

  void _changePage(int newPage) {
    final int perPage = currentItemsPerPage;
    final int totalPages = (filterdata.length / perPage).ceil();
    if (newPage < 0 || newPage >= totalPages || newPage == currentPageNumber) return;
    setState(() {
      currentPageNumber = newPage;
    });
    if (_mobileScrollController.hasClients) {
      _mobileScrollController.jumpTo(0);
    }
    try {
      if (listViewVerticalController.hasClients) {
        listViewVerticalController.jumpTo(0);
      }
    } catch (_) {}
  }

  void _showJumpToPageDialog(BuildContext context, int totalPages) {
    final TextEditingController textController = TextEditingController(text: (currentPageNumber + 1).toString());
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Go to Page"),
          content: TextField(
            controller: textController,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(
              labelText: "Page number (1 - $totalPages)",
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (value) {
              final int? page = int.tryParse(value);
              if (page != null && page >= 1 && page <= totalPages) {
                _changePage(page - 1);
                Navigator.of(context).pop();
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () {
                final int? page = int.tryParse(textController.text);
                if (page != null && page >= 1 && page <= totalPages) {
                  _changePage(page - 1);
                  Navigator.of(context).pop();
                }
              },
              child: const Text("Go"),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPageButton(int index, Color primaryColor, ThemeData theme) {
    final bool isSelected = index == currentPageNumber;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(6),
        onTap: () => _changePage(index),
        child: Container(
          constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: isSelected ? primaryColor : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            (index + 1).toString(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildPageNumberWidgets(int totalPages, Color primaryColor, ThemeData theme) {
    if (totalPages <= 1) return [];

    if (totalPages <= 7) {
      return List.generate(totalPages, (index) => _buildPageButton(index, primaryColor, theme));
    }

    final List<Widget> widgets = [];
    final Set<int> pagesToShow = {};

    pagesToShow.add(0);
    pagesToShow.add(totalPages - 1);

    for (int i = max(0, currentPageNumber - 2); i <= min(totalPages - 1, currentPageNumber + 2); i++) {
      pagesToShow.add(i);
    }

    final List<int> sortedPages = pagesToShow.toList()..sort();

    for (int i = 0; i < sortedPages.length; i++) {
      if (i > 0 && sortedPages[i] > sortedPages[i - 1] + 1) {
        final int jumpTarget = ((sortedPages[i - 1] + sortedPages[i]) / 2).round();
        widgets.add(
          InkWell(
            borderRadius: BorderRadius.circular(6),
            onTap: () => _changePage(jumpTarget),
            child: Container(
              constraints: const BoxConstraints(minWidth: 26, minHeight: 28),
              alignment: Alignment.center,
              child: Text(
                "...",
                style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        );
      }
      widgets.add(_buildPageButton(sortedPages[i], primaryColor, theme));
    }

    return widgets;
  }

  Widget showPages({required Widget child}) {
    final int perPage = currentItemsPerPage;
    final int totalItems = filterdata.length;
    final int totalPages = (totalItems <= 0 || perPage <= 0) ? 1 : (totalItems / perPage).ceil();

    if (currentPageNumber >= totalPages) {
      currentPageNumber = 0;
    }

    final int startItem = totalItems == 0 ? 0 : (currentPageNumber * perPage) + 1;
    final int endItem = min((currentPageNumber + 1) * perPage, totalItems);

    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    return Column(
      children: [
        Expanded(child: child),
        if (totalItems > perPage)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(
                top: BorderSide(
                  color: theme.colorScheme.outlineVariant.withAlpha(80),
                  width: 1,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        tooltip: "First Page",
                        icon: const Icon(Icons.first_page, size: 20),
                        onPressed: currentPageNumber > 0 ? () => _changePage(0) : null,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        tooltip: "Previous Page",
                        icon: const Icon(Icons.chevron_left, size: 20),
                        onPressed: currentPageNumber > 0 ? () => _changePage(currentPageNumber - 1) : null,
                      ),
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: _buildPageNumberWidgets(totalPages, primaryColor, theme),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        tooltip: "Next Page",
                        icon: const Icon(Icons.chevron_right, size: 20),
                        onPressed: currentPageNumber < totalPages - 1 ? () => _changePage(currentPageNumber + 1) : null,
                      ),
                      IconButton(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.all(4),
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        tooltip: "Last Page",
                        icon: const Icon(Icons.last_page, size: 20),
                        onPressed: currentPageNumber < totalPages - 1 ? () => _changePage(totalPages - 1) : null,
                      ),
                    ],
                  ),
                  InkWell(
                    borderRadius: BorderRadius.circular(4),
                    onTap: () => _showJumpToPageDialog(context, totalPages),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      child: Text(
                        "Page ${currentPageNumber + 1} of $totalPages  ($startItem-$endItem of $totalItems)",
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.onSurfaceVariant,
                          decoration: TextDecoration.underline,
                          decorationStyle: TextDecorationStyle.dotted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Map<String, Map<String, bool>> filterIinfo = {};
  Map<String, String> sortData = {};
  showSortingPopupMenu(BuildContext context1, String fieldname) {
    Offset position = (context1.findRenderObject() as RenderBox).localToGlobal(Offset.zero);
    showMenu(
      context: context1,
      position: RelativeRect.fromLTRB(position.dx, position.dy + 30, 100000, 0),
      items: [
        PopupMenuItem(
          value: 1,
          child: Row(
            children: [
              sortData[fieldname] == "ASC" ? const Icon(Icons.check_outlined) : const SizedBox(width: 25),
              const SizedBox(width: 5),
              const Icon(Icons.arrow_downward),
              const SizedBox(width: 5),
              const Text("Sort Ascending"),
            ],
          ),
        ),
        PopupMenuItem(
          value: 2,
          child: Row(
            children: [
              sortData[fieldname] == "DESC" ? const Icon(Icons.check_outlined) : const SizedBox(width: 25),
              const SizedBox(width: 5),
              const Icon(Icons.arrow_upward),
              const SizedBox(width: 5),
              const Text("Sort Descending"),
            ],
          ),
        ),
        if (sortData.containsKey(fieldname))
          const PopupMenuItem(
            value: 3,
            child: Row(children: [
              SizedBox(width: 25),
              SizedBox(width: 5),
              Icon(Icons.sort_by_alpha_outlined),
              SizedBox(width: 5),
              Text("Reset Sort")
            ]),
          ),
        const PopupMenuItem(
          value: 4,
          child: Row(children: [
            SizedBox(width: 25),
            SizedBox(width: 5),
            Icon(Icons.filter_alt),
            SizedBox(width: 5),
            Text("Filter")
          ]),
        ),
      ],
      elevation: 8.0,
    ).then((value) {
      switch (value) {
        case 1:
          sortData.remove(fieldname);
          sortData.addAll({fieldname: "ASC"});
          var keys = List.from(sortData.keys);
          for (var key in keys) {
            if (key != fieldname) sortData.remove(key);
          }
          setState(() {});
          break;
        case 2:
          sortData.remove(fieldname);
          sortData.addAll({fieldname: "DESC"});
          var keys = List.from(sortData.keys);
          for (var key in keys) {
            if (key != fieldname) sortData.remove(key);
          }
          setState(() {});
          break;
        case 3:
          sortData.remove(fieldname);
          var keys = List.from(sortData.keys);
          for (var key in keys) {
            if (key != fieldname) sortData.remove(key);
          }
          setState(() {});
          break;
        case 4:
          applyFilter(fieldname);
          break;
      }
    });
  }

  applyFilter(String columnName) {
    List<String> discintValues = widget.data.map((e) => e[columnName].toString()).toList();
    var seen = <String>{};
    discintValues = discintValues.where((country) => seen.add(country)).toList();

    // Map<String, bool> selectedValues =
    //     filterIinfo[columnName] ?? {for (var v in discintValues) (v.isEmpty ? " " : v): true};
    Map<String, bool> selectedValues = filterIinfo[columnName] ?? {};
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Column(children: [Text(columnName), const Divider()]),
              content: SingleChildScrollView(
                child: Column(
                  children: discintValues
                      .map(
                        (e) => Row(
                          children: [
                            Checkbox(
                              value: selectedValues[e] ?? true,
                              onChanged: (value) {
                                if (value ?? true) {
                                  selectedValues.remove(e);
                                } else {
                                  selectedValues.addAll({e: false});
                                }
                                // selectedValues[e] = value ?? true;
                                setState(() {});
                              },
                            ),
                            Text(e),
                          ],
                        ),
                      )
                      .toList(),
                ),
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    discintValues.forEach((key) {
                      selectedValues = {};
                      setState(() {});
                    });
                  },
                  child: const Text("Select All"),
                ),
                ElevatedButton(
                  onPressed: () {
                    discintValues.forEach((key) {
                      selectedValues.addAll({key: false});
                      setState(() {});
                    });
                  },
                  child: const Text("Select None"),
                ),
                ElevatedButton(
                  onPressed: () {
                    filterIinfo[columnName] == null
                        ? filterIinfo.addAll({columnName: selectedValues})
                        : filterIinfo[columnName] = selectedValues;
                    Navigator.pop(context, "APPLY");
                  },
                  child: const Text("Apply Filter"),
                ),
              ],
            );
          },
        );
      },
    ).then((value) {
      if (value == "APPLY") {
        getFiltereData();
        setState(() {});
      }
    });
  }

  getFiltereData() {
    filterdata = List<Map<String, dynamic>>.from(widget.data);
    for (String colname in filterIinfo.keys) {
      List<dynamic> unwantedValue =
          filterIinfo[colname]?.keys.where((element) => filterIinfo[colname]![element] == false).toList() ?? [];
      filterdata = filterdata.where((element) => !unwantedValue.contains(element[colname])).toList();
    }
  }

  applySort() {
    getFiltereData();
    if (sortData.isEmpty) return;
    String colName = sortData.keys.first;
    String type = sortData.values.first;
    if (["ASC", "DESC"].contains(type)) {
      filterdata.sort((m1, m2) {
        if ((widget.fieldTypes?.containsKey(colName) ?? false) && widget.fieldTypes![colName] == "NUMBER") {
          if (type == "ASC") {
            return double.parse(m1[colName].toString()).compareTo(double.parse(m2[colName].toString()));
          } else {
            return double.parse(m2[colName].toString()).compareTo(double.parse(m1[colName].toString()));
          }
        } else if ((widget.fieldTypes?.containsKey(colName) ?? false) && widget.fieldTypes![colName] == "DATE") {
          if (type == "ASC") {
            // return intl.DateFormat(widget.dateFormat).parse(m1[colName].toString()).compareTo(intl.DateFormat(widget.dateFormat).parse(m2[colName].toString()));
            return DateTime.parse(m1[colName].toString()).compareTo(DateTime.parse(m2[colName].toString()));
          } else {
            // return intl.DateFormat(widget.dateFormat).parse(m2[colName].toString()).compareTo(intl.DateFormat(widget.dateFormat).parse(m1[colName].toString()));
            return DateTime.parse(m2[colName].toString()).compareTo(DateTime.parse(m1[colName].toString()));
          }
        } else {
          if (type == "ASC") {
            // return m1[colName].toString().toUpperCase().compareTo(m2[colName].toString().toUpperCase());
            return m1[colName].compareTo(m2[colName]);
          } else {
            // return m2[colName].toString().toUpperCase().compareTo(m1[colName].toString().toUpperCase());
            return m2[colName].compareTo(m1[colName]);
          }
        }
      });
    }
    // setState(() {});
  }
}
