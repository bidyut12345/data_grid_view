import 'package:data_grid_view/data_grid_view.dart';
import 'package:flutter/material.dart';

List<Widget> headerCells(
  BuildContext context,
  DataGridView widget,
  double extraCellPadding,
  Map<String, String> sortData,
  Map<String, double> columnWidths,
  Function(Function()) setState,
  Function(BuildContext, String) showSortingPopupMenu,
  Function(String fieldname) onCellPressed,
  double height,
) {
  final Color headerColor = widget.headerTextColor ?? Theme.of(context).colorScheme.onSurface;
  return (widget.additonalColumnsLeft ?? [])
          .map(
            (e) => DataGridViewCell(
              rowIndex: -1,
              text: e.headerText,
              cellWidth: e.columnWidth ?? widget.defaultColumnWidth,
              cellHeight: height,
              style: TextStyle(
                fontSize: widget.headerFontSize,
                color: headerColor,
              ),
              isHeader: true,
              extraCellheight: extraCellPadding,
              alignment: e.headeralignment ?? widget.headerAlignment,
              padding: widget.headerPadding,
            ),
          )
          .toList() +
      (widget.data.isEmpty
          ? []
          : widget.data.first.keys.map(
              (fieldname) {
                final String? sortDir = sortData[fieldname];
                final String title = (widget.dataColumnHeadertexts ?? {})[fieldname] ?? fieldname;
                return DataGridViewCell(
                  rowIndex: -1,
                  text: "",
                  textChild: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (sortDir != null) ...[
                        Icon(
                          sortDir == "ASC" ? Icons.arrow_downward : Icons.arrow_upward,
                          size: widget.headerFontSize,
                          color: headerColor,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Flexible(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontSize: widget.headerFontSize,
                            color: headerColor,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  cellWidth: (columnWidths[fieldname] ?? widget.defaultColumnWidth) + 25,
                  visible: !(widget.hiddenDataColumns ?? []).contains(fieldname),
                  cellHeight: height,
                  style: TextStyle(
                    fontSize: widget.headerFontSize,
                    color: headerColor,
                  ),
                  onCellPressed: () {
                    onCellPressed(fieldname);
                  },
                  extraCellheight: extraCellPadding,
                  alignment: widget.headerAlignment,
                  padding: widget.headerPadding,
                  trailing: Padding(
                    padding: const EdgeInsets.only(right: 2),
                    child: SizedBox(
                      width: 20,
                      child: Builder(
                        builder: (context1) => TextButton(
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)),
                          ),
                          onPressed: () {
                            showSortingPopupMenu(context1, fieldname); //
                          },
                          child: Icon(
                            Icons.more_vert,
                            size: 15,
                            color: headerColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ).toList()) +
      (widget.additonalColumnsRight ?? [])
          .map(
            (e) => DataGridViewCell(
              rowIndex: -1,
              text: e.headerText,
              cellWidth: e.columnWidth ?? widget.defaultColumnWidth,
              cellHeight: height,
              style: TextStyle(
                fontSize: widget.headerFontSize,
                color: headerColor,
              ),
              onCellPressed: () {},
              extraCellheight: extraCellPadding,
              alignment: e.headeralignment ?? widget.headerAlignment,
              padding: widget.headerPadding,
            ),
          )
          .toList();
}
