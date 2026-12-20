
import 'package:flutter/material.dart';
import 'models/order_model.dart';
import 'services/database_helper.dart';
import 'package:provider/provider.dart';
import 'providers/order_provider.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => OrderProvider(),
      child: const SutaCoffeeApp(),
    ),
  );
}

class SutaCoffeeApp extends StatelessWidget {
  const SutaCoffeeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Suta Coffee',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0645AD),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F8FF),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedPage = 0;

  final List<Map<String, dynamic>> menus = [
  {
    'name': 'Fresh Americano',
    'icon': Icons.coffee,
    'price': 12000,
    'image': 'assets/americano.jpeg',
  },
  {
    'name': 'Butterscotch',
    'icon': Icons.local_cafe,
    'price': 18000,
    'image': 'assets/buttershot.jpeg',
  },
  {
    'name': 'Fresh Lemon Tea',
    'icon': Icons.local_drink,
    'price': 12000,
    'image': 'assets/lemon_tea.jpeg',
  },
  {
    'name': 'Lemon Cloud',
    'icon': Icons.local_drink,
    'price': 16000,
    'image': 'assets/lemon_cloud.jpeg',
  },
  {
    'name': 'Lychee Crush',
    'icon': Icons.local_bar,
    'price': 15000,
    'image': 'assets/lychee_crush.jpeg',
  },
  {
    'name': 'Berry Tawa',
    'icon': Icons.local_drink,
    'price': 16000,
    'image': 'assets/berrytawa.jpeg',
  },
  {
    'name': 'Kopsuta',
    'icon': Icons.coffee,
    'price': 15000,
    'image': 'assets/kopsuta.jpeg',
  },
  {
    'name': 'Matcha Latte',
    'icon': Icons.local_cafe,
    'price': 18000,
    'image': 'assets/matcha_latte.jpeg',
  },
];
  final Map<String, int> cart = {};
  final List<Map<String, dynamic>> orderHistory = [];
  List<OrderModel> savedOrders = [];
bool isLoadingOrders = true;
String? ordersError;

  int get totalItems {
    return cart.values.fold(0, (sum, quantity) => sum + quantity);
  }

  int get totalPrice {
  return cart.entries.fold(0, (total, item) {
    final menu = menus.firstWhere(
      (menu) => menu['name'] == item.key,
    );

    return total + (menu['price'] as int) * item.value;
  });
}

  void addToCart(String name) {
    setState(() {
      cart[name] = (cart[name] ?? 0) + 1;
    });
  }

  void decreaseCart(String name) {
    setState(() {
      if (cart[name] != null && cart[name]! > 1) {
        cart[name] = cart[name]! - 1;
      } else {
        cart.remove(name);
      }
    });
  }
  @override
void initState() {
  super.initState();
  loadOrders();
}
  
Future<void> loadOrders() async {
  final orderProvider = context.read<OrderProvider>();

  await orderProvider.loadOrders();

  if (!mounted) return;

  setState(() {
    savedOrders = orderProvider.orders;
    isLoadingOrders = false;
    ordersError = orderProvider.error;
  });
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0645AD),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: const Text(
          'SUTA COFFEE',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        leading: const Icon(Icons.coffee),
      ),

      body: selectedPage == 0
    ? buildHome()
    : selectedPage == 1
        ? buildCart()
        : buildHistory(),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedPage,
        selectedItemColor: const Color(0xFF0645AD),
        onTap: (index) {
          setState(() {
            selectedPage = index;
          });
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.shopping_cart),
            label: 'Keranjang ($totalItems)',
          ),
          BottomNavigationBarItem(
  icon: Icon(Icons.history),
  label: 'Riwayat',
),
        ],
      ),
    );
  }

  Widget buildHome() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Halo, Coffee Lovers! ☕',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0645AD),
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Selamat datang di Suta Coffee',
            style: TextStyle(fontSize: 16, color: Colors.grey),
          ),

          const SizedBox(height: 25),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF0645AD),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SUDUT TAWA',
                  style: TextStyle(
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                SizedBox(height: 15),
                Text(
                  'Nikmati Hari dengan Segelas Kopi',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  'Pesan minuman favoritmu sekarang!',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 30),

          const Text(
            'Menu Favorit',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 15),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: menus.length,
            gridDelegate:
                const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.55,
            ),
            itemBuilder: (context, index) {
              final menu = menus[index];
              final name = menu['name'] as String;
              final price = menu['price'] as int;

              return Card(
                color: Colors.white,
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                      menu['image'],
                      height: 100,
                       width: 100,
                        fit: BoxFit.contain,
                       ),

                      const SizedBox(height: 12),

                      Text(
                        name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 5),
                      
Text(
  'Rp$price',
  style: const TextStyle(
    color: Color(0xFF0645AD),
    fontWeight: FontWeight.bold,
  ),
),

                      const SizedBox(height: 12),

                      ElevatedButton(
                        onPressed: () => addToCart(name),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0645AD),
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Tambah +'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

Future<void> checkoutOrder() async {
  final nameController = TextEditingController();
  String pickupMethod = 'Ambil sendiri';

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Checkout Pesanan ☕'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Pesanan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  ...cart.entries.map((item) {
                  final menu = menus.firstWhere(
                  (menu) => menu['name'] == item.key,
                   );

                  final price = menu['price'] as int;

                   return Padding(
                     padding: const EdgeInsets.symmetric(vertical: 4),
                     child: Text(
                    '${item.key} x ${item.value} = Rp${price * item.value}',
                      ),
                   );
                 }),
const SizedBox(height: 10),
Text(
  'Total Pembayaran: Rp$totalPrice',
  style: const TextStyle(
    fontWeight: FontWeight.bold,
    fontSize: 16,
    color: Color(0xFF0645AD),
  ),
),

                  const Divider(height: 25),

                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pelanggan',
                      hintText: 'Masukkan nama kamu',
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Metode Pengambilan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 8),

                  DropdownButtonFormField<String>(
                    initialValue: pickupMethod,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Ambil sendiri',
                        child: Text('Ambil sendiri'),
                      ),
                      DropdownMenuItem(
                        value: 'Dibawa pulang',
                        child: Text('Dibawa pulang'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setDialogState(() {
                          pickupMethod = value;
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext, false);
                },
                child: const Text('Batal'),
              ),

              ElevatedButton(
                onPressed: () {
                  if (nameController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Nama pelanggan harus diisi!'),
                      ),
                    );
                    return;
                  }

                  Navigator.pop(dialogContext, true);
                },
                child: const Text('Konfirmasi'),
              ),
            ],
          );
        },
      );
    },
  );

 if (confirmed == true) {
  final order = OrderModel(
    name: nameController.text.trim(),
    pickup: pickupMethod,
    items: Map<String, int>.from(cart),
    total: totalPrice,
    date: DateTime.now(),
  );

  try {
    await DatabaseHelper.instance.insertOrder(order);
    await loadOrders();

    setState(() {
      orderHistory.insert(0, {
        'name': order.name,
        'pickup': order.pickup,
        'items': order.items,
        'date': order.date,
        'total': order.total,
      });

      cart.clear();
      selectedPage = 0;
    });

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            icon: const Icon(
              Icons.check_circle,
              color: Colors.green,
              size: 55,
            ),
            title: const Text('Pesanan Berhasil!'),
            content: Text(
              'Terima kasih, ${order.name}!\n\n'
              'Pesanan kamu berhasil dikonfirmasi.\n'
              'Metode pengambilan: $pickupMethod.',
              textAlign: TextAlign.center,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Selesai'),
              ),
            ],
          );
        },
      );
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pesanan: $e')),
      );
    }
  }
}
   nameController.dispose();
}

  Widget buildCart() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Keranjang Pesanan',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          if (cart.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 80,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 15),
                    Text('Keranjang masih kosong'),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView(
                children: cart.entries.map((item) {
                  return Card(
                    color: Colors.white,
                    child: ListTile(
                      leading: const Icon(
                        Icons.coffee,
                        color: Color(0xFF0645AD),
                      ),
                      title: Text(
                        item.key,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'Jumlah: ${item.value}\n' 
                        'Harga : RP${(menus.firstWhere((menu) => menu['name'] == item.key)['price'] as int) * item.value}',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: () => decreaseCart(item.key),
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          IconButton(
                            onPressed: () => addToCart(item.key),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),

          
if (cart.isNotEmpty)
  Column(
    children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF0645AD),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Text(
          'Total Pembayaran: Rp$totalPrice',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      const SizedBox(height: 12),

      SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: checkoutOrder,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF0645AD),
            foregroundColor: Colors.white,
          ),
          child: const Text(
            'Checkout Sekarang',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    ],
  ),

        ],
      ),
    );
  }


Future<void> deleteOrder(OrderModel order) async {
  final confirm = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Hapus Pesanan?'),
      content: const Text(
        'Apakah kamu yakin ingin menghapus pesanan ini?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Hapus'),
        ),
      ],
    ),
  );

  if (confirm == true && order.id != null) {
    await DatabaseHelper.instance.deleteOrder(order.id!);
    await loadOrders();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pesanan berhasil dihapus')),
      );
    }
  }
}

Future<void> editOrder(OrderModel order) async {
  final nameController = TextEditingController(text: order.name);
  String pickupMethod = order.pickup;

  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => StatefulBuilder(
      builder: (context, setDialogState) => AlertDialog(
        title: const Text('Edit Pesanan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nama Pelanggan',
              ),
            ),
            const SizedBox(height: 15),
            DropdownButtonFormField<String>(
              initialValue: pickupMethod,
              decoration: const InputDecoration(
                labelText: 'Metode Pengambilan',
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Ambil sendiri',
                  child: Text('Ambil sendiri'),
                ),
                DropdownMenuItem(
                  value: 'Dibawa pulang',
                  child: Text('Dibawa pulang'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setDialogState(() {
                    pickupMethod = value;
                  });
                }
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) return;
              Navigator.pop(dialogContext, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    ),
  );

  if (result == true) {
    final updatedOrder = OrderModel(
      id: order.id,
      name: nameController.text.trim(),
      pickup: pickupMethod,
      items: order.items,
      total: order.total,
      date: order.date,
    );

    await DatabaseHelper.instance.updateOrder(updatedOrder);
    await loadOrders();
  }

  nameController.dispose();
}


 Widget buildHistory() {
  return Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Riwayat Pesanan',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),

        if (isLoadingOrders)
          const Expanded(
            child: Center(
              child: CircularProgressIndicator(),
            ),
          )
        else if (ordersError != null)
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Gagal memuat pesanan: $ordersError'),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        isLoadingOrders = true;
                      });
                      loadOrders();
                    },
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          )
        else if (savedOrders.isEmpty)
          const Expanded(
            child: Center(
              child: Text('Belum ada pesanan'),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: savedOrders.length,
              itemBuilder: (context, index) {
                final order = savedOrders[index];
                final items = order.items;

return Card(
  child: ListTile(
    leading: const Icon(
      Icons.receipt_long,
      color: Color(0xFF0645AD),
    ),
    title: Text('Pelanggan: ${order.name}'),
    subtitle: Text(
      '${items.entries.map((e) => '${e.key} x ${e.value}').join(', ')}\n'
      'Pengambilan: ${order.pickup}\n'
      'Total Pembayaran: Rp${order.total}\n'
      'Pesanan berhasil dibuat',
    ),
    isThreeLine: true,
    trailing: PopupMenuButton<String>(
      onSelected: (value) {
        if (value == 'edit') {
          editOrder(order);
        } else if (value == 'delete') {
          deleteOrder(order);
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(
          value: 'edit',
          child: Text('Edit Pesanan'),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Text('Hapus Pesanan'),
        ),
      ],
    ),
  ),
);
              },
            ),
          ),
      ],
    ),
  );
}
}
