import 'package:fl_clash/views/profiles/panel/desktop/app_icon.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final size in const [16.0, 64.0, 128.0]) {
    testWidgets('every icon paints at $size dp', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            children: [
              for (final art in PanelIconArt.values)
                PanelAppIcon(art: art, size: size),
              PanelAppIcon(monogram: '#grafana', size: size),
              PanelAppIcon(size: size),
            ],
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final icons = find.byType(PanelAppIcon).evaluate();
      expect(icons, hasLength(PanelIconArt.values.length + 2));
      expect(icons.map((icon) => icon.size).toSet(), {Size.square(size)});
    });
  }

  testWidgets("Hermes Agent's icon is the art of its own app icon", (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: PanelAppIcon(art: PanelIconArt.hermes),
      ),
    );

    final image = tester.widget<Image>(find.byType(Image)).image;
    final asset = (image as AssetImage).assetName;
    expect(asset, 'assets/images/apps/hermes_agent.png');
    expect((await rootBundle.load(asset)).lengthInBytes, greaterThan(0));
  });

  test('catalog ids map to their art and unknown ids to none', () {
    const arts = {
      'nginx': PanelIconArt.nginx,
      'caddy': PanelIconArt.caddy,
      'docker': PanelIconArt.docker,
      'vnstat': PanelIconArt.vnstat,
      'iperf3': PanelIconArt.iperf3,
      'htop': PanelIconArt.htop,
      'fail2ban': PanelIconArt.fail2ban,
      'claude-code': PanelIconArt.claude,
      'hermes-agent': PanelIconArt.hermes,
      'codex': PanelIconArt.chatgpt,
      'openclaw': PanelIconArt.openclaw,
    };
    for (final MapEntry(key: id, value: art) in arts.entries) {
      expect(panelSoftwareArt(id), art, reason: id);
    }
    expect(panelSoftwareArt('grafana'), isNull);
    expect(panelSoftwareArt(''), isNull);
  });
}
