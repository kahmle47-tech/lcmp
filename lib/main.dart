import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// --- إعدادات API المزوّد ---
const String kSmmpanApiUrl = 'https://smmcpan.com/api/v2';
const String kSmmpanApiKey = 'sb_publishable_fe06ZD74UgHiBNkErqJllw_KdmG9Ta_';

// ضع هنا رابط ومفتاح مشروع Supabase الحقيقيين عند الربط الفعلي
const String kSupabaseUrl = 'https://rqafjjlapyxeoqylriex';
const String kSupabaseAnonKey = 'sb_publishable_y5IiJkJpGSqmLuQ5pci6kw_iqQSYTKX';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // ملاحظة: تأكد من وضع بيانات Supabase الصحيحة قبل الضغط على تسجيل الدخول بـ Google
  if (!kSupabaseUrl.contains('YOUR_PROJECT_REF')) {
    await Supabase.initialize(
      url: kSupabaseUrl,
      anonKey: kSupabaseAnonKey,
    );
  }
  runApp(const BarqApp());
}

class BarqApp extends StatelessWidget {
  const BarqApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'برق لتصعيد الحسابات والترويج',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFFFC107),
        scaffoldBackgroundColor: const Color(0xFF1A102F),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFFC107),
          secondary: Colors.amberAccent,
          surface: Color(0xFF24153E),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFFFC107),
            foregroundColor: Colors.black,
            textStyle: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      ),
      home: const AuthScreen(),
    );
  }
}

// --- Data Models ---
class ServiceItem {
  String id;
  String name;
  String category;
  double pricePerK;
  String description;
  String estimatedTime;

  ServiceItem({
    required this.id,
    required this.name,
    required this.category,
    required this.pricePerK,
    required this.description,
    required this.estimatedTime,
  });
}

class OrderItem {
  final String orderId;
  final String serviceName;
  final String status;
  final double cost;
  final int quantity;
  final String date;
  final String link;
  final int startCount;
  final int remaining;

  OrderItem({
    required this.orderId,
    required this.serviceName,
    required this.status,
    required this.cost,
    required this.quantity,
    required this.date,
    required this.link,
    required this.startCount,
    required this.remaining,
  });
}

// --- Auth Screen ---
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _userController = TextEditingController();
  final _passController = TextEditingController();

  @override
  void dispose() {
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  void _login() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  Future<void> _loginWithGoogle() async {
    try {
      await Supabase.instance.client.auth.signInWithOAuth(OAuthProvider.google);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر تسجيل الدخول عبر Google: تأكد من إعداد Supabase')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.bolt, size: 80, color: Color(0xFFFFC107)),
              const Text(
                'برق للخدمات الرقمية',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: _userController,
                decoration: const InputDecoration(
                  labelText: 'اسم المستخدم أو البريد الإلكتروني',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'كلمة المرور',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(onPressed: _login, child: const Text('تسجيل الدخول')),
              ),
              const Divider(height: 40),
              OutlinedButton.icon(
                icon: const Icon(Icons.g_mobiledata, size: 40),
                label: const Text('تسجيل الدخول بواسطة Google'),
                onPressed: _loginWithGoogle,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Dashboard Screen ---
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<ServiceItem> services = [
    ServiceItem(
      id: '15670',
      name: 'متابعين انستقرام تعويض تلقائي',
      category: 'الأرخص مبيعاً اليوم',
      pricePerK: 1.0,
      description: 'متابع انستقرام الحد الأدنى 1,000,000، ضمان 365 يوم، معدل النزول 5%.',
      estimatedTime: '7 ساعات إلى 3 دقائق',
    ),
    ServiceItem(
      id: '13799',
      name: '1K متابعين انستقرام عراقيين',
      category: 'انستقرام متابعين طوارئ',
      pricePerK: 5.0,
      description: 'متابعين حقيقيين متفاعلين.',
      estimatedTime: 'فوري',
    ),
  ];

  String selectedCategory = 'الأرخص مبيعاً اليوم';
  late ServiceItem selectedService;

  final TextEditingController _linkController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();

  @override
  void initState() {
    super.initState();
    selectedService = services.firstWhere((s) => s.category == selectedCategory);
  }

  @override
  void dispose() {
    _linkController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  List<String> get categories => services.map((s) => s.category).toSet().toList();
  List<ServiceItem> get filteredServices => services.where((s) => s.category == selectedCategory).toList();

  double get totalCost {
    int qty = int.tryParse(_quantityController.text) ?? 0;
    return (qty / 1000) * selectedService.pricePerK;
  }

  void _addNewService() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('إضافة خدمة جديدة'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TextField(decoration: InputDecoration(labelText: 'اسم الخدمة')),
            const TextField(decoration: InputDecoration(labelText: 'الفئة')),
            const TextField(
              decoration: InputDecoration(labelText: 'السعر لكل 1K (\$):'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () {
              setState(() {
                services.add(ServiceItem(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: 'خدمة جديدة مضافة',
                  category: selectedCategory,
                  pricePerK: 2.5,
                  description: 'وصف الخدمة الجديدة.',
                  estimatedTime: 'ساعة واحدة',
                ));
              });
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _navigateTo(String routeName) {
    Navigator.pop(context);
    switch (routeName) {
      case 'طلب جديد':
        break;
      case 'سجل الطلبات':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderHistoryScreen()));
        break;
      case 'شحن الرصيد':
        Navigator.push(context, MaterialPageRoute(builder: (_) => const AddFundsScreen()));
        break;
      default:
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم الانتقال إلى: $routeName')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('برق لتصعيد الحسابات والترويج'),
        backgroundColor: const Color(0xFF24153E),
        actions: [
          IconButton(icon: const Icon(Icons.add_circle, color: Colors.amber), onPressed: _addNewService),
        ],
      ),
      drawer: Drawer(
        child: Container(
          color: const Color(0xFF140B22),
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              const UserAccountsDrawerHeader(
                accountName: Text('أحمد علي', style: TextStyle(fontWeight: FontWeight.bold)),
                accountEmail: Text('لوحة التحكم الكاملة'),
                currentAccountPicture: CircleAvatar(
                  backgroundColor: Colors.amber,
                  child: Icon(Icons.bolt, size: 40, color: Colors.black),
                ),
                decoration: BoxDecoration(color: Color(0xFF24153E)),
              ),
              _buildDrawerItem(Icons.add_shopping_cart, 'طلب جديد', () => _navigateTo('طلب جديد')),
              _buildDrawerItem(Icons.list_alt, 'سجل الطلبات', () => _navigateTo('سجل الطلبات')),
              _buildDrawerItem(Icons.support_agent, 'الدعم الفني', () => _navigateTo('الدعم الفني')),
              _buildDrawerItem(Icons.miscellaneous_services, 'الخدمات', () => _navigateTo('الخدمات')),
              _buildDrawerItem(Icons.smart_button, 'إنشاء متجر بوت على التليجرام مجاني', () => _navigateTo('إنشاء متجر بوت على التليجرام مجاني')),
              _buildDrawerItem(Icons.account_balance_wallet, 'شحن الرصيد', () => _navigateTo('شحن الرصيد')),
              _buildDrawerItem(Icons.card_giftcard, 'الخدمات المجانية', () => _navigateTo('الخدمات المجانية')),
              _buildDrawerItem(Icons.show_chart, 'التسويق بالعمولة', () => _navigateTo('التسويق بالعمولة')),
              _buildDrawerItem(Icons.help_outline, 'الأسئلة الشائعة', () => _navigateTo('الأسئلة الشائعة')),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Row(
            children: [
              Expanded(child: _buildStatCard('طلبات مكتملة', '14359128', Colors.blue)),
              const SizedBox(width: 10),
              Expanded(child: _buildStatCard('رصيدك الحالي', '\$1.014', Colors.green)),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 30),
          const Text('طلب جديد', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: selectedCategory,
            decoration: const InputDecoration(labelText: 'الفئة', border: OutlineInputBorder()),
            items: categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
            onChanged: (val) {
              if (val == null) return;
              setState(() {
                selectedCategory = val;
                selectedService = filteredServices.first;
              });
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ServiceItem>(
            initialValue: selectedService,
            decoration: const InputDecoration(labelText: 'الخدمة', border: OutlineInputBorder()),
            items: filteredServices.map((srv) => DropdownMenuItem(value: srv, child: Text(srv.name))).toList(),
            onChanged: (val) {
              if (val != null) setState(() => selectedService = val);
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF24153E),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('الوصف:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber)),
                const SizedBox(height: 4),
                Text(selectedService.description),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _linkController,
            decoration: const InputDecoration(labelText: 'الرابط', border: OutlineInputBorder(), hintText: 'ضع الرابط هنا'),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(labelText: 'الكمية (الحد الأدنى 50 - الحد الأقصى 5,000,000)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          _buildInfoTile('متوسط وقت الإكتمال', selectedService.estimatedTime),
          const SizedBox(height: 8),
          _buildInfoTile('التكلفة الإجمالية', '\$${totalCost.toStringAsFixed(3)}'),
          const SizedBox(height: 24),
          SizedBox(
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC107)),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إرسال طلبك بنجاح!')));
              },
              child: const Text('طلب', style: TextStyle(fontSize: 18, color: Colors.black)),
            ),
          ),
          const Divider(height: 40),
          const TermsAndConditionsWidget(),
        ],
      ),
    );
  }

  ListTile _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.amber),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
      onTap: onTap,
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Card(
      color: const Color(0xFF24153E),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(title, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(4)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amberAccent)),
        ],
      ),
    );
  }
}

// --- Order History Screen ---
class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String selectedStatus = 'الكل';

  final List<String> statuses = [
    'الكل', 'الانتظار', 'التنفيذ', 'مكتمل', 'جزئي', 'المعالج', 'ملغي', 'استيراد', 'الدعم الفني'
  ];

  final List<OrderItem> allOrders = [
    OrderItem(
      orderId: '14057078',
      serviceName: '1K متابعين انستقرام عراقيين متفاعلين',
      status: 'مكتمل',
      cost: 6.00,
      quantity: 1000,
      date: '2026-10-05 21:31:43',
      link: 'https://instagram.com/user',
      startCount: 374,
      remaining: 0,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<OrderItem> get filteredOrders {
    return allOrders.where((order) {
      bool matchesStatus = selectedStatus == 'الكل' || order.status == selectedStatus;
      bool matchesSearch = order.orderId.contains(_searchController.text) || order.serviceName.contains(_searchController.text);
      return matchesStatus && matchesSearch;
    }).toList();
  }

  void _showOrderDetails(OrderItem order) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF24153E),
        title: Text('طلب رقم ${order.orderId}', style: const TextStyle(color: Colors.amber)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('التاريخ:', order.date),
            _buildDetailRow('الرابط:', order.link),
            _buildDetailRow('التكلفة:', '\$${order.cost.toStringAsFixed(2)}'),
            _buildDetailRow('الكمية:', '${order.quantity}'),
            _buildDetailRow('عدد البدء:', '${order.startCount}'),
            _buildDetailRow('المتبقي:', '${order.remaining}'),
          ],
        ),
        actions: [
          ElevatedButton.icon(
            icon: const Icon(Icons.support_agent),
            label: const Text('الدعم الفني'),
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم توجيهك للدعم الفني بخصوص الطلب.')));
            },
          ),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق')),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Expanded(child: Text(value, textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل الطلبات'),
        backgroundColor: const Color(0xFF24153E),
      ),
      body: Column(
        children: [
          Container(
            height: 60,
            color: const Color(0xFF140B22),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: statuses.length,
              itemBuilder: (context, index) {
                final status = statuses[index];
                final isSelected = selectedStatus == status;
                return GestureDetector(
                  onTap: () => setState(() => selectedStatus = status),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.amber : Colors.white10,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        status,
                        style: TextStyle(color: isSelected ? Colors.black : Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'بحث',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                filled: true,
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: filteredOrders.length,
              itemBuilder: (context, index) {
                final order = filteredOrders[index];
                return Card(
                  color: const Color(0xFF24153E),
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('رقم الطلب: ${order.orderId}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.amberAccent)),
                            Chip(
                              label: Text(order.status),
                              backgroundColor: Colors.blueGrey,
                              labelStyle: const TextStyle(color: Colors.white),
                            ),
                          ],
                        ),
                        const Divider(),
                        Text(order.serviceName, style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('التكلفة: \$${order.cost.toStringAsFixed(2)}'),
                            Text('الكمية: ${order.quantity}'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFFC107)),
                            onPressed: () => _showOrderDetails(order),
                            child: const Text('عرض التفاصيل', style: TextStyle(color: Colors.black)),
                          ),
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

// --- Add Funds Screen with Multi-Tab System ---
class AddFundsScreen extends StatefulWidget {
  const AddFundsScreen({super.key});

  @override
  State<AddFundsScreen> createState() => _AddFundsScreenState();
}

class _AddFundsScreenState extends State<AddFundsScreen> {
  final TextEditingController _asiaWhatsappController = TextEditingController();
  final TextEditingController _masterCardController = TextEditingController();
  final TextEditingController _masterExpiryController = TextEditingController();
  final TextEditingController _masterCvvController = TextEditingController();

  @override
  void dispose() {
    _asiaWhatsappController.dispose();
    _masterCardController.dispose();
    _masterExpiryController.dispose();
    _masterCvvController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('شحن الرصيد'),
          backgroundColor: const Color(0xFF24153E),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'الكل'),
              Tab(text: 'تلقائياً'),
              Tab(text: 'يدوي'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildAsiacellSection(),
                const Divider(height: 40),
                _buildMastercardSection(),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildMastercardSection(),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildAsiacellSection(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAsiacellSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF24153E), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('تحويل عبر Asiacell (يدوي)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
          const SizedBox(height: 10),
          const Text('يرجى التحويل إلى رقم الواتساب الخاص بالدعم والتأكيد.'),
          TextField(controller: _asiaWhatsappController, decoration: const InputDecoration(labelText: 'رقم الواتساب الخاص بك للتأكيد')),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: () {}, child: const Text('تأكيد التحويل عبر واتساب')),
        ],
      ),
    );
  }

  Widget _buildMastercardSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF24153E), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('الدفع التلقائي (Mastercard / Visa)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber)),
          const SizedBox(height: 10),
          TextField(controller: _masterCardController, decoration: const InputDecoration(labelText: 'رقم البطاقة')),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: TextField(controller: _masterExpiryController, decoration: const InputDecoration(labelText: 'تاريخ الانتهاء'))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: _masterCvvController, decoration: const InputDecoration(labelText: 'CVV'))),
            ],
          ),
          const SizedBox(height: 10),
          ElevatedButton(onPressed: () {}, child: const Text('دفع آمن')),
        ],
      ),
    );
  }
}

// --- Terms and Conditions Widget Fixed ---
class TermsAndConditionsWidget extends StatelessWidget {
  const TermsAndConditionsWidget({super.key});

  void _onStepSelected(BuildContext context, int stepNumber, String title) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('الخطوة $stepNumber: $title')),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Fixed: Added Map<String, dynamic> type declaration
    final List<Map<String, dynamic>> extraSteps = [
      {'step': 1, 'title': 'تحديد طريقة التحويل أو الدفع', 'icon': Icons.payment},
      {'step': 2, 'title': 'إدخال رقم المرسل أو تفاصيل العملية', 'icon': Icons.confirmation_number},
      {'step': 3, 'title': 'التحقق التلقائي من وصول المبلغ', 'icon': Icons.verified_user},
      {'step': 4, 'title': 'إضافة الرصيد مباشرة إلى حساب المستخدم', 'icon': Icons.account_balance_wallet},
      {'step': 5, 'title': 'تأكيد العملية وظهور الرصيد في المحفظة', 'icon': Icons.check_circle},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('اقرأ قبل الطلب: تعليمات وشروط مهمة', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.amber)),
        const SizedBox(height: 12),
        const Text('1. إعدادات الإنستغرام: لضمان وصول المتابع بشكل صحيح يجب تعطيل خيار "تمييز المراجعة".'),
        const Text('(ادخل للإعدادات -> الدعوة والأصدقاء -> تعطيل المراجعة).'),
        const SizedBox(height: 12),
        Container(
          height: 180,
          color: Colors.black54,
          child: const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.play_circle_fill, size: 60, color: Colors.red),
                SizedBox(height: 8),
                Text('فيديو توضيحي لكيفية ضبط الإعدادات', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('2. الشروط العامة: يمنع إرسال طلبين لنفس الحساب بنفس الخدمة قبل اكتمال الأول.'),
        const SizedBox(height: 8),
        const Text('3. الخصوصية: يجب أن يكون الحساب عاماً وليس خاصاً أثناء التنفيذ.'),
        const SizedBox(height: 8),
        const Text('4. سياسة الإلغاء: لا يمكن إلغاء الطلب بعد إرساله نهائياً.'),
        const SizedBox(height: 20),
        const Text(
          'خطوات الشحن وإضافة الرصيد:',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.amber),
        ),
        const SizedBox(height: 8),
        ...extraSteps.map(
          (item) => Card(
            color: const Color(0xFF24153E),
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.black,
                child: Text('${item['step']}'),
              ),
              title: Text(item['title'] as String),
              trailing: Icon(item['icon'] as IconData, color: Colors.amberAccent),
              onTap: () => _onStepSelected(context, item['step'] as int, item['title'] as String),
            ),
          ),
        ),
      ],
    );
  }
} // Fixed: Added missing closing bracket for the class
