import 'package:crypto/service/api_service.dart';
import 'package:flutter/material.dart';

import 'database/database_helper.dart';

import 'models/crypto_model.dart';
class CryptoScreen extends StatefulWidget {
  @override
  _CryptoScreenState createState() => _CryptoScreenState();
}

class _CryptoScreenState extends State<CryptoScreen> {
  // Safe default (fixes LateInitializationError)
  Future<List<Crypto>> _cryptoFuture = Future.value([]);

  @override
  void initState() {
    super.initState();
    _loadCryptos();
  }

  void _loadCryptos() async {
    try {
      await ApiService.fetchAndStoreCryptos();
      setState(() {
        _cryptoFuture = DBHelper.getCryptos();
      });

      // Show snackbar to indicate refresh
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Data refreshed successfully!")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error fetching data: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Cryptocurrency Prices"),
        backgroundColor: Colors.blue,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadCryptos,
          )
        ],
      ),
      body: FutureBuilder<List<Crypto>>(
        future: _cryptoFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("No Data"));
          }

          final cryptos = snapshot.data!;
          return ListView.builder(
            itemCount: cryptos.length,
            itemBuilder: (context, index) {
              final crypto = cryptos[index];
              return ListTile(
                title: Text(
                  "${crypto.name} (${crypto.symbol})",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                ),
                trailing: Text(
                  "\$${crypto.priceUsd.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
