import 'package:flutter/material.dart';
import 'database_provider.dart';
import 'product.dart';

class DetailsPage extends StatelessWidget {
  const DetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple[200],
        title: Text('Product details'),
      ),
      body: FutureBuilder(
        future: DatabaseProvider.instance.getProduct(),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            Product product = snapshot.data!;
            return Column(
              children: [
                ListTile(
                  leading: Text('ID', style: TextStyle(fontSize: 20)),
                  title: Text('${product.id}', style: TextStyle(fontSize: 18)),
                ),
                ListTile(
                  leading: Text('Name', style: TextStyle(fontSize: 20)),
                  title: Text(product.name, style: TextStyle(fontSize: 18)),
                ),
                ListTile(
                  leading: Text('Price', style: TextStyle(fontSize: 20)),
                  title: Text(
                    '${product.price}',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
                ListTile(
                  leading: Text('Quantity', style: TextStyle(fontSize: 20)),
                  title: Text(
                    '${product.quantity}',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            );
          } else {
            return CircularProgressIndicator();
          }
        },
      ),
    );
  }
}
