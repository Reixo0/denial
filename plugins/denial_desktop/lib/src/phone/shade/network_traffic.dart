import 'dart:async';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'package:denial_flutter_sdk/settings.dart';

/// One measurement of EvolutionX's network traffic monitor (NetworkTraffic):
/// bytes per second each way over the interfaces that carry the internet,
/// or not [online] while none does.
@immutable
class NetworkTrafficSample {
  const NetworkTrafficSample({
    this.online = false,
    this.upload = 0,
    this.download = 0,
  });

  final bool online;
  final int upload;
  final int download;
}

/// Measures every [ShellStatusBarSettings.networkTrafficInterval] seconds
/// while the monitor is on, as NetworkTraffic's handler does: the byte
/// counters of the default-route interfaces (Android sums its internet
/// networks' interfaces), divided by the time since the last reading. A
/// change of interfaces restarts at zero.
final networkTrafficProvider =
    NotifierProvider<NetworkTrafficMeter, NetworkTrafficSample>(
      NetworkTrafficMeter.new,
    );

class NetworkTrafficMeter extends Notifier<NetworkTrafficSample> {
  Timer? _timer;
  Set<String> _interfaces = const {};
  int? _lastUp;
  int? _lastDown;
  DateTime? _lastTime;

  @override
  NetworkTrafficSample build() {
    final (enabled, interval) = ref.watch(
      shellSettingsProvider.select(
        (settings) => (
          settings.statusBar.networkTraffic,
          settings.statusBar.networkTrafficInterval,
        ),
      ),
    );
    _timer?.cancel();
    _timer = null;
    _lastTime = null;
    ref.onDispose(() => _timer?.cancel());
    if (!enabled) return const NetworkTrafficSample();
    _timer = Timer.periodic(Duration(seconds: interval), (_) => _measure());
    scheduleMicrotask(_measure);
    return const NetworkTrafficSample();
  }

  void _measure() {
    final interfaces = _defaultRouteInterfaces();
    var up = 0;
    var down = 0;
    for (final name in interfaces) {
      up += _counter(name, 'tx_bytes');
      down += _counter(name, 'rx_bytes');
    }
    final now = DateTime.now();
    final last = _lastTime;
    final changed =
        interfaces.length != _interfaces.length ||
        !interfaces.containsAll(_interfaces);
    var upload = 0;
    var download = 0;
    if (last != null && !changed) {
      final seconds = now.difference(last).inMicroseconds / 1e6;
      final sentUp = up - (_lastUp ?? up);
      final sentDown = down - (_lastDown ?? down);
      if (seconds > 0.5 && sentUp >= 0 && sentDown >= 0) {
        upload = (sentUp / seconds).round();
        download = (sentDown / seconds).round();
      }
    }
    _interfaces = interfaces;
    _lastUp = up;
    _lastDown = down;
    _lastTime = now;
    state = NetworkTrafficSample(
      online: interfaces.isNotEmpty,
      upload: upload,
      download: download,
    );
  }

  static int _counter(String interface, String name) {
    try {
      return int.parse(
        File('/sys/class/net/$interface/statistics/$name')
            .readAsStringSync()
            .trim(),
      );
    } on Object {
      return 0;
    }
  }

  /// The interfaces of the IPv4 and IPv6 default routes, but the USB
  /// gadget link (`usb0`, the development cable to a PC), which Android
  /// would not count as an internet network.
  static Set<String> _defaultRouteInterfaces() =>
      _routeInterfaces()..removeWhere((name) => name.startsWith('usb'));

  static Set<String> _routeInterfaces() {
    final names = <String>{};
    try {
      for (final line in File('/proc/net/route').readAsLinesSync().skip(1)) {
        final fields = line.split(RegExp(r'\s+'));
        // Iface Destination Gateway Flags ... Mask: the default route has
        // destination and mask 0 and is up (RTF_UP).
        if (fields.length > 7 &&
            fields[1] == '00000000' &&
            fields[7] == '00000000' &&
            (int.tryParse(fields[3], radix: 16) ?? 0) & 1 == 1) {
          names.add(fields[0]);
        }
      }
    } on Object {
      // No IPv4 routes.
    }
    try {
      for (final line in File('/proc/net/ipv6_route').readAsLinesSync()) {
        final fields = line.trim().split(RegExp(r'\s+'));
        if (fields.length == 10 &&
            fields[0] == '0' * 32 &&
            fields[1] == '00' &&
            fields[9] != 'lo' &&
            (int.tryParse(fields[8], radix: 16) ?? 0) & 1 == 1) {
          names.add(fields[9]);
        }
      }
    } on Object {
      // No IPv6 routes.
    }
    return names;
  }
}

/// EvolutionX's network traffic monitor in the status bar: the speed over
/// its unit, 7 and 6 dp bold body font, lines at 0.95, ending at an arrow
/// pair (stat_sys_network_traffic*, 14 x 18 dp: the idle arrows at 30 %),
/// in a view 30 dp wide, 18 dp without arrows. Hidden while offline, and
/// with auto-hide while the shown direction is at or under the threshold.
class NetworkTrafficMonitor extends ConsumerWidget {
  const NetworkTrafficMonitor({super.key, required this.color, this.scale = 1});

  final Color color;
  final double scale;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(
      shellSettingsProvider.select((settings) => settings.statusBar),
    );
    if (!settings.networkTraffic) return const SizedBox.shrink();
    final sample = ref.watch(networkTrafficProvider);
    if (!networkTrafficShown(settings, sample)) return const SizedBox.shrink();
    final mode = settings.networkTrafficMode;
    final up = mode != NetworkTrafficMode.down;
    final down = mode != NetworkTrafficMode.up;

    final int speed;
    // NetworkTraffic's sub-mode: which arrow lights when both are shown.
    var lit = mode;
    if (up && down) {
      speed = sample.upload > sample.download ? sample.upload : sample.download;
      lit = sample.upload > sample.download
          ? NetworkTrafficMode.up
          : sample.download > sample.upload
          ? NetworkTrafficMode.down
          : NetworkTrafficMode.all;
    } else {
      speed = down ? sample.download : sample.upload;
    }
    final (number, unit) = networkTrafficText(
      speed,
      bytes: settings.networkTrafficBytes,
    );
    final moving = sample.upload > 0 || sample.download > 0;
    final s = scale;
    final hideArrows = settings.networkTrafficHideArrows;
    final base = DefaultTextStyle.of(context).style.copyWith(
      color: color,
      fontWeight: FontWeight.w700,
      height: 0.95,
      letterSpacing: 0,
    );
    final text = Text.rich(
      TextSpan(
        children: <InlineSpan>[
          TextSpan(
            text: number,
            style: TextStyle(fontSize: 7 * s),
          ),
          const TextSpan(text: '\n'),
          TextSpan(
            text: unit,
            style: TextStyle(fontSize: 6 * s),
          ),
        ],
      ),
      style: base,
      textAlign: TextAlign.end,
      textScaler: TextScaler.noScaling,
      maxLines: 2,
      softWrap: false,
      overflow: TextOverflow.visible,
    );
    return SizedBox(
      width: (hideArrows ? 18 : 30) * s,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: <Widget>[
          Flexible(child: text),
          if (!hideArrows)
            SvgPicture.string(
              _arrows(moving ? lit : null),
              width: 14 * s,
              height: 18 * s,
              colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
            ),
        ],
      ),
    );
  }

  /// stat_sys_network_traffic (null: idle), _up, _down or _updown.
  static String _arrows(NetworkTrafficMode? lit) {
    String path(String d, bool on) =>
        '<path d="$d" fill="#ffffff"${on ? '' : ' fill-opacity="0.301961"'}/>';
    const downPath = 'M9,16l3-3h-2V8H8v5H6L9,16z';
    const upPath = 'M5,2L2,5h2v5h2V5h2L5,2z';
    final upOn = lit == NetworkTrafficMode.up || lit == NetworkTrafficMode.all;
    final downOn =
        lit == NetworkTrafficMode.down || lit == NetworkTrafficMode.all;
    return '<svg xmlns="http://www.w3.org/2000/svg" width="14" height="18" '
        'viewBox="0 0 14 18">${path(downPath, downOn)}${path(upPath, upOn)}'
        '</svg>';
  }
}

/// NetworkTraffic's mIsActive: on, online, and with auto-hide, the shown
/// direction above the threshold (KB/s).
bool networkTrafficShown(
  ShellStatusBarSettings settings,
  NetworkTrafficSample sample,
) {
  if (!settings.networkTraffic || !sample.online) return false;
  if (!settings.networkTrafficAutoHide) return true;
  final mode = settings.networkTrafficMode;
  final threshold = settings.networkTrafficThreshold * 1000;
  return (mode != NetworkTrafficMode.down && sample.upload > threshold) ||
      (mode != NetworkTrafficMode.up && sample.download > threshold);
}

/// NetworkTraffic.formatOutput: [speed] in bytes per second as a number
/// and its unit (bits per second unless [bytes]), 1000 to the kilo.
(String, String) networkTrafficText(int speed, {required bool bytes}) {
  final value = bytes ? speed : speed * 8;
  final suffix = bytes ? 'B/s' : 'b/s';
  String two(double v) => _trim(v.toStringAsFixed(2)); // 0.##
  String one(double v) => _trim(v.toStringAsFixed(1)); // #0.#
  String none(double v) => v.round().toString(); // ##0
  const kilo = 1000;
  const mega = 1000 * kilo;
  const giga = 1000 * mega;
  if (value >= giga) return (two(value / giga), 'G$suffix');
  if (value >= 100 * mega) return (none(value / mega), 'M$suffix');
  if (value >= 10 * mega) return (one(value / mega), 'M$suffix');
  if (value >= mega) return (two(value / mega), 'M$suffix');
  final k = bytes ? 'kB/s' : 'kb/s';
  if (value >= 100 * kilo) return (none(value / kilo), k);
  if (value >= 10 * kilo) return (one(value / kilo), k);
  return (two(value / kilo), k);
}

/// DecimalFormat's optional digits: no trailing zeros or point.
String _trim(String fixed) {
  if (!fixed.contains('.')) return fixed;
  final trimmed = fixed.replaceFirst(RegExp(r'0+$'), '');
  return trimmed.endsWith('.')
      ? trimmed.substring(0, trimmed.length - 1)
      : trimmed;
}
