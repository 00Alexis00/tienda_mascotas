import 'package:flutter/material.dart';

void main() => runApp(MyApp());

class Product {
  final int id;
  final String name;
  final double price;
  final String image;
  Product({
    required this.id,
    required this.name,
    required this.price,
    required this.image,
  });
}

class CartModel {
  final Map<int, int> _items = {};
  void add(Product p) => _items[p.id] = (_items[p.id] ?? 0) + 1;
  void removeOne(Product p) {
    if (!_items.containsKey(p.id)) return;
    final q = _items[p.id]!;
    if (q <= 1)
      _items.remove(p.id);
    else
      _items[p.id] = q - 1;
  }

  void removeAll(Product p) => _items.remove(p.id);
  int quantityFor(Product p) => _items[p.id] ?? 0;
  int get totalItems => _items.values.fold(0, (a, b) => a + b);
  double totalPrice(List<Product> all) => _items.entries.fold(0.0, (s, e) {
    final prod = all.firstWhere((p) => p.id == e.key);
    return s + prod.price * e.value;
  });
  List<MapEntry<int, int>> get entries => _items.entries.toList();
  void clear() => _items.clear();
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Pet Accessories',
    theme: ThemeData(primarySwatch: Colors.teal),
    home: LoginScreen(),
  );
}

class LoginScreen extends StatefulWidget {
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();

  // Nueva: para evitar comportamientos extraños, envolvemos el botón en InkWell +
  // nos aseguramos de que onPressed siempre navegue, sin validación.
  void _goToHome() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => HomeScreen()));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.teal.shade300, Colors.teal.shade800],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 8,
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.pets, size: 72, color: Colors.teal),
                  SizedBox(height: 12),
                  Text(
                    'Pet Boutique',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: _email,
                    decoration: InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email),
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: _pass,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: Icon(Icons.lock),
                    ),
                  ),
                  SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _goToHome, // NAVEGACIÓN INCONDICIONAL
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 14.0),
                        child: Text(
                          'Siguiente',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Acceso de muestra — puedes usar cualquier correo y contraseña',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final cart = CartModel();
  final products = [
    Product(
      id: 1,
      name: 'Collar ajustable',
      price: 5.99,
      image: 'lib/imagenes/collar.jpg',
    ),
    Product(
      id: 2,
      name: 'Cama ortopédica',
      price: 8.99,
      image: 'lib/imagenes/cama.jpg',
    ),
    Product(
      id: 3,
      name: 'Juguete mordedor',
      price: 11.99,
      image: 'lib/imagenes/juguete.jpg',
    ),
    Product(
      id: 4,
      name: 'Plato de comida',
      price: 14.99,
      image: 'lib/imagenes/plato.jpg',
    ),
    Product(
      id: 5,
      name: 'Arnés para paseos',
      price: 17.99,
      image: 'lib/imagenes/arnes.jpg',
    ),
    Product(
      id: 6,
      name: 'Cepillo suave',
      price: 20.99,
      image: 'lib/imagenes/cepillo.jpg',
    ),
    Product(
      id: 7,
      name: 'Ropa para perro',
      price: 23.99,
      image: 'lib/imagenes/ropa.jpg',
    ),
    Product(
      id: 8,
      name: 'Bolsa de premios',
      price: 26.99,
      image: 'lib/imagenes/premio.jpg',
    ),
  ];


  void _openCart() async {
    // Navegación y actualizar estado al volver
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CartScreen(cart: cart, products: products),
      ),
    );
    setState(() {});
  }

  void _add(Product p) {
    setState(() {
      cart.add(p);
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Añadido: ${p.name}')));
  }

  @override
  Widget build(BuildContext context) {
    final totalItems = cart.totalItems;
    return Scaffold(
      appBar: AppBar(
        title: Text('Accesorios para mascotas'),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: Icon(Icons.shopping_cart_outlined),
                onPressed: _openCart,
              ),
              if (totalItems > 0)
                Positioned(
                  right: 6,
                  top: 8,
                  child: Container(
                    padding: EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      totalItems.toString(),
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            childAspectRatio: 0.78,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final p = products[index];
            return Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Image.asset(p.image, fit: BoxFit.cover),
                      ),
                    ),
                    SizedBox(height: 10),
                    Text(p.name, style: TextStyle(fontWeight: FontWeight.bold)),
                    SizedBox(height: 6),
                    Text(
                      '\$${p.price.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade800,
                      ),
                    ),
                    SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => _add(p),
                            child: Text('Add'),
                            style: ElevatedButton.styleFrom(
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(cart.quantityFor(p).toString()),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class CartScreen extends StatefulWidget {
  final CartModel cart;
  final List<Product> products;
  CartScreen({required this.cart, required this.products});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  @override
  Widget build(BuildContext context) {
    final entries = widget.cart.entries;
    return Scaffold(
      appBar: AppBar(title: Text('Carrito')),
      body: entries.isEmpty
          ? Center(
              child: Text(
                'Tu carrito está vacío',
                style: TextStyle(fontSize: 16),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.all(12),
                    itemCount: entries.length,
                    separatorBuilder: (_, __) => Divider(),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final product = widget.products.firstWhere(
                        (p) => p.id == entry.key,
                      );
                      final qty = entry.value;
                      return ListTile(
                        leading: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(Icons.pets),
                        ),
                        title: Text(product.name),
                        subtitle: Text(
                          '\$${product.price.toStringAsFixed(2)} x $qty = \$${(product.price * qty).toStringAsFixed(2)}',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.remove_circle_outline),
                              onPressed: () {
                                setState(() {
                                  widget.cart.removeOne(product);
                                });
                              },
                            ),
                            Text(qty.toString()),
                            IconButton(
                              icon: Icon(Icons.add_circle_outline),
                              onPressed: () {
                                setState(() {
                                  widget.cart.add(product);
                                });
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Total',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            '\$${widget.cart.totalPrice(widget.products).toStringAsFixed(2)}',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (_) => AlertDialog(
                              title: Text('Comprar'),
                              content: Text(
                                'Compra de demostración completa. Total: \$${widget.cart.totalPrice(widget.products).toStringAsFixed(2)}',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text('Cerrar'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    setState(() {
                                      widget.cart.clear();
                                    });
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();
                                  },
                                  child: Text('OK'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12.0,
                            vertical: 12.0,
                          ),
                          child: Text('Pagar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
