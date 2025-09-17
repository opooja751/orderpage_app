// ignore_for_file: deprecated_member_use, depend_on_referenced_packages, non_constant_identifier_names, prefer_typing_uninitialized_variables

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:path_provider/path_provider.dart'; // For file saving
import 'package:share_plus/share_plus.dart'; // For sharing

void main() {
  runApp(const OrdersApp());
}

class OrdersApp extends StatelessWidget {
  const OrdersApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Orders Page',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.interTextTheme(),
        primarySwatch: Colors.blue,
      ),
      home: const OrdersPage(),
    );
  }
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  List<Map<String, String>> allOrders = [
    {
      'time': '08:14:31',
      'client': 'AAA001',
      'ticker': 'RELIANCE',
      'side': 'Buy',
      'product': 'CNC',
      'qty': '50/100',
      'price': '250.50',
    },
    {
      'time': '08:14:31',
      'client': 'AAA003',
      'ticker': 'MRF',
      'side': 'Buy',
      'product': 'NRML',
      'qty': '10/20',
      'price': '2,700.00',
    },
    {
      'time': '08:14:31',
      'client': 'AAA002',
      'ticker': 'ASIANPAINT',
      'side': 'Buy',
      'product': 'NRML',
      'qty': '10/30',
      'price': '1,500.60',
    },
    {
      'time': '08:14:31',
      'client': 'AAA002',
      'ticker': 'TATAINVEST',
      'side': 'Sell',
      'product': 'INTRADAY',
      'qty': '10/10',
      'price': '2,300.10',
    },
  ];

  List<Map<String, String>> displayedOrders = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    displayedOrders = List.from(allOrders);
  }

  void _filterOrders(String query) {
    setState(() {
      searchQuery = query.toLowerCase();
      displayedOrders = allOrders.where((order) {
        return order.values.any(
          (value) => value.toLowerCase().contains(searchQuery),
        );
      }).toList();
    });
  }

  void _cancelAllOrders() {
    setState(() {
      displayedOrders.clear();
      allOrders.clear();
    });
  }

  Future<void> _downloadOrders() async {
    String csv = "Time,Client,Ticker,Side,Product,Qty,Price\n";
    for (var order in displayedOrders) {
      csv +=
          "${order['time']},${order['client']},${order['ticker']},${order['side']},${order['product']},${order['qty']},${order['price']}\n";
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File("${dir.path}/orders.csv");
    await file.writeAsString(csv);

    // Share the file
    var Share;
    Share.shareXFiles([XFile(file.path)], text: "Orders Export");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        title: Text(
          "Open Orders",
          style: GoogleFonts.inter(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          ElevatedButton.icon(
            onPressed: _downloadOrders,
            icon: const Icon(Icons.download, color: Colors.white),
            label: const Text("Download"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
          ),
          const SizedBox(width: 10),
          ElevatedButton.icon(
            onPressed: _cancelAllOrders,
            icon: const Icon(Icons.cancel, color: Colors.white),
            label: const Text("Cancel all"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Filters Row
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField(
                    value: "AAA002",
                    items: const [
                      DropdownMenuItem(value: "AAA001", child: Text("AAA001")),
                      DropdownMenuItem(value: "AAA002", child: Text("AAA002")),
                      DropdownMenuItem(value: "AAA003", child: Text("AAA003")),
                    ],
                    onChanged: (val) {},
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    onChanged: _filterOrders,
                    decoration: const InputDecoration(
                      hintText: "Search for a stock, future, option or index",
                      border: OutlineInputBorder(),
                      isDense: true,
                      prefixIcon: Icon(Icons.search),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Orders Table
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(
                    Colors.grey.shade200,
                  ),
                  columns: const [
                    DataColumn(label: Text("Time")),
                    DataColumn(label: Text("Client")),
                    DataColumn(label: Text("Ticker")),
                    DataColumn(label: Text("Side")),
                    DataColumn(label: Text("Product")),
                    DataColumn(label: Text("Qty (Executed/Total)")),
                    DataColumn(label: Text("Price")),
                    DataColumn(label: Text("Actions")),
                  ],
                  rows: displayedOrders.map((order) {
                    return DataRow(
                      cells: [
                        DataCell(Text(order['time']!)),
                        DataCell(Text(order['client']!)),
                        DataCell(
                          Row(
                            children: [
                              Text(order['ticker']!),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.wifi,
                                size: 14,
                                color: Colors.blue,
                              ),
                            ],
                          ),
                        ),
                        DataCell(Text(order['side']!)),
                        DataCell(Text(order['product']!)),
                        DataCell(Text(order['qty']!)),
                        DataCell(Text(order['price']!)),
                        DataCell(
                          IconButton(
                            onPressed: () {},
                            icon: const Icon(Icons.more_vert),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),

            // Pagination
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () {}, child: const Text("Previous")),
                const Text("Page 1"),
                TextButton(onPressed: () {}, child: const Text("Next")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
