import 'package:data_grid_view/data_grid_view.dart';
import 'package:flutter/material.dart';

void main() => runApp(const DemoApp());

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "DataGridView Demo",
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.indigo, brightness: Brightness.dark),
      themeMode: ThemeMode.system,
      home: const DemoHomePage(),
    );
  }
}

class DemoHomePage extends StatefulWidget {
  const DemoHomePage({super.key});

  @override
  State<DemoHomePage> createState() => _DemoHomePageState();
}

class _DemoHomePageState extends State<DemoHomePage> {
  static const List<Map<String, dynamic>> _employees = [
    {"id": 1, "name": "Alice Johnson", "department": "Engineering", "salary": 95000, "active": true},
    {"id": 2, "name": "Bob Smith", "department": "Sales", "salary": 62000, "active": true},
    {"id": 3, "name": "Carol White", "department": "Marketing", "salary": 71000, "active": false},
    {"id": 4, "name": "David Brown", "department": "Engineering", "salary": 88000, "active": true},
    {"id": 5, "name": "Emma Davis", "department": "Support", "salary": 54000, "active": true},
    {"id": 6, "name": "Frank Miller", "department": "Sales", "salary": 67000, "active": true},
    {"id": 7, "name": "Grace Wilson", "department": "Marketing", "salary": 79000, "active": false},
    {"id": 8, "name": "Henry Moore", "department": "Engineering", "salary": 104000, "active": true},
    {"id": 9, "name": "Ivy Taylor", "department": "Support", "salary": 58000, "active": true},
    {"id": 10, "name": "Jack Anderson", "department": "Sales", "salary": 63000, "active": true},
    {"id": 11, "name": "Karen Thomas", "department": "Engineering", "salary": 91000, "active": false},
    {"id": 12, "name": "Liam Jackson", "department": "Support", "salary": 56000, "active": true},
  ];

  Map<String, dynamic>? _selectedRow;
  bool _showFooter = false;
  bool _isEmpty = false;

  @override
  Widget build(BuildContext context) {
    final int totalSalary = _employees.fold(0, (s, r) => s + (r["salary"] as int));
    return Scaffold(
      appBar: AppBar(
        title: const Text("DataGridView Demo"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilterChip(
                  label: const Text("Show empty state"),
                  selected: _isEmpty,
                  onSelected: (v) => setState(() => _isEmpty = v),
                ),
                FilterChip(
                  label: const Text("Footer"),
                  selected: _showFooter,
                  onSelected: (v) => setState(() => _showFooter = v),
                ),
                FilterChip(
                  label: Text(_selectedRow == null
                      ? "No row selected — tap a row"
                      : "Selected: ${_selectedRow!["name"]}"),
                  selected: _selectedRow != null,
                  onSelected: (_) {
                    if (_selectedRow != null) setState(() => _selectedRow = null);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: DataGridView(
              data: _isEmpty ? [] : _employees,
              emptyMessage: "No employees found",
              dataColumnHeadertexts: const {
                "id": "#",
                "name": "Name",
                "department": "Department",
                "salary": "Salary",
                "active": "Active",
              },
              dataColumnWidths: const {"salary": 110},
              dataColumnAlignments: const {"salary": Alignment.centerRight},
              showExportExcelButton: true,
              showExportPDFButton: true,
              isFooter: _showFooter,
              footerData: {"id": "Total", "salary": totalSalary.toString()},
              onRowClick: (rowIndex, row) => setState(() => _selectedRow = row),
              additonalColumnsRight: [
                DataGridViewColumn(
                  headerText: "Status",
                  columnType: ColumnType.elevatedButtonColumn,
                  cellText: (rowIndex) {
                    if (rowIndex >= _employees.length) return "";
                    return _employees[rowIndex]["active"] as bool ? "Active" : "Inactive";
                  },
                  onCellPressed: (rowIndex, cellIndex, returnValue, ctx) {
                    ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
                      content: Text("${_employees[rowIndex]["name"]} tapped in Status column"),
                    ));
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
