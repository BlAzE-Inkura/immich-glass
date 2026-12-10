import 'dart:io';

/// How the active server URL is reached.
enum GlassLinkKind { lan, tailscale, external }

GlassLinkKind classifyServerUrl(String? url) {
  if (url == null || url.trim().isEmpty) {
    return GlassLinkKind.external;
  }
  final uri = Uri.tryParse(url.trim());
  if (uri == null || uri.host.isEmpty) {
    return GlassLinkKind.external;
  }
  return classifyServerHost(uri.host);
}

GlassLinkKind classifyServerHost(String host) {
  final normalized = host.toLowerCase();
  if (normalized == 'localhost' || normalized.endsWith('.local')) {
    return GlassLinkKind.lan;
  }

  final address = InternetAddress.tryParse(normalized);
  if (address == null) {
    return GlassLinkKind.external;
  }
  if (address.type == InternetAddressType.IPv6) {
    final first = address.rawAddress.isEmpty ? 0 : address.rawAddress[0];
    // fc00::/7 unique local.
    if (first & 0xfe == 0xfc) {
      return GlassLinkKind.lan;
    }
    return GlassLinkKind.external;
  }

  final bytes = address.rawAddress;
  final a = bytes[0];
  final b = bytes[1];
  // Tailscale CGNAT, checked before other private ranges.
  if (a == 100 && b >= 64 && b <= 127) {
    return GlassLinkKind.tailscale;
  }
  if (a == 10 || a == 127 || (a == 192 && b == 168) || (a == 172 && b >= 16 && b <= 31) || (a == 169 && b == 254)) {
    return GlassLinkKind.lan;
  }
  return GlassLinkKind.external;
}

String glassLinkLabel(GlassLinkKind kind) {
  return switch (kind) {
    GlassLinkKind.lan => 'LAN',
    GlassLinkKind.tailscale => 'Tailscale',
    GlassLinkKind.external => 'Extern',
  };
}
