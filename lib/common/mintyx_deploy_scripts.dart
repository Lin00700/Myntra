import 'dart:io';
import 'dart:typed_data';

const mintyxDefaultAdminUser = 'admin';
const mintyxDefaultMyntraClientName = 'Myntra';

const mintyxPanelBinaryPath = '/usr/local/bin/mintyx';
const mintyxDataDir = '/var/lib/mintyx';
const mintyxXrayDir = '/usr/local/lib/mintyx';
const mintyxDefaultPanelAddr = '127.0.0.1:8088';
const mintyxUnitPath = '/etc/systemd/system/mintyx.service';
const mintyxLinkUser = 'mintyx-link';
const mintyxLinkHome = '/var/lib/mintyx-link';
const mintyxLinkSshdDropIn = '/etc/ssh/sshd_config.d/05-mintyx-link.conf';
const mintyxLinkLock = '/run/mintyx-link.lock';
const mintyxSshdConfigPath = '/etc/ssh/sshd_config';

const mintyxUploadTmpPrefix = '/tmp/mintyx-upload.';
const mintyxUploadMismatchExit = 3;

const mintyxXrayVersion = '26.11.9';
const mintyxXrayReleaseBase =
    'https://github.com/XTLS/Xray-core/releases/download';

typedef MintyxPinnedAsset = ({String name, String sha256});

const Map<String, MintyxPinnedAsset> mintyxXrayAssets = {
  'amd64': (
    name: 'Xray-linux-64.zip',
    sha256: 'b651f7e1d9966ee2c1b1ee1bf8b52c72771824d3065dce96bbc8bcc19ed95f82',
  ),
  'arm64': (
    name: 'Xray-linux-arm64-v8a.zip',
    sha256: '64ed6858982a7f5eb85d88b811089063bd4f17561f4c8f44e0f1dc8e6f6430be',
  ),
};

const mintyxCaddyNaiveTag = 'caddy-naive-v2.11.7-1';
const mintyxCaddyNaiveVersion = '2.11.7';
const mintyxCaddyReleaseBase =
    'https://github.com/Link2theWorld/mintyx/releases/download';

const Map<String, MintyxPinnedAsset> mintyxCaddyAssets = {
  'amd64': (
    name: 'caddy-naive-linux-amd64',
    sha256: 'ae0062d9472bde90be8fcbacaac6da7e062a93e86a34421e28a315cb07dff8c6',
  ),
  'arm64': (
    name: 'caddy-naive-linux-arm64',
    sha256: '82995bfcb4f4ef660e8be5c64df073a06016eea858a8fb0914dab1aed0cbd022',
  ),
};

String mintyxShellQuote(String value) => "'${value.replaceAll("'", r"'\''")}'";

class MintyxScript {
  const MintyxScript({
    required this.name,
    required this.body,
    this.vars = const [],
  });

  final String name;
  final String body;
  final List<(String, String)> vars;

  String render() {
    final buffer = StringBuffer()
      ..writeln('# mintyx:$name')
      ..writeln('set -eu');
    for (final (varName, varValue) in vars) {
      buffer.writeln('$varName=${mintyxShellQuote(varValue)}');
    }
    var trimmed = body;
    while (trimmed.startsWith('\n')) {
      trimmed = trimmed.substring(1);
    }
    buffer.write(trimmed);
    if (!trimmed.endsWith('\n')) {
      buffer.writeln();
    }
    return buffer.toString();
  }
}

class MintyxCommandOutput {
  const MintyxCommandOutput({required this.stdout, required this.stderr});

  final String stdout;
  final String stderr;

  Map<String, String> get values {
    final result = <String, String>{};
    for (final rawLine in stdout.split('\n')) {
      final line = rawLine.trim();
      final eq = line.indexOf('=');
      if (eq > 0) {
        result[line.substring(0, eq)] = line.substring(eq + 1);
      }
    }
    return result;
  }

  String lastStderrLines([int maxLines = 6]) => _tailLines(stderr, maxLines);

  String lastStdoutLines([int maxLines = 8]) => _tailLines(stdout, maxLines);

  static String _tailLines(String text, int maxLines) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    final lines = trimmed.split('\n');
    if (lines.length <= maxLines) {
      return lines.join('\n');
    }
    return lines.sublist(lines.length - maxLines).join('\n');
  }
}

const _unitHead = '''
[Unit]
Description=Mintyx panel
After=network-online.target
Wants=network-online.target

[Service]
''';

const _unitExec =
    'ExecStart=$mintyxPanelBinaryPath -data $mintyxDataDir '
    '-listen $mintyxDefaultPanelAddr -xray $mintyxXrayDir/xray';

const _unitTail = r'''

ExecReload=/bin/kill -HUP $MAINPID
KillMode=mixed
Restart=on-failure
RestartSec=3
LimitNOFILE=65536

[Install]
WantedBy=multi-user.target''';

String mintyxUnitFor([String geoDir = '']) {
  if (geoDir.isEmpty) {
    return '$_unitHead$_unitExec$_unitTail';
  }
  return '$_unitHead$_unitExec -geo-dir $geoDir$_unitTail';
}

String? mintyxGoArch(String uname) => switch (uname.trim()) {
  'x86_64' || 'amd64' => 'amd64',
  'aarch64' || 'arm64' => 'arm64',
  _ => null,
};

bool isValidMintyxGeoDir(String dir) {
  if (dir.length < 2 ||
      !dir.startsWith('/') ||
      dir.contains('//') ||
      dir.contains('/../') ||
      dir.endsWith('/..')) {
    return false;
  }
  return RegExp(r'^[A-Za-z0-9._\-/]+$').hasMatch(dir);
}

bool isValidMintyxDomain(String domain) {
  if (domain.isEmpty ||
      domain.length > 253 ||
      !domain.contains('.') ||
      InternetAddress.tryParse(domain) != null) {
    return false;
  }
  final labels = domain.split('.');
  for (final label in labels) {
    if (label.isEmpty ||
        label.length > 63 ||
        label.startsWith('-') ||
        label.endsWith('-') ||
        !RegExp(r'^[a-z0-9-]+$').hasMatch(label)) {
      return false;
    }
  }
  final last = labels.last;
  return !RegExp(r'^[0-9]+$').hasMatch(last);
}

enum MintyxElfInspectStatus { amd64, arm64, unsupportedMachine, notElf }

typedef MintyxElfInspection = ({
  MintyxElfInspectStatus status,
  String? arch,
  int? machine,
});

MintyxElfInspection inspectElfHeader(List<int> headerBytes) {
  if (headerBytes.length < 20 ||
      headerBytes[0] != 0x7f ||
      headerBytes[1] != 0x45 ||
      headerBytes[2] != 0x4c ||
      headerBytes[3] != 0x46) {
    return (status: MintyxElfInspectStatus.notElf, arch: null, machine: null);
  }
  final elfClass = headerBytes[4];
  if (elfClass != 1 && elfClass != 2) {
    return (status: MintyxElfInspectStatus.notElf, arch: null, machine: null);
  }
  final dataEncoding = headerBytes[5];
  if (dataEncoding != 1 && dataEncoding != 2) {
    return (status: MintyxElfInspectStatus.notElf, arch: null, machine: null);
  }
  final bytes = headerBytes is Uint8List
      ? headerBytes
      : Uint8List.fromList(headerBytes);
  final view = ByteData.sublistView(bytes);
  final endian = dataEncoding == 1 ? Endian.little : Endian.big;
  final machine = view.getUint16(18, endian);
  return switch (machine) {
    62 => (
      status: MintyxElfInspectStatus.amd64,
      arch: 'amd64',
      machine: machine,
    ),
    183 => (
      status: MintyxElfInspectStatus.arm64,
      arch: 'arm64',
      machine: machine,
    ),
    _ => (
      status: MintyxElfInspectStatus.unsupportedMachine,
      arch: null,
      machine: machine,
    ),
  };
}

String? parseSha256SumsForAsset(String content, String assetName) {
  final linePattern = RegExp(r'^([0-9a-fA-F]{64})\s+\*?(.+)$');
  for (final rawLine in content.split('\n')) {
    final line = rawLine.trim();
    if (line.isEmpty || line.startsWith('#')) {
      continue;
    }
    final match = linePattern.firstMatch(line);
    if (match == null) {
      continue;
    }
    final sum = match.group(1)!.toLowerCase();
    var file = match.group(2)!.trim();
    if (file.startsWith('./')) {
      file = file.substring(2);
    }
    if (file == assetName) {
      return sum;
    }
  }
  return null;
}

String mintyxReleaseAssetUrl({
  required String releaseBase,
  required String releaseTag,
  required String assetName,
}) {
  var base = releaseBase.trim();
  while (base.endsWith('/')) {
    base = base.substring(0, base.length - 1);
  }
  final tag = releaseTag.trim();
  if (tag.isNotEmpty && tag != 'latest') {
    return '$base/$tag/$assetName';
  }
  const downloadSuffix = '/releases/download';
  if (base.endsWith(downloadSuffix)) {
    final prefix = base.substring(0, base.length - downloadSuffix.length);
    return '$prefix/releases/latest/download/$assetName';
  }
  return '$base/latest/$assetName';
}

typedef MintyxDiscoveredPanelInfo = ({
  String binary,
  String dataDir,
  String listenAddr,
  bool hasTls,
});

MintyxDiscoveredPanelInfo parseMintyxPanelInfo({
  required String execLine,
  required String cmdline,
}) {
  var binary = mintyxPanelBinaryPath;
  var dataDir = mintyxDataDir;
  var listenAddr = mintyxDefaultPanelAddr;
  var hasTls = false;

  var rawCmd = cmdline;
  if (rawCmd.endsWith('\x1f')) {
    rawCmd = rawCmd.substring(0, rawCmd.length - 1);
  }
  final List<String> argv;
  if (rawCmd.isNotEmpty) {
    argv = rawCmd.split('\x1f');
  } else if (execLine.trim().isNotEmpty) {
    argv = splitSystemdExec(execLine);
  } else {
    argv = const [];
  }
  if (argv.isEmpty) {
    return (
      binary: binary,
      dataDir: dataDir,
      listenAddr: listenAddr,
      hasTls: hasTls,
    );
  }
  final binCandidate = argv.first.replaceFirst(RegExp(r'^[-@+!:]+'), '');
  if (binCandidate.startsWith('/')) {
    binary = binCandidate;
  }
  var listenRaw = '';
  for (var i = 1; i < argv.length; i++) {
    final arg = argv[i];
    if (!arg.startsWith('-')) {
      continue;
    }
    final trimmed = arg.replaceFirst(RegExp(r'^-+'), '');
    final eq = trimmed.indexOf('=');
    final String name;
    String? value;
    if (eq != -1) {
      name = trimmed.substring(0, eq);
      value = trimmed.substring(eq + 1);
    } else {
      name = trimmed;
      if (i + 1 < argv.length) {
        i++;
        value = argv[i];
      }
    }
    switch (name) {
      case 'listen':
        if (value != null) {
          listenRaw = value;
        }
      case 'data':
        if (value != null && value.isNotEmpty) {
          dataDir = value;
        }
      case 'tls-cert':
        if (value != null && value.isNotEmpty) {
          hasTls = true;
        }
    }
  }
  if (listenRaw.isNotEmpty) {
    listenAddr = normalizeMintyxPanelAddr(listenRaw);
  }
  return (
    binary: binary,
    dataDir: dataDir,
    listenAddr: listenAddr,
    hasTls: hasTls,
  );
}

List<String> splitSystemdExec(String text) {
  final args = <String>[];
  final current = StringBuffer();
  var inToken = false;
  String? quote;
  for (var i = 0; i < text.length; i++) {
    final ch = text[i];
    if (quote != null) {
      if (ch == r'\' && quote == '"' && i + 1 < text.length) {
        i++;
        current.write(text[i]);
        continue;
      }
      if (ch == quote) {
        quote = null;
        continue;
      }
      current.write(ch);
      continue;
    }
    switch (ch) {
      case ' ' || '\t' || '\r' || '\n':
        if (inToken) {
          args.add(current.toString());
          current.clear();
          inToken = false;
        }
      case "'" || '"':
        quote = ch;
        inToken = true;
      case r'\':
        if (i + 1 < text.length) {
          i++;
          current.write(text[i]);
          inToken = true;
        }
      default:
        current.write(ch);
        inToken = true;
    }
  }
  if (inToken) {
    args.add(current.toString());
  }
  return args;
}

String normalizeMintyxPanelAddr(String raw) {
  final value = raw.trim();
  String hostPart;
  String portPart;
  if (value.startsWith('[')) {
    final end = value.indexOf(']:');
    if (end < 1) {
      throw FormatException('Invalid panel listen address: $raw');
    }
    hostPart = value.substring(1, end);
    portPart = value.substring(end + 2);
  } else {
    final colon = value.lastIndexOf(':');
    if (colon < 0) {
      throw FormatException('Invalid panel listen address: $raw');
    }
    hostPart = value.substring(0, colon);
    portPart = value.substring(colon + 1);
  }
  final port = int.tryParse(portPart);
  if (port == null || port < 1 || port > 65535) {
    throw FormatException('Panel listen port out of range: $portPart');
  }
  if (hostPart.isEmpty || hostPart == '0.0.0.0') {
    hostPart = '127.0.0.1';
  } else if (hostPart == '::') {
    hostPart = '::1';
  }
  final parsedIp = InternetAddress.tryParse(hostPart);
  if (parsedIp == null) {
    if (hostPart.isEmpty ||
        RegExp(r'''[\s",;'\\\x00-\x1f\x7f]''').hasMatch(hostPart)) {
      throw FormatException('Unsafe panel listen host: $hostPart');
    }
    return '$hostPart:$port';
  }
  if (parsedIp.type == InternetAddressType.IPv6) {
    return '[$hostPart]:$port';
  }
  return '$hostPart:$port';
}

String sanitizeMintyxKeyCommentName(String name) {
  final buffer = StringBuffer();
  var prevSpace = false;
  for (final rune in name.trim().runes) {
    final isControl = rune <= 0x1f || (rune >= 0x7f && rune <= 0x9f);
    final ch = String.fromCharCode(rune);
    final isWhitespace = isControl || RegExp(r'\s').hasMatch(ch);
    if (isWhitespace) {
      if (!prevSpace && buffer.isNotEmpty) {
        buffer.write(' ');
        prevSpace = true;
      }
      continue;
    }
    buffer.writeCharCode(rune);
    prevSpace = false;
  }
  final cleaned = buffer.toString().trim();
  return cleaned.isEmpty ? 'server' : cleaned;
}

String formatMintyxAuthorizedKeyLine({
  required String panelAddr,
  required String publicKeyAuthorized,
  required String displayName,
  required DateTime now,
}) {
  final normalizedAddr = normalizeMintyxPanelAddr(panelAddr);
  final pub = publicKeyAuthorized.trim();
  final safeName = sanitizeMintyxKeyCommentName(displayName);
  final utc = now.toUtc();
  final yyyy = utc.year.toString().padLeft(4, '0');
  final mm = utc.month.toString().padLeft(2, '0');
  final dd = utc.day.toString().padLeft(2, '0');
  return 'restrict,port-forwarding,permitopen="$normalizedAddr" '
      '$pub myntra $safeName $yyyy-$mm-$dd';
}

List<(String, String)> mintyxLinkKeyVars(String name, String value) => [
  ('USER', mintyxLinkUser),
  ('HOME_DIR', mintyxLinkHome),
  ('LOCK', mintyxLinkLock),
  (name, value),
];

const mintyxCmdUpload =
    'umask 077; t=\$(mktemp ${mintyxUploadTmpPrefix}XXXXXX) || exit 1; '
    'trap \'rm -f "\$t"; exit 1\' HUP INT TERM PIPE; '
    'if cat >"\$t"; then echo "\$t"; else rm -f "\$t"; exit 1; fi';

const mintyxShSha256 = r'''
sha256_of() {
  if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1" | cut -d' ' -f1
  elif command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | cut -d' ' -f1
  else openssl dgst -sha256 -r "$1" | cut -d' ' -f1
  fi
}
''';

const mintyxShInstallPkg = r'''
install_pkg() {
  if command -v apt-get >/dev/null 2>&1; then
    DEBIAN_FRONTEND=noninteractive apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y -qq "$1"
  elif command -v dnf >/dev/null 2>&1; then dnf install -y -q "$1"
  elif command -v yum >/dev/null 2>&1; then yum install -y -q "$1"
  elif command -v apk >/dev/null 2>&1; then apk add --no-cache "$1"
  elif command -v pacman >/dev/null 2>&1; then pacman -Sy --noconfirm "$1"
  elif command -v zypper >/dev/null 2>&1; then zypper --non-interactive install "$1"
  else return 1
  fi
}
''';

const mintyxShFetch = r'''
fetch() {
  if command -v curl >/dev/null 2>&1; then curl -fsSL --retry 3 --connect-timeout 20 -o "$2" "$1"
  else wget -q -O "$2" "$1"
  fi
}
''';

const mintyxShSshd = r'''
sshd_bin=$(command -v sshd || echo /usr/sbin/sshd)
reload_sshd() {
  systemctl reload ssh.service 2>/dev/null || systemctl reload sshd.service 2>/dev/null || {
    [ -f /run/sshd.pid ] && kill -HUP "$(cat /run/sshd.pid)"
  }
}
''';

const mintyxInspectBody = r'''
echo "os=$(uname -s)"
echo "arch=$(uname -m)"
if [ -d /run/systemd/system ] && command -v systemctl >/dev/null 2>&1; then
  echo "systemd=1"
else
  echo "systemd=0"
fi
''';

const mintyxInstallFileBody =
    mintyxShSha256 +
    r'''
trap 'rm -f "$SRC" "$DEST.new"' EXIT
if [ "$(sha256_of "$SRC")" != "$SHA256" ]; then
  echo "checksum=mismatch"
  exit 3
fi
mkdir -p "$(dirname "$DEST")"
cp "$SRC" "$DEST.new"
chmod "$MODE" "$DEST.new"
mv -f "$DEST.new" "$DEST"
echo "checksum=ok"
''';

const mintyxFileSha256Body =
    mintyxShSha256 +
    r'''
if [ -f "$FILE" ]; then echo "sha256=$(sha256_of "$FILE")"; else echo "sha256="; fi
''';

const mintyxPanelDownloadBody =
    mintyxShSha256 +
    mintyxShInstallPkg +
    mintyxShFetch +
    r'''
expected="$PINNED"
if [ -n "$expected" ] && [ -f "$DEST" ] && [ "$(sha256_of "$DEST")" = "$expected" ]; then
  echo "panel=unchanged"
  exit 0
fi

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
  install_pkg curl >&2 || { echo "problem=no-downloader"; exit 10; }
fi

work=$(mktemp -d)
trap 'rm -rf "$work"; rm -f "$DEST.new"' EXIT

if [ -z "$expected" ]; then
  fetch "$SUMS_URL" "$work/SHA256SUMS.txt" || { echo "problem=download"; exit 11; }
  expected=$(awk -v asset="$ASSET" '
    /^[[:space:]]*#/ || NF < 2 { next }
    {
      sum = tolower($1)
      file = $2
      sub(/^\*/, "", file)
      sub(/^\.\//, "", file)
      if (file == asset && length(sum) == 64 && sum ~ /^[0-9a-f]+$/) {
        print sum
        exit
      }
    }
  ' "$work/SHA256SUMS.txt" | tr -d ' \r')
  if [ -z "$expected" ]; then
    echo "problem=no-checksum"
    exit 15
  fi
  if [ -f "$DEST" ] && [ "$(sha256_of "$DEST")" = "$expected" ]; then
    echo "panel=unchanged"
    exit 0
  fi
fi

fetch "$ASSET_URL" "$work/mintyx" || { echo "problem=download"; exit 11; }
actual=$(sha256_of "$work/mintyx")
if [ "$actual" != "$expected" ]; then
  echo "problem=digest"
  echo "mintyx download digest: got $actual, expected $expected" >&2
  exit 12
fi

mkdir -p "$(dirname "$DEST")"
cp "$work/mintyx" "$DEST.new"
chmod 755 "$DEST.new"
"$DEST.new" -h 2>&1 | grep -q 'mintyx' || { echo "problem=not-runnable"; exit 14; }
if [ -f "$DEST" ]; then was=updated; else was=downloaded; fi
mv -f "$DEST.new" "$DEST"
echo "panel=$was"
''';

const mintyxXrayInstallBody =
    mintyxShSha256 +
    mintyxShInstallPkg +
    mintyxShFetch +
    r'''
has_version() {
  [ -x "$DIR/xray" ] && "$DIR/xray" version 2>/dev/null | head -n 1 | grep -q "^Xray $VERSION "
}
want_geo() {
  [ "$UPDATE_GEO" = 1 ] || [ ! -f "$DIR/geoip.dat" ] || [ ! -f "$DIR/geosite.dat" ]
}
had_xray=0
had_geo=0
if has_version; then had_xray=1; fi
if [ -f "$DIR/geoip.dat" ] || [ -f "$DIR/geosite.dat" ]; then had_geo=1; fi
if [ "$had_xray" = 1 ] && ! want_geo; then
  echo "xray=present"
  echo "geo=kept"
  exit 0
fi

unpack() {
  if command -v unzip >/dev/null 2>&1; then unzip -q -o "$1" -d "$2"
  elif command -v python3 >/dev/null 2>&1; then
    python3 -c 'import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])' "$1" "$2"
  elif command -v bsdtar >/dev/null 2>&1; then bsdtar -xf "$1" -C "$2"
  elif command -v busybox >/dev/null 2>&1; then busybox unzip -q -o "$1" -d "$2"
  else return 127
  fi
}

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
  install_pkg curl >&2 || { echo "problem=no-downloader"; exit 10; }
fi

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fetch "$BASE/v$VERSION/$ASSET" "$work/xray.zip" || { echo "problem=download"; exit 11; }
fetch "$BASE/v$VERSION/$ASSET.dgst" "$work/xray.zip.dgst" || { echo "problem=download"; exit 11; }

published=$(awk -F'= *' '$1 == "SHA2-256" || $1 == "SHA256" { print $2; exit }' "$work/xray.zip.dgst" | tr -d ' \r')
actual=$(sha256_of "$work/xray.zip")
if [ -z "$published" ] || [ "$actual" != "$published" ] || [ "$actual" != "$PINNED" ]; then
  echo "problem=digest"
  echo "Xray download digest: got $actual, release says ${published:-nothing}, expected $PINNED" >&2
  exit 12
fi

mkdir "$work/out"
if ! unpack "$work/xray.zip" "$work/out"; then
  rm -rf "$work/out"; mkdir "$work/out"
  install_pkg unzip >&2 && unpack "$work/xray.zip" "$work/out" || { echo "problem=unpack"; exit 13; }
fi
[ -f "$work/out/xray" ] || { echo "problem=unpack"; exit 13; }

mkdir -p "$DIR"
geo_changed=0
for f in geoip.dat geosite.dat xray; do
  [ -f "$work/out/$f" ] || continue
  if [ "$f" = xray ]; then
    [ "$had_xray" = 1 ] && continue
  else
    if [ -f "$DIR/$f" ]; then
      [ "$UPDATE_GEO" = 1 ] || continue
      if cmp -s "$work/out/$f" "$DIR/$f"; then continue; fi
    fi
    geo_changed=1
  fi
  cp "$work/out/$f" "$DIR/$f.new"
  if [ "$f" = xray ]; then chmod 755 "$DIR/$f.new"; else chmod 644 "$DIR/$f.new"; fi
  mv -f "$DIR/$f.new" "$DIR/$f"
done
has_version || { echo "problem=not-runnable"; exit 14; }
if [ "$had_xray" = 1 ]; then echo "xray=present"; else echo "xray=installed"; fi
if [ "$geo_changed" = 0 ]; then echo "geo=kept"
elif [ "$had_geo" = 1 ]; then echo "geo=updated"
else echo "geo=installed"
fi
''';

const mintyxCaddyInstallBody =
    mintyxShSha256 +
    mintyxShInstallPkg +
    mintyxShFetch +
    r'''
if [ -f "$DIR/caddy-naive" ] && [ "$(sha256_of "$DIR/caddy-naive")" = "$PINNED" ]; then
  echo "caddy=present"
  exit 0
fi

if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
  install_pkg curl >&2 || { echo "problem=no-downloader"; exit 10; }
fi

work=$(mktemp -d)
trap 'rm -rf "$work"; rm -f "$DIR/caddy-naive.new"' EXIT
fetch "$BASE/$TAG/$ASSET" "$work/caddy-naive" || { echo "problem=download"; exit 11; }
actual=$(sha256_of "$work/caddy-naive")
if [ "$actual" != "$PINNED" ]; then
  echo "problem=digest"
  echo "caddy-naive download digest: got $actual, expected $PINNED" >&2
  exit 12
fi

mkdir -p "$DIR"
cp "$work/caddy-naive" "$DIR/caddy-naive.new"
chmod 755 "$DIR/caddy-naive.new"
"$DIR/caddy-naive.new" version >/dev/null 2>&1 || { echo "problem=not-runnable"; exit 14; }
if [ -f "$DIR/caddy-naive" ]; then was=updated; else was=installed; fi
mv -f "$DIR/caddy-naive.new" "$DIR/caddy-naive"
echo "caddy=$was"
''';

const mintyxServiceBody = r'''
mkdir -p "$DATA"
chmod 700 "$DATA"
if [ -f "$DATA/mintyx.db" ]; then
  echo "database=existing"
else
  echo "database=new"
fi
pending="$UNIT_PATH.pending"
restart_unit=0
if [ ! -f "$UNIT_PATH" ] || [ "$(cat "$UNIT_PATH")" != "$UNIT" ]; then
  printf '%s\n' "$UNIT" > "$UNIT_PATH.new"
  chmod 644 "$UNIT_PATH.new"
  : > "$pending"
  mv -f "$UNIT_PATH.new" "$UNIT_PATH"
  restart_unit=1
elif [ -f "$pending" ]; then
  restart_unit=1
fi
if [ "$restart_unit" = 1 ]; then
  systemctl daemon-reload
fi
systemctl enable mintyx.service >/dev/null 2>&1 || systemctl enable mintyx.service
stale=0
pid=$(systemctl show -p MainPID mintyx.service 2>/dev/null | cut -d= -f2)
if [ "${pid:-0}" != 0 ] && [ "$(readlink "$PROC/$pid/exe" 2>/dev/null)" != "$BIN" ]; then
  stale=1
fi
if [ "$restart_unit" = 1 ] || [ "$RESTART" = 1 ] || [ "$stale" = 1 ]; then
  systemctl restart mintyx.service
  rm -f "$pending"
  echo "service=restarted"
else
  systemctl start mintyx.service
  echo "service=started"
fi
''';

const mintyxUpgradeCheckBody = r'''
if [ ! -f "$DATA/mintyx.db" ]; then
  echo "deployed=0"
else
  echo "deployed=1"
fi
''';

const mintyxUpgradeRestartBody = r'''
stale=0
pid=$(systemctl show -p MainPID mintyx.service 2>/dev/null | cut -d= -f2)
if [ "${pid:-0}" != 0 ] && [ "$(readlink "$PROC/$pid/exe" 2>/dev/null)" != "$BIN" ]; then
  stale=1
fi
if [ "$RESTART" = 1 ] || [ "$stale" = 1 ]; then
  systemctl restart mintyx.service
  echo "service=restarted"
else
  systemctl start mintyx.service
  echo "service=started"
fi
''';

const mintyxSetupKeyBody = r'''
key=$(head -n 1 "$DATA/setup-key" 2>/dev/null || true)
printf 'key=%s\n' "$key"
''';

const mintyxServiceLogBody = r'''
journalctl -u mintyx.service -n 15 --no-pager 2>/dev/null || true
''';

const mintyxFirewallBody = r'''
if command -v ufw >/dev/null 2>&1 && ufw status 2>/dev/null | grep -q "^Status: active"; then
  ufw allow "$PORT/tcp" >/dev/null
  echo "firewall=ufw"
elif command -v firewall-cmd >/dev/null 2>&1 && firewall-cmd --state >/dev/null 2>&1; then
  firewall-cmd --quiet --add-port="$PORT/tcp"
  firewall-cmd --quiet --permanent --add-port="$PORT/tcp"
  echo "firewall=firewalld"
else
  echo "firewall=none"
fi
''';

const mintyxResetPasswordBody = r'''
if [ ! -x "$BIN" ] || [ ! -f "$DATA/mintyx.db" ]; then
  echo "problem=not-installed"
  exit 0
fi
if [ "$DISABLE_TOTP" = 1 ]; then
  if ! "$BIN" reset-password -h 2>&1 | grep -q -- '-disable-totp'; then
    echo "problem=too-old"
    exit 0
  fi
  out=$("$BIN" reset-password -data "$DATA" -disable-totp)
  totp_disabled=1
else
  out=$("$BIN" reset-password -data "$DATA")
  totp_disabled=0
fi
printf '%s\n' "$out" | sed -n 's/^username: /user=/p; s/^password: /password=/p'
echo "totp_disabled=$totp_disabled"
''';

const mintyxPanelInfoBody = r'''
unit_text=$(systemctl cat mintyx.service 2>/dev/null || cat "$UNIT_PATH" 2>/dev/null || true)
exec_line=$(printf '%s\n' "$unit_text" | awk '
  /\\$/ { sub(/\\$/, ""); buf = buf $0; next }
  { line = buf $0; buf = "" }
  line ~ /^[[:space:]]*ExecStart[[:space:]]*=/ {
    sub(/^[[:space:]]*ExecStart[[:space:]]*=[[:space:]]*/, "", line)
    if (length(line) > 0) last = line
  }
  END { print last }
')
printf 'exec=%s\n' "$exec_line"
pid=$(systemctl show -p MainPID mintyx.service 2>/dev/null | cut -d= -f2 || true)
if [ -n "${pid:-}" ] && [ "$pid" != 0 ] && [ -r "$PROC/$pid/cmdline" ]; then
  cmdline=$(tr '\0' '\037' < "$PROC/$pid/cmdline")
  printf 'cmdline=%s\n' "$cmdline"
fi
''';

const mintyxTokenCreateBody = r'''
if [ ! -x "$BIN" ] || [ ! -f "$DATA/mintyx.db" ]; then
  echo "problem=not-installed"
  exit 0
fi
if ! "$BIN" -h 2>&1 | grep -q 'mintyx token create'; then
  echo "problem=too-old"
  exit 0
fi
errf=$(mktemp)
trap 'rm -f "$errf"' EXIT
rc=0
out=$("$BIN" token create -data "$DATA" -name "$NAME" -scope "$SCOPE" -json 2>"$errf") || rc=$?
if [ "$rc" -eq 0 ]; then
  printf 'token_json=%s\n' "$out"
  exit 0
fi
err=$(cat "$errf")
printf '%s\n' "$err" >&2
case "$err" in
  *"no admin account"*) echo "problem=not-deployed"; exit 0 ;;
  *"already 50 tokens"*) echo "problem=too-many-tokens"; exit 0 ;;
esac
exit "$rc"
''';

const mintyxTokenRevokeBody = r'''
if [ ! -x "$BIN" ] || ! "$BIN" -h 2>&1 | grep -q 'mintyx token revoke'; then
  echo "revoked=no"
  exit 0
fi
"$BIN" token revoke -data "$DATA" -id "$ID" >/dev/null
echo "revoked=yes"
''';

const mintyxTokenRevokeHashBody = r'''
if [ ! -x "$BIN" ] || ! "$BIN" -h 2>&1 | grep -qF -- '-sha256 HEX'; then
  echo "revoked=unsupported"
  exit 0
fi
errf=$(mktemp)
trap 'rm -f "$errf"' EXIT
rc=0
"$BIN" token revoke -data "$DATA" -sha256 "$SHA256" >/dev/null 2>"$errf" || rc=$?
if [ "$rc" -eq 0 ]; then
  echo "revoked=yes"
  exit 0
fi
err=$(cat "$errf")
case "$err" in
  *"no API token with this SHA-256"*) echo "revoked=gone"; exit 0 ;;
esac
printf '%s\n' "$err" >&2
exit "$rc"
''';

const mintyxLinkLockBody = r'''
if command -v flock >/dev/null 2>&1 && [ -d "${LOCK%/*}" ]; then
  exec 9>>"$LOCK"
  flock 9 || { echo "could not lock $LOCK" >&2; exit 1; }
fi
''';

const mintyxLinkUserBody =
    mintyxLinkLockBody +
    r'''
nologin=""
for s in /usr/sbin/nologin /sbin/nologin /bin/false /usr/bin/false; do
  if [ -x "$s" ]; then nologin="$s"; break; fi
done
if [ -z "$nologin" ]; then
  echo "no nologin shell found on server" >&2
  exit 1
fi
if ! id "$USER" >/dev/null 2>&1; then
  if command -v useradd >/dev/null 2>&1; then
    useradd -r -d "$HOME_DIR" -m -s "$nologin" "$USER"
    if command -v usermod >/dev/null 2>&1; then
      usermod -p '*' "$USER" 2>/dev/null || true
    fi
  elif command -v adduser >/dev/null 2>&1; then
    adduser -S -D -h "$HOME_DIR" -s "$nologin" "$USER"
  else
    echo "neither useradd nor adduser is available" >&2
    exit 1
  fi
else
  cur_shell=$(getent passwd "$USER" 2>/dev/null | cut -d: -f7 || awk -F: -v u="$USER" '$1 == u { print $7; exit }' /etc/passwd || true)
  case "$cur_shell" in
    /usr/sbin/nologin|/sbin/nologin|/bin/false|/usr/bin/false) ;;
    *)
      if command -v usermod >/dev/null 2>&1; then
        usermod -s "$nologin" "$USER"
      else
        echo "existing user $USER has shell $cur_shell and cannot be changed to $nologin" >&2
        exit 1
      fi
      ;;
  esac
fi
home=$(getent passwd "$USER" 2>/dev/null | cut -d: -f6 || awk -F: -v u="$USER" '$1 == u { print $6; exit }' /etc/passwd || true)
if [ -z "$home" ]; then home="$HOME_DIR"; fi
if [ "$home" != "$HOME_DIR" ]; then
  echo "existing user $USER has home $home, not $HOME_DIR; refusing to change it as root" >&2
  exit 1
fi
for p in "$home" "$home/.ssh" "$home/.ssh/authorized_keys"; do
  if [ -L "$p" ]; then
    echo "refusing to follow the symbolic link $p" >&2
    exit 1
  fi
done
uid=$(id -u "$USER")
gid=$(id -g "$USER")
umask 077
mkdir -p "$home" "$home/.ssh"
chmod 700 "$home" "$home/.ssh"
f="$home/.ssh/authorized_keys"
touch "$f"
chmod 600 "$f"
if ! grep -qxF -- "$KEY" "$f"; then
  [ -z "$(tail -c 1 "$f")" ] || echo >> "$f"
  printf '%s\n' "$KEY" >> "$f"
fi
chown "$uid:$gid" "$home" "$home/.ssh" "$f"
echo "home=$home"
echo "key=added"
''';

const mintyxLinkRemoveKeyBody =
    mintyxLinkLockBody +
    r'''
case "$PUBKEY" in
  ssh-*" "?*) ;;
  *) echo "PUBKEY is not a public key" >&2; exit 1 ;;
esac
if ! id "$USER" >/dev/null 2>&1; then
  echo "key=absent"
  exit 0
fi
home=$(getent passwd "$USER" 2>/dev/null | cut -d: -f6 || awk -F: -v u="$USER" '$1 == u { print $6; exit }' /etc/passwd || true)
if [ -z "$home" ]; then home="$HOME_DIR"; fi
f="$home/.ssh/authorized_keys"
if [ -L "$home" ] || [ -L "$home/.ssh" ] || [ -L "$f" ]; then
  echo "refusing to follow a symbolic link under $home" >&2
  exit 1
fi
if [ ! -f "$f" ]; then
  echo "key=absent"
  exit 0
fi
rc=0
grep -qF -- "$PUBKEY" "$f" || rc=$?
case "$rc" in
  0) ;;
  1) echo "key=absent"; exit 0 ;;
  *) echo "could not read $f" >&2; exit 1 ;;
esac
uid=$(id -u "$USER")
gid=$(id -g "$USER")
umask 077
tmp=$(mktemp "$home/.ssh/authorized_keys.mintyx.XXXXXX")
trap 'rm -f "$tmp"' EXIT
rc=0
grep -vF -- "$PUBKEY" "$f" > "$tmp" || rc=$?
if [ "$rc" -gt 1 ]; then
  echo "could not read $f; left it unchanged" >&2
  exit 1
fi
chmod 600 "$tmp"
mv -f "$tmp" "$f"
chown "$uid:$gid" "$f"
echo "key=removed"
''';

const mintyxLinkSshdBody =
    mintyxShSshd +
    r'''
effective_fwd() {
  "$sshd_bin" -T -C "user=$1,host=localhost,addr=127.0.0.1" 2>/dev/null | awk '$1 == "allowtcpforwarding" { print tolower($2); exit }'
}
allows_local() {
  case "$1" in yes|all|local) return 0 ;; *) return 1 ;; esac
}
cur=$(effective_fwd "$USER")
if [ "$cur" = local ]; then
  echo "result=already-allowed"
  exit 0
fi
if [ -z "$cur" ]; then
  global=$("$sshd_bin" -T 2>/dev/null | awk '$1 == "allowtcpforwarding" { print tolower($2); exit }' || true)
  if allows_local "$global"; then
    echo "result=already-allowed"
    exit 0
  fi
  if [ -z "$global" ]; then
    echo "result=unknown"
    exit 0
  fi
fi
give_up() {
  rm -f "$DROPIN"
  if allows_local "$cur"; then
    echo "result=already-allowed"
  else
    echo "result=$1"
  fi
  exit 0
}
if [ ! -f "$SSHD_CONFIG" ] || ! grep -qiE '^[[:space:]]*Include[[:space:]].*sshd_config\.d' "$SSHD_CONFIG"; then
  if allows_local "$cur"; then
    echo "result=already-allowed"
  else
    echo "result=no-include"
  fi
  exit 0
fi
root_before=$(effective_fwd root)
mkdir -p "$(dirname "$DROPIN")"
printf '# Written by mintyx-deploy: %s may only forward to the local panel.\nMatch User %s\n    AllowTcpForwarding local\n' "$USER" "$USER" > "$DROPIN"
chmod 644 "$DROPIN"
if ! "$sshd_bin" -t 2>/dev/null; then
  "$sshd_bin" -t >&2 || true
  give_up invalid
fi
root_after=$(effective_fwd root)
if [ -n "$root_before" ] && [ "$root_after" != "$root_before" ]; then
  give_up leaked
fi
if [ "$(effective_fwd "$USER")" != local ]; then
  give_up still-off
fi
if ! reload_sshd; then
  rm -f "$DROPIN"
  echo "result=reload-failed"
  exit 0
fi
echo "result=applied"
''';

const mintyxHostPublicKeysBody =
    mintyxShSshd +
    r'''
paths=$("$sshd_bin" -T 2>/dev/null | awk '$1 == "hostkey" { print $2 ".pub" }' || true)
for f in $paths /etc/ssh/ssh_host_*_key.pub; do
  [ -r "$f" ] || continue
  head -n 1 "$f" 2>/dev/null || true
done
''';
