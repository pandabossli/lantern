import 'package:flutter/material.dart';

const String vpnServerIp = '0.0.0.0';
const int vpnServerPort = 0;
const String vpnPublicKey = 'PUBLIC_KEY_PLACEHOLDER';
const String vpnPrivateKey = 'PRIVATE_KEY_PLACEHOLDER';

void main() {
  runApp(const VpnDemoApp());
}

enum VpnStatus {
  disconnected('已断开'),
  connecting('连接中'),
  connected('已连接');

  const VpnStatus(this.label);

  final String label;
}

class VpnDemoApp extends StatelessWidget {
  const VpnDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'VPN Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const VpnDemoPage(),
    );
  }
}

class VpnDemoPage extends StatefulWidget {
  const VpnDemoPage({super.key});

  @override
  State<VpnDemoPage> createState() => _VpnDemoPageState();
}

class _VpnDemoPageState extends State<VpnDemoPage> {
  VpnStatus _status = VpnStatus.disconnected;
  final List<String> _logs = <String>[];

  @override
  void initState() {
    super.initState();
    _appendLog('Demo 初始化完成');
    _appendLog('服务器: $vpnServerIp:$vpnServerPort');
  }

  Future<void> _toggleVpn() async {
    if (_status == VpnStatus.disconnected) {
      await _startVpn();
    } else {
      await _stopVpn();
    }
  }

  Future<void> _startVpn() async {
    setState(() {
      _status = VpnStatus.connecting;
    });
    _appendLog('开始连接 VPN...');
    await Future<void>.delayed(const Duration(seconds: 1));
    _appendLog('校验密钥: $vpnPublicKey');
    await Future<void>.delayed(const Duration(milliseconds: 600));
    setState(() {
      _status = VpnStatus.connected;
    });
    _appendLog('VPN 已连接');
  }

  Future<void> _stopVpn() async {
    setState(() {
      _status = VpnStatus.disconnected;
    });
    _appendLog('VPN 已断开');
  }

  void _appendLog(String message) {
    final timestamp = TimeOfDay.now().format(context);
    setState(() {
      _logs.insert(0, '[$timestamp] $message');
    });
  }

  @override
  Widget build(BuildContext context) {
    final isConnected = _status == VpnStatus.connected;
    final isConnecting = _status == VpnStatus.connecting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Windows VPN Demo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Status: ${_status.label}',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 200,
              height: 48,
              child: ElevatedButton(
                onPressed: isConnecting ? null : _toggleVpn,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isConnected ? Colors.redAccent : null,
                ),
                child: Text(isConnected ? '断开 VPN' : '连接 VPN'),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              '连接日志',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blueGrey.shade200),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: _logs.isEmpty
                    ? const Center(child: Text('暂无日志'))
                    : ListView.builder(
                        itemCount: _logs.length,
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              _logs[index],
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
