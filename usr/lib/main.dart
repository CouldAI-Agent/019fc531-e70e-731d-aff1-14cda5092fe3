import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const SunshineDriverApp());
}

class SunshineDriverApp extends StatelessWidget {
  const SunshineDriverApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '阳光出行司机端',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const OrderSnatchingScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}

class OrderSnatchingScreen extends StatefulWidget {
  const OrderSnatchingScreen({Key? key}) : super(key: key);

  @override
  State<OrderSnatchingScreen> createState() => _OrderSnatchingScreenState();
}

class _OrderSnatchingScreenState extends State<OrderSnatchingScreen> {
  bool isOnline = false;
  List<Order> availableOrders = [];
  Timer? _orderTimer;

  @override
  void dispose() {
    _orderTimer?.cancel();
    super.dispose();
  }

  void _toggleOnlineStatus() {
    setState(() {
      isOnline = !isOnline;
      if (isOnline) {
        _startReceivingOrders();
      } else {
        _stopReceivingOrders();
      }
    });
  }

  void _startReceivingOrders() {
    _orderTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (Random().nextBool()) {
        setState(() {
          availableOrders.insert(
            0,
            Order(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              pickupLocation: '当前位置附近 ${Random().nextInt(1000)}米',
              dropoffLocation: '目的地 ${Random().nextInt(10)}号街区',
              distance: (Random().nextDouble() * 10).toStringAsFixed(1),
              price: (Random().nextDouble() * 50 + 10).toStringAsFixed(2),
              time: '刚刚',
            ),
          );
        });
      }
    });
  }

  void _stopReceivingOrders() {
    _orderTimer?.cancel();
    setState(() {
      availableOrders.clear();
    });
  }

  void _snatchOrder(int index) {
    final order = availableOrders[index];
    setState(() {
      availableOrders.removeAt(index);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('抢单成功！正在前往：${order.pickupLocation}'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('阳光出行司机端'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {},
          )
        ],
      ),
      body: Column(
        children: [
          _buildStatusHeader(),
          Expanded(
            child: isOnline
                ? _buildOrderList()
                : const Center(
                    child: Text(
                      '请先上线接单',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: '听单',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: '行程',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_balance_wallet),
            label: '钱包',
          ),
        ],
        currentIndex: 0,
        selectedItemColor: Colors.orange,
      ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isOnline ? Colors.green : Colors.red,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                isOnline ? '听单中' : '已下线',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _toggleOnlineStatus,
            style: ElevatedButton.styleFrom(
              backgroundColor: isOnline ? Colors.red : Colors.green,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: Text(isOnline ? '下线' : '上线接单'),
          )
        ],
      ),
    );
  }

  Widget _buildOrderList() {
    if (availableOrders.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('正在寻找附近订单...'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: availableOrders.length,
      itemBuilder: (context, index) {
        final order = availableOrders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      order.time,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    Text(
                      '约 ${order.distance} km',
                      style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const Divider(),
                Row(
                  children: [
                    const Icon(Icons.circle, size: 12, color: Colors.green),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.pickupLocation,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.circle, size: 12, color: Colors.red),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.dropoffLocation,
                        style: const TextStyle(fontSize: 16),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '￥${order.price}',
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.redAccent),
                    ),
                    ElevatedButton(
                      onPressed: () => _snatchOrder(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                      ),
                      child: const Text('立即抢单', style: TextStyle(fontSize: 16)),
                    )
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

class Order {
  final String id;
  final String pickupLocation;
  final String dropoffLocation;
  final String distance;
  final String price;
  final String time;

  Order({
    required this.id,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.distance,
    required this.price,
    required this.time,
  });
}
