import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import 'core/data/finance_store.dart';
import 'core/data/finance_cache.dart';
import 'core/data/server_finance_repository.dart';
import 'core/network/api_client.dart';
import 'core/profile/account_profile_controller.dart';
import 'modules/analytics/presentation/analytics_screen.dart';
import 'modules/analytics/screens/add_transaction_screen.dart';
import 'modules/analytics/screens/dashboard_screen.dart';
import 'modules/analytics/screens/profile_screen.dart';
import 'modules/analytics/screens/transaction_history_screen.dart';
import 'modules/finance/presentation/budget_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ApiClient.instance;
  runApp(const SmartFinanceApp());
}

class SmartFinanceApp extends StatelessWidget {
  const SmartFinanceApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Smart Finance',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0f766e)),
      scaffoldBackgroundColor: const Color(0xfff7f8fd),
      useMaterial3: true,
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(14)),
        ),
      ),
    ),
    home: const AuthGate(),
  );
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    ApiClient.instance.auth.authInfoListenable.addListener(_changed);
  }

  @override
  void dispose() {
    ApiClient.instance.auth.authInfoListenable.removeListener(_changed);
    super.dispose();
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final auth = ApiClient.instance.auth;
    if (!auth.isAuthenticated) {
      return Scaffold(
        appBar: AppBar(title: const Text('Smart Finance')),
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    size: 64,
                    color: Color(0xff0f766e),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Dữ liệu tài chính của riêng bạn',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Đăng nhập hoặc tạo tài khoản để bắt đầu nhập dữ liệu thật.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SignInWidget(
                    client: ApiClient.instance,
                    onAuthenticated: _changed,
                    onError: (error) {
                      final timeout = error.toString().contains('Timeout');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          duration: const Duration(seconds: 8),
                          content: Text(
                            timeout
                                ? 'Không kết nối được Serverpod tại '
                                      '${ApiClient.serverUrl}. Hãy kiểm tra Docker '
                                      'và địa chỉ SERVER_URL.'
                                : 'Không thể xác thực hoặc gửi email: $error',
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final userKey = auth.authInfo!.authUserId.toString();
    return StoreHost(key: ValueKey(userKey), userKey: userKey);
  }
}

class StoreHost extends StatefulWidget {
  const StoreHost({super.key, required this.userKey});

  final String userKey;

  @override
  State<StoreHost> createState() => _StoreHostState();
}

class _StoreHostState extends State<StoreHost> {
  late final FinanceStore store;
  late final AccountProfileController profileController;

  @override
  void initState() {
    super.initState();
    store = FinanceStore(
      widget.userKey,
      repository: ServerFinanceRepository(ApiClient.instance),
      cache: FinanceCache(userKey: widget.userKey),
    )..load();
    profileController = AccountProfileController()..load();
  }

  @override
  void dispose() {
    profileController.dispose();
    store.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => store.loaded
        ? FinanceShell(store: store, profileController: profileController)
        : const Scaffold(body: Center(child: CircularProgressIndicator())),
  );
}

class FinanceShell extends StatefulWidget {
  const FinanceShell({
    super.key,
    required this.store,
    required this.profileController,
  });

  final FinanceStore store;
  final AccountProfileController profileController;

  @override
  State<FinanceShell> createState() => _FinanceShellState();
}

class _FinanceShellState extends State<FinanceShell> {
  int index = 0;
  bool checkingBudgetAlert = false;

  @override
  void initState() {
    super.initState();
    widget.store.addListener(_scheduleBudgetAlertCheck);
    _scheduleBudgetAlertCheck();
  }

  @override
  void dispose() {
    widget.store.removeListener(_scheduleBudgetAlertCheck);
    super.dispose();
  }

  void _scheduleBudgetAlertCheck() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _showBudgetAlert());
  }

  Future<void> _showBudgetAlert() async {
    if (!mounted || checkingBudgetAlert || widget.store.isOffline) return;
    checkingBudgetAlert = true;
    try {
      final alert = await widget.store.takePendingBudgetAlert();
      if (!mounted || alert == null) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xffea580c),
          content: Text(
            'Cảnh báo: bạn đã dùng ${alert.percentage}% ngân sách tháng. '
            'Chi tiêu hiện tại đã chạm ngưỡng '
            '${(alert.threshold * 100).round()}%.',
          ),
        ),
      );
    } finally {
      checkingBudgetAlert = false;
    }
  }

  Future<void> _addTransaction({ImageSource? source}) async {
    File? image;
    if (source != null) {
      final selected = await ImagePicker().pickImage(
        source: source,
        imageQuality: 75,
        maxWidth: 1600,
      );
      if (selected == null) return;
      image = File(selected.path);
    }
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddTransactionScreen(imageFile: image, store: widget.store),
      ),
    );
  }

  void _showAddMenu() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Wrap(
        children: [
          ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Nhập giao dịch thủ công'),
            onTap: () {
              Navigator.pop(sheetContext);
              _addTransaction();
            },
          ),
          ListTile(
            leading: const Icon(Icons.camera_alt_outlined),
            title: const Text('Chụp hóa đơn'),
            onTap: () {
              Navigator.pop(sheetContext);
              _addTransaction(source: ImageSource.camera);
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Chọn ảnh hóa đơn'),
            onTap: () {
              Navigator.pop(sheetContext);
              _addTransaction(source: ImageSource.gallery);
            },
          ),
        ],
      ),
    ),
  );

  void _openTransactions() => Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => TransactionHistoryScreen(store: widget.store),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        store: widget.store,
        profileController: widget.profileController,
        onViewAllTransactions: _openTransactions,
      ),
      AnalyticsScreen(store: widget.store),
      BudgetScreen(store: widget.store),
      ProfileScreen(
        store: widget.store,
        profileController: widget.profileController,
        onOpenBudget: () => setState(() => index = 2),
      ),
    ];
    return Scaffold(
      body: Column(
        children: [
          if (widget.store.isOffline)
            SafeArea(
              bottom: false,
              child: Container(
                width: double.infinity,
                color: const Color(0xfffff7ed),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                child: const Text(
                  'Đang xem dữ liệu đã đồng bộ lần cuối',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xff9a3412),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          Expanded(
            child: IndexedStack(index: index, children: pages),
          ),
        ],
      ),
      floatingActionButton: index == 0
          ? FloatingActionButton(
              onPressed: widget.store.isOffline ? null : _showAddMenu,
              backgroundColor: const Color(0xff38bdf8),
              foregroundColor: const Color(0xff075985),
              child: const Icon(Icons.add),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (value) => setState(() => index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_graph_outlined),
            selectedIcon: Icon(Icons.auto_graph),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Budget',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
