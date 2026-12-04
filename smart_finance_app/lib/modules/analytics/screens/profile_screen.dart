import 'package:flutter/material.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/data/finance_store.dart';
import '../../../core/network/api_client.dart';
import '../../../core/profile/account_profile_controller.dart';
import '../../finance/presentation/budget_alert_settings_screen.dart';
import '../../finance/presentation/recurring_payments_screen.dart';

// --- Màn hình Hồ sơ (Cá nhân & Cài đặt) ---
// Quản lý thông tin tài khoản người dùng, đăng xuất, và cho phép xuất báo cáo CSV.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.store,
    required this.profileController,
    required this.onOpenBudget,
  });

  final FinanceStore store;
  final AccountProfileController profileController;
  final VoidCallback onOpenBudget;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool exporting = false;

  // --- Cập nhật tên hiển thị ---
  // Mở hộp thoại (Dialog) cho phép người dùng thay đổi họ tên.
  Future<void> _editName() async {
    var nameValue = widget.profileController.identity?.fullName ?? '';
    String? validationError;
    var savingName = false;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Chỉnh sửa họ tên'),
          content: TextFormField(
            initialValue: nameValue,
            onChanged: (value) => nameValue = value,
            autofocus: true,
            maxLength: 80,
            decoration: InputDecoration(
              labelText: 'Họ và tên',
              errorText: validationError,
              prefixIcon: const Icon(Icons.badge_outlined),
            ),
          ),
          actions: [
            TextButton(
              onPressed: savingName ? null : () => Navigator.pop(dialogContext),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: savingName
                  ? null
                  : () async {
                      final name = nameValue.trim();
                      if (name.runes.length < 2) {
                        setDialogState(() {
                          validationError = 'Họ tên phải có ít nhất 2 ký tự.';
                        });
                        return;
                      }
                      setDialogState(() {
                        savingName = true;
                        validationError = null;
                      });
                      try {
                        await widget.profileController.changeFullName(name);
                        if (dialogContext.mounted) Navigator.pop(dialogContext);
                      } catch (_) {
                        if (!dialogContext.mounted) return;
                        setDialogState(() {
                          savingName = false;
                          validationError =
                              'Không thể lưu họ tên. Kiểm tra kết nối và thử lại.';
                        });
                      }
                    },
              child: savingName
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Lưu'),
            ),
          ],
        ),
      ),
    );
  }

  // --- Xuất dữ liệu (Export) ---
  // Gọi hàm exportCsv() từ FinanceStore để tạo file, sau đó dùng SharePlus
  // để gọi màn hình Share của hệ điều hành, cho phép gửi mail hoặc lưu file.
  Future<void> _export() async {
    setState(() => exporting = true);
    try {
      final file = await widget.store.exportCsv();
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Dữ liệu Smart Finance của tôi',
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Không thể tạo báo cáo CSV.')),
      );
    } finally {
      if (mounted) setState(() => exporting = false);
    }
  }

  // --- Đăng xuất (Sign Out) ---
  // Mở hộp thoại xác nhận, sau đó gọi ApiClient để xóa thông tin phiên đăng nhập ở máy.
  Future<void> _signOut() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Đăng xuất?'),
        content: const Text(
          'Dữ liệu trên thiết bị vẫn được giữ riêng cho tài khoản này.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
    if (confirmed == true) await ApiClient.instance.auth.signOutDevice();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xfff8f8fd),
    appBar: AppBar(
      backgroundColor: const Color(0xfff8f8fd),
      centerTitle: true,
      leading: const Icon(
        Icons.account_balance_wallet,
        color: Color(0xff0f766e),
      ),
      title: const Text(
        'Smart Finance',
        style: TextStyle(color: Color(0xff0f766e), fontWeight: FontWeight.w800),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 14),
          child: ListenableBuilder(
            listenable: widget.profileController,
            builder: (_, _) => _ProfileAvatar(
              identity: widget.profileController.identity,
              radius: 15,
            ),
          ),
        ),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: widget.profileController.load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
        children: [
          ListenableBuilder(
            listenable: widget.profileController,
            builder: (context, _) {
              final profile = widget.profileController;
              final identity = profile.identity;
              return Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.bottomCenter,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [Color(0xff8b5cf6), Color(0xff22d3ee)],
                          ),
                        ),
                        child: _ProfileAvatar(identity: identity, radius: 40),
                      ),
                      Positioned(
                        bottom: -11,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xff7c3aed),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified,
                                color: Colors.white,
                                size: 13,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Đã xác thực',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  if (profile.loading && identity == null)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: CircularProgressIndicator(),
                    )
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            identity?.displayName ?? 'Tài khoản Smart Finance',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Sửa họ tên',
                          onPressed: _editName,
                          icon: const Icon(Icons.edit_outlined, size: 19),
                        ),
                      ],
                    ),
                    Text(
                      identity?.email ?? 'Không tải được email tài khoản',
                      style: const TextStyle(color: Color(0xff64748b)),
                    ),
                    if (profile.error != null) ...[
                      const SizedBox(height: 6),
                      TextButton.icon(
                        onPressed: profile.load,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Tải lại hồ sơ'),
                      ),
                    ],
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: const Color(0xff99f6e4)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xffccfbf1),
                  child: Icon(Icons.phone_android, color: Color(0xff0f766e)),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Trạng thái dữ liệu',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        'Đã lưu trên thiết bị • ${widget.store.transactions.length} giao dịch',
                        style: const TextStyle(
                          color: Color(0xff64748b),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const Tooltip(
                  message: 'Chưa đồng bộ cloud',
                  child: Icon(
                    Icons.cloud_off_outlined,
                    color: Color(0xff14b8a6),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Cài đặt Cốt lõi',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                _SettingTile(
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: const Color(0xff1976d2),
                  iconBackground: const Color(0xffe3f2fd),
                  title: 'Quản lý Ví & Hũ vàng',
                  onTap: widget.onOpenBudget,
                ),
                const Divider(height: 1, indent: 64),
                _SettingTile(
                  icon: Icons.event_repeat,
                  iconColor: const Color(0xff6d28d9),
                  iconBackground: const Color(0xffede9fe),
                  title: 'Hóa đơn định kỳ',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          RecurringPaymentsScreen(store: widget.store),
                    ),
                  ),
                ),
                const Divider(height: 1, indent: 64),
                _SettingTile(
                  icon: Icons.notifications_none,
                  iconColor: const Color(0xffea580c),
                  iconBackground: const Color(0xffffedd5),
                  title: 'Cấu hình Cảnh báo Ngân sách',
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          BudgetAlertSettingsScreen(store: widget.store),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(25),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.storage_outlined, color: Color(0xff0f766e)),
                    SizedBox(width: 8),
                    Text(
                      'Quản lý Dữ liệu',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Xuất toàn bộ giao dịch của tài khoản này thành CSV. '
                  'File được tạo ở tác vụ nền và chỉ chia sẻ khi bạn yêu cầu.',
                  style: TextStyle(
                    color: Color(0xff64748b),
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xff0f766e), Color(0xff7c3aed)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: FilledButton.icon(
                      onPressed: exporting ? null : _export,
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                      ),
                      icon: exporting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.download),
                      label: Text(
                        exporting ? 'Đang tạo...' : 'Tạo báo cáo CSV',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: _signOut,
            icon: const Icon(Icons.logout, color: Colors.red),
            label: const Text('Đăng xuất', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ),
  );
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.identity, required this.radius});

  final AccountIdentity? identity;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final url = identity?.imageUrl;
    final fallback = CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xffa7f3d0),
      child: Text(
        identity?.initials ?? 'SF',
        style: TextStyle(
          color: const Color(0xff065f46),
          fontWeight: FontWeight.w800,
          fontSize: radius * .65,
        ),
      ),
    );
    if (url == null || url.isEmpty) return fallback;
    return ClipOval(
      child: Image.network(
        url,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      ),
    );
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({
    required this.icon,
    required this.iconColor,
    required this.iconBackground,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBackground;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
    leading: CircleAvatar(
      backgroundColor: iconBackground,
      child: Icon(icon, color: iconColor, size: 21),
    ),
    title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
    trailing: const Icon(Icons.chevron_right, color: Color(0xff94a3b8)),
    onTap: onTap,
  );
}
