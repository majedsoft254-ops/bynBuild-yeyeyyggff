import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MajedAdslApp());

const Color navy = Color(0xFF07111F);
const Color panel = Color(0xFF0D1B2D);
const Color cyan = Color(0xFF20D8F5);
const Color blue = Color(0xFF287BFF);
const Color muted = Color(0xFF91A9BF);

class MajedAdslApp extends StatefulWidget {
  const MajedAdslApp({super.key});
  @override
  State<MajedAdslApp> createState() => _MajedAdslAppState();
}

class _MajedAdslAppState extends State<MajedAdslApp> {
  bool isArabic = true;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MAJED ADSL CONTROL',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: navy,
        colorScheme: ColorScheme.fromSeed(
          seedColor: cyan,
          brightness: Brightness.dark,
          surface: panel,
        ),
        useMaterial3: true,
        fontFamily: 'sans-serif',
      ),
      home: HomePage(
        isArabic: isArabic,
        onLanguageChanged: (value) => setState(() => isArabic = value),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final bool isArabic;
  final ValueChanged<bool> onLanguageChanged;
  const HomePage({
    super.key,
    required this.isArabic,
    required this.onLanguageChanged,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedTab = 0;
  final ipController = TextEditingController(text: '192.168.1.1');
  String selectedBrand = 'TP-Link';
  String status = 'جاهز — اتصل بشبكة المودم أولاً';

  bool get ar => widget.isArabic;
  String tr(String a, String e) => ar ? a : e;

  final List<String> brands = [
    'TP-Link', 'ZTE', 'Huawei', 'D-Link', 'Tenda',
    'Netgear', 'ASUS', 'MikroTik', 'Other'
  ];

  @override
  void dispose() {
    ipController.dispose();
    super.dispose();
  }

  Future<void> openRouter() async {
    var host = ipController.text.trim();
    if (host.isEmpty) host = '192.168.1.1';
    if (!host.startsWith('http://') && !host.startsWith('https://')) {
      host = 'http://$host';
    }
    final uri = Uri.tryParse(host);
    if (uri == null || !uri.hasAuthority || uri.host.isEmpty) {
      setState(() => status = tr('عنوان المودم غير صحيح', 'Invalid router address'));
      return;
    }
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => RouterAdminPage(initialUrl: uri, isArabic: ar, brand: selectedBrand),
    ));
    if (mounted) setState(() => status = tr(
      'لوحة الإدارة مدمجة داخل التطبيق', 'Router admin panel is embedded in the app'));
  }

  Future<void> openLink(String value) async {
    final uri = Uri.parse(value);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  void showInfo(String title, String body) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: panel,
        title: Text(title, style: const TextStyle(color: cyan)),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(tr('إغلاق', 'Close')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              openRouter();
            },
            child: Text(tr('فتح لوحة المودم', 'Open router admin')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _dashboard(),
      _adminPage(),
      _supportPage(),
      _aboutPage(),
    ];
    return Directionality(
      textDirection: ar ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF0A1A2C),
          title: const Text(
            '◈ MAJED ADSL CONTROL',
            style: TextStyle(
              color: cyan,
              fontWeight: FontWeight.w900,
              fontSize: 17,
              letterSpacing: .4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => widget.onLanguageChanged(!ar),
              child: Text(ar ? 'English' : 'العربية',
                  style: const TextStyle(color: cyan, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(child: pages[selectedTab]),
        bottomNavigationBar: NavigationBar(
          backgroundColor: const Color(0xFF0A1A2C),
          indicatorColor: cyan.withValues(alpha: .15),
          selectedIndex: selectedTab,
          onDestinationSelected: (i) => setState(() => selectedTab = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard, color: cyan),
              label: tr('الرئيسية', 'Home'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.admin_panel_settings_outlined),
              selectedIcon: const Icon(Icons.admin_panel_settings, color: cyan),
              label: tr('الإدارة', 'Admin'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.support_agent),
              selectedIcon: const Icon(Icons.support_agent, color: cyan),
              label: tr('الدعم', 'Support'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.info_outline),
              selectedIcon: const Icon(Icons.info, color: cyan),
              label: tr('حول البرنامج', 'About'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
      children: [
        Text(
          tr('لوحة التحكم الرئيسية', 'NETWORK CONTROL DASHBOARD'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 6),
        Text(
          tr('إدارة اتصالك وإعدادات المودم من مكان واحد',
              'Manage your router settings from one place'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 20),
        _routerPanel(),
        const SizedBox(height: 16),
        _feature(
          Icons.wifi,
          tr('إعدادات Wi-Fi', 'Wi-Fi Settings'),
          tr('اسم الشبكة وكلمة المرور والقناة', 'Network name, password and channel'),
          blue,
          () => showInfo(tr('إعدادات Wi-Fi', 'Wi-Fi Settings'),
              tr('ستفتح لوحة المودم الرسمية. سجّل الدخول ثم افتح إعدادات Wi-Fi. تختلف الخيارات حسب الموديل.',
                  'The official router admin page will open. Sign in and navigate to Wi-Fi settings. Options vary by model.')),
        ),
        _feature(
          Icons.cable,
          'ADSL / DSL',
          tr('حالة الخط ومعلومات المزامنة', 'Line status and DSL synchronization'),
          const Color(0xFF087F9A),
          () => showInfo('ADSL / DSL',
              tr('تعرض لوحة المودم معلومات الخط التي يدعمها جهازك.',
                  'The router admin page shows line information supported by your device.')),
        ),
        _feature(
          Icons.devices,
          tr('الأجهزة المتصلة', 'Connected Devices'),
          tr('عرض الأجهزة من لوحة المودم', 'View connected devices in router admin'),
          const Color(0xFF5B62D6),
          () => showInfo(tr('الأجهزة المتصلة', 'Connected Devices'),
              tr('افتح قائمة العملاء أو DHCP في لوحة المودم لمراجعة الأجهزة.',
                  'Open the client list or DHCP page in the router admin panel.')),
        ),
        _feature(
          Icons.shield_outlined,
          tr('الأمان والتحكم بالوصول', 'Security & Access Control'),
          tr('إعدادات الحماية وقائمة الحظر', 'Security settings and access control list'),
          const Color(0xFF9A59D6),
          () => showInfo(tr('الأمان والحظر', 'Security & Blocking'),
              tr('خيارات الحظر تعتمد على دعم المودم وصلاحيات حساب المدير.',
                  'Blocking options depend on router firmware and administrator permissions.')),
        ),
        _feature(
          Icons.settings_ethernet,
          tr('إعدادات الشبكة', 'Network Settings'),
          'DHCP • DNS • IP • LAN',
          const Color(0xFFC17B35),
          openRouter,
        ),
        _feature(
          Icons.restart_alt,
          tr('إعادة تشغيل المودم', 'Router Reboot'),
          tr('إعادة التشغيل من لوحة المودم', 'Restart from router admin panel'),
          const Color(0xFF267D62),
          () => showInfo(tr('إعادة تشغيل المودم', 'Router Reboot'),
              tr('ستفتح لوحة المودم. استخدم خيار إعادة التشغيل الرسمي.',
                  'The router admin page will open. Use its official reboot option.')),
        ),
        const SizedBox(height: 14),
        Text(
          tr('تنبيه: التطبيق لا يتجاوز كلمة مرور المودم. التحكم الفعلي يختلف حسب الشركة والموديل والبرنامج الداخلي.',
              'Note: The app does not bypass router passwords. Actual controls vary by brand, model and firmware.'),
          style: const TextStyle(color: muted, fontSize: 11),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _adminPage() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 24),
      children: [
        const Icon(Icons.admin_panel_settings, color: cyan, size: 68),
        const SizedBox(height: 10),
        Text(tr('لوحة إدارة المودم', 'ROUTER ADMIN PANEL'), textAlign: TextAlign.center,
          style: const TextStyle(color: cyan, fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(tr('افتح صفحة إدارة المودم داخل MAJED ADSL CONTROL دون الانتقال إلى متصفح خارجي.',
          'Open your router administration page inside MAJED ADSL CONTROL without leaving the app.'),
          textAlign: TextAlign.center, style: const TextStyle(color: muted)),
        const SizedBox(height: 22),
        _routerPanel(),
        const SizedBox(height: 14),
        Container(padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: panel, borderRadius: BorderRadius.circular(16),
            border: Border.all(color: cyan.withValues(alpha: .35))),
          child: Text(tr('ملاحظة أمنية: أدخل بيانات المدير الخاصة بمودمك فقط. التطبيق لا يحفظ اسم المستخدم أو كلمة المرور ولا يتجاوز حماية الجهاز.',
            'Security note: Enter only your own router administrator credentials. The app does not store your username or password or bypass router security.'),
            style: const TextStyle(color: muted, fontSize: 12))),
      ],
    );
  }

  Widget _routerPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFF1C4663)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(tr('اتصال المودم', 'ROUTER CONNECTION'),
              style: const TextStyle(color: cyan, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 12),
          Text(tr('عنوان لوحة المودم (IP)', 'Router admin address (IP)'),
              style: const TextStyle(color: muted, fontSize: 12)),
          const SizedBox(height: 7),
          TextField(
            controller: ipController,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(
              hintText: '192.168.1.1',
              filled: true,
              fillColor: navy,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: selectedBrand,
            dropdownColor: panel,
            decoration: InputDecoration(
              labelText: tr('الشركة المصنعة', 'Router brand'),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            items: brands.map((b) => DropdownMenuItem(value: b, child: Text(b))).toList(),
            onChanged: (v) => setState(() => selectedBrand = v ?? selectedBrand),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: openRouter,
            icon: const Icon(Icons.open_in_new),
            label: Text(tr('فتح لوحة المودم', 'OPEN ROUTER PANEL')),
            style: FilledButton.styleFrom(
              backgroundColor: blue,
              minimumSize: const Size.fromHeight(48),
            ),
          ),
          const SizedBox(height: 8),
          Text(status, style: const TextStyle(color: muted, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _feature(IconData icon, String title, String subtitle, Color accent, VoidCallback tap) {
    return Card(
      color: panel,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: accent.withValues(alpha: .55)),
      ),
      margin: const EdgeInsets.only(bottom: 11),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        leading: Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: accent.withValues(alpha: .16),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Icon(icon, color: accent),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(color: muted, fontSize: 11)),
        trailing: const Icon(Icons.arrow_forward_ios, color: cyan, size: 16),
        onTap: tap,
      ),
    );
  }

  Widget _supportPage() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.support_agent, color: cyan, size: 76),
        const SizedBox(height: 12),
        Text(tr('فريق الدعم الفني', 'TECHNICAL SUPPORT'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        Text(tr('يسعدنا مساعدتك في إعداد البرنامج وربط المودم.',
            'We are happy to help with app setup and router connection.'),
            textAlign: TextAlign.center, style: const TextStyle(color: muted)),
        const SizedBox(height: 26),
        _supportButton(Icons.chat, 'WhatsApp', const Color(0xFF168B61),
            () => openLink('https://wa.me/967783857897')),
        _supportButton(Icons.send, 'Telegram', const Color(0xFF168CCB),
            () => openLink('https://t.me/+967783857897')),
        _supportButton(Icons.phone, tr('اتصال هاتفي', 'Phone call'), const Color(0xFF34465B),
            () => showInfo(tr('الاتصال الهاتفي', 'Phone call'),
                tr('سيتم فتح تطبيق الاتصال. إخفاء رقم المتصل يعتمد على شركة الاتصالات وإعدادات هاتفك ولا يمكن للتطبيق ضمان إخفائه.',
                    'The phone app will open. Caller ID hiding depends on your carrier and phone settings; this app cannot guarantee it.'))),
      ],
    );
  }

  Widget _supportButton(IconData icon, String label, Color color, VoidCallback action) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FilledButton.icon(
        onPressed: action,
        icon: Icon(icon),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          minimumSize: const Size.fromHeight(52),
        ),
      ),
    );
  }

  Widget _aboutPage() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.router, color: cyan, size: 88),
            const SizedBox(height: 18),
            const Text('MAJED ADSL CONTROL',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, color: cyan)),
            const SizedBox(height: 10),
            Text(tr('إصدار 1.0.0', 'Version 1.0.0'),
                style: const TextStyle(color: muted)),
            const SizedBox(height: 20),
            Text(tr('مطور البرنامج', 'DEVELOPER'),
                style: const TextStyle(color: muted)),
            const Text('ماجد برهوت  |  Majed Barhout',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            const Text('© MAJED SOFT',
                style: TextStyle(color: cyan, letterSpacing: 2)),
          ],
        ),
      ),
    );
  }
}


class RouterAdminPage extends StatefulWidget {
  final Uri initialUrl;
  final bool isArabic;
  final String brand;
  const RouterAdminPage({super.key, required this.initialUrl, required this.isArabic, required this.brand});
  @override
  State<RouterAdminPage> createState() => _RouterAdminPageState();
}

class _RouterAdminPageState extends State<RouterAdminPage> {
  late final WebViewController controller;
  int progress = 0;
  String? pageError;
  String tr(String ar, String en) => widget.isArabic ? ar : en;

  @override
  void initState() {
    super.initState();
    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(navy)
      ..setNavigationDelegate(NavigationDelegate(
        onProgress: (value) { if (mounted) setState(() => progress = value); },
        onPageFinished: (_) { if (mounted) setState(() { progress = 100; pageError = null; }); },
        onWebResourceError: (error) {
          if (error.isForMainFrame == true && mounted) setState(() => pageError = error.description);
        },
      ))
      ..loadRequest(widget.initialUrl);
  }

  Future<void> _back() async {
    if (await controller.canGoBack()) { await controller.goBack(); }
    else if (mounted) { Navigator.of(context).maybePop(); }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: widget.isArabic ? TextDirection.rtl : TextDirection.ltr,
    child: Scaffold(
      backgroundColor: navy,
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A1A2C), foregroundColor: cyan,
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(tr('لوحة إدارة المودم', 'ROUTER ADMIN'), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
          Text(widget.brand, style: const TextStyle(color: muted, fontSize: 10)),
        ]),
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: _back),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: () { setState(() { progress = 0; pageError = null; }); controller.reload(); })],
        bottom: progress < 100 ? PreferredSize(preferredSize: const Size.fromHeight(3),
          child: LinearProgressIndicator(value: progress / 100, minHeight: 3, backgroundColor: panel, color: cyan)) : null,
      ),
      body: Column(children: [
        Container(width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7), color: panel,
          child: Text(widget.initialUrl.toString(), maxLines: 1, overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center, style: const TextStyle(color: muted, fontSize: 11))),
        if (pageError != null) Container(width: double.infinity, padding: const EdgeInsets.all(12), color: const Color(0xFF3A1D2A),
          child: Text('${tr('تعذر تحميل صفحة المودم: ', 'Could not load router page: ')}$pageError', style: const TextStyle(color: Colors.white))),
        Expanded(child: WebViewWidget(controller: controller)),
      ]),
    ),
  );
}
