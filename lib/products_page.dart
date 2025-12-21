import 'package:flutter/material.dart';
import '../database_provider.dart';
import '../product.dart';
import 'package:provider/provider.dart';

TextEditingController cNameController = TextEditingController();
TextEditingController pNameController = TextEditingController();
TextEditingController quantityController = TextEditingController();
TextEditingController priceController = TextEditingController();

class ProductsPage extends StatefulWidget {
  const ProductsPage({super.key});

  @override
  State<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends State<ProductsPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple[200],
        title: Text('Products App'),
      ),
      body: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text('Products', style: TextStyle(fontSize: 25)),

              //add product button
              ElevatedButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: Text('add Product'),
                      content: SingleChildScrollView(
                        child: Column(
                          children: [
                            TextField(
                              controller: pNameController,
                              decoration: InputDecoration(labelText: 'name'),
                            ),
                            TextField(
                              controller: quantityController,
                              decoration: InputDecoration(
                                labelText: 'quantity',
                              ),
                            ),
                            TextField(
                              controller: priceController,
                              decoration: InputDecoration(labelText: 'price'),
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        ElevatedButton(
                          onPressed: () {
                            try {
                              Product p = Product(
                                name: pNameController.text,
                                quantity: int.parse(quantityController.text),
                                price: double.parse(priceController.text),
                              );
                              DatabaseProvider.instance.addProduct(p).then((
                                value,
                              ) {
                                if (value != 0) {
                                  SnackBar snack = SnackBar(
                                    content: Text('product added successfully'),
                                  );
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(
                                      context,
                                    ).showSnackBar(snack);
                                  }
                                }
                              });
                            } catch (e) {
                              SnackBar snack = SnackBar(
                                content: Text(e.toString()),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(snack);
                            }
                            Navigator.pop(context);
                          },
                          child: Text('add'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                          },
                          child: Text('cancel'),
                        ),
                      ],
                    ),
                  );
                },
                child: Text('add product'),
              ),
            ],
          ),
          Consumer<DatabaseProvider>(
            builder: (context, value, child) {
              return FutureBuilder(
                future: DatabaseProvider.instance.getAllProducts(),
                builder: (context, snapshot) {
                  List<Product>? prds = snapshot.data;
                  if (snapshot.hasData) {
                    return Expanded(
                      child: ListView.builder(
                        itemCount: prds?.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: ListTile(
                              //view product details on tap
                              onTap: () {
                                DatabaseProvider.selectedId = prds[index].id!;
                                Navigator.pushNamed(context, '/details');
                              },

                              //update product on long press
                              onLongPress: () {
                                pNameController.text = prds[index].name;
                                quantityController.text =
                                    '${prds[index].quantity}';
                                priceController.text = '${prds[index].price}';
                                showDialog(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: Text('update Product'),
                                    content: SingleChildScrollView(
                                      child: Column(
                                        children: [
                                          TextField(
                                            controller: pNameController,
                                            decoration: InputDecoration(
                                              labelText: 'name',
                                            ),
                                          ),
                                          TextField(
                                            controller: quantityController,
                                            keyboardType: TextInputType.number,
                                            decoration: InputDecoration(
                                              labelText: 'quantity',
                                            ),
                                          ),
                                          TextField(
                                            keyboardType: TextInputType.number,
                                            controller: priceController,
                                            decoration: InputDecoration(
                                              labelText: 'price',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    actions: [
                                      ElevatedButton(
                                        onPressed: () {
                                          DatabaseProvider.instance
                                              .updateProduct(
                                                Product(
                                                  id: prds[index].id,
                                                  name: pNameController.text,
                                                  quantity: int.parse(
                                                    quantityController.text,
                                                  ),
                                                  price: double.parse(
                                                    priceController.text,
                                                  ),
                                                ),
                                              );

                                          pNameController.clear();
                                          quantityController.clear();
                                          priceController.clear();
                                          Navigator.pop(context);
                                        },
                                        child: Text('update'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                        },
                                        child: Text('cancel'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              tileColor: Colors.purple[100],
                              leading: Text(prds![index].name),
                              title: Text('quantity: ${prds[index].quantity}'),
                              subtitle: Text('price: ${prds[index].price}'),
                              trailing: IconButton(
                                onPressed: () {
                                  DatabaseProvider.instance
                                      .removeProduct(prds[index].id!)
                                      .then((value) {
                                        SnackBar snack = SnackBar(
                                          content: Text(
                                            '$value row(s) deleted',
                                          ),
                                        );
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(snack);
                                        }
                                      });
                                },
                                icon: Icon(Icons.delete_forever),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  } else if (snapshot.hasError) {
                    return Text('${snapshot.error}');
                  } else {
                    return CircularProgressIndicator();
                  }
                },
              );
            },
          ),
        ],
      ),

      //delete all products button
      floatingActionButton: FloatingActionButton(
        tooltip: 'delete all',
        onPressed: () {
          DatabaseProvider.instance.removeAll().then((value) {
            SnackBar snack = SnackBar(content: Text('$value row(s) deleted'));
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(snack);
            }
          });
        },
        child: Icon(Icons.delete_sweep),
      ),
    );
  }
}
