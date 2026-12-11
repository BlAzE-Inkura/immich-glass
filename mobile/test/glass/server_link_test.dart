import 'package:flutter_test/flutter_test.dart';
import 'package:immich_mobile/constants/constants.dart';
import 'package:immich_mobile/widgets/glass/server_link.dart';

void main() {
  test('the default server is empty unless dart-define sets it', () {
    expect(kGlassDefaultServerUrl, isEmpty);
  });

  test('classifies Tailscale, LAN and external hosts', () {
    // Example address in the documentation range, not a real server.
    expect(classifyServerUrl('http://100.64.0.1:2283'), GlassLinkKind.tailscale);
    expect(classifyServerUrl('http://100.127.255.255'), GlassLinkKind.tailscale);
    expect(classifyServerUrl('http://100.63.1.1'), GlassLinkKind.external);
    expect(classifyServerUrl('http://100.128.0.1'), GlassLinkKind.external);
    expect(classifyServerUrl('http://192.168.1.20:2283'), GlassLinkKind.lan);
    expect(classifyServerUrl('http://10.0.0.8'), GlassLinkKind.lan);
    expect(classifyServerUrl('http://172.16.5.5'), GlassLinkKind.lan);
    expect(classifyServerUrl('http://172.32.0.1'), GlassLinkKind.external);
    expect(classifyServerUrl('http://127.0.0.1:2283'), GlassLinkKind.lan);
    expect(classifyServerUrl('https://photos.example.com'), GlassLinkKind.external);
    expect(classifyServerUrl(null), GlassLinkKind.external);
  });

  test('labels match the connection pill', () {
    expect(glassLinkLabel(GlassLinkKind.lan), 'LAN');
    expect(glassLinkLabel(GlassLinkKind.tailscale), 'Tailscale');
    expect(glassLinkLabel(GlassLinkKind.external), 'Extern');
  });
}
