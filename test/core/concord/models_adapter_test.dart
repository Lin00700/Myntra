import 'dart:io';

import 'package:fl_clash/core/concord/china_geodata.dart';
import 'package:fl_clash/core/concord/models_adapter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('models_adapter', () {
    test('normalizes Concord group types', () {
      expect(normalizeConcordGroupType('select'), 'Selector');
      expect(normalizeConcordGroupType('Selector'), 'Selector');
      expect(normalizeConcordGroupType('url-test'), 'URLTest');
      expect(normalizeConcordGroupType('URLTest'), 'URLTest');
      expect(normalizeConcordGroupType('fallback'), 'Fallback');
      expect(normalizeConcordGroupType('load-balance'), 'LoadBalance');
      expect(normalizeConcordGroupType('loadbalance'), 'LoadBalance');
      expect(normalizeConcordGroupType('relay'), 'Relay');
      expect(normalizeConcordGroupType('CustomType'), 'CustomType');
    });

    test('converts groups, nodes, and states into ProxiesData', () {
      final data = concordGroupsToProxiesData(
        {
          'nodes': [
            {'name': 'NodeA', 'type': 'http', 'provider': 'sub'},
            {'name': 'NodeB', 'type': 'naive'},
            'invalid-entry',
          ],
          'groups': [
            {
              'name': 'Myntra',
              'type': 'select',
              'now': 'NodeA',
              'all': ['NodeA', 'NodeB'],
              'test_url': 'https://example.com',
              'hidden': false,
              'icon': 'icon.svg',
            },
            {
              'name': 'Myntra UDP',
              'type': 'select',
              'now': 'REJECT',
              'hidden': true,
            },
            {'no-name': true},
          ],
          'order': ['Myntra', 'Myntra UDP'],
        },
        statesResult: {
          'proxies': [
            {'name': 'NodeA', 'udp': true, 'alive': true},
            {'name': 'NodeB', 'udp': false, 'alive': false},
            {'name': 'Myntra', 'udp': true, 'alive': true},
            'skip',
          ],
        },
      );

      expect(data.all, ['Myntra', 'Myntra UDP']);
      final nodeA = data.proxies['NodeA'] as Map<String, dynamic>;
      expect(nodeA['provider'], 'sub');
      expect(nodeA['udp'], isTrue);
      expect(nodeA['alive'], isTrue);
      final nodeB = data.proxies['NodeB'] as Map<String, dynamic>;
      expect(nodeB.containsKey('provider'), isFalse);
      expect(nodeB['alive'], isFalse);
      final mainGroup = data.proxies['Myntra'] as Map<String, dynamic>;
      expect(mainGroup['type'], 'Selector');
      expect(mainGroup['now'], 'NodeA');
      expect(mainGroup['all'], ['NodeA', 'NodeB']);
      expect(mainGroup['testUrl'], 'https://example.com');
      expect(mainGroup['icon'], 'icon.svg');
      final udpGroup = data.proxies['Myntra UDP'] as Map<String, dynamic>;
      expect(udpGroup['hidden'], isTrue);
      expect(udpGroup['all'], isEmpty);
    });

    test('converts delay responses with positive and missing values', () {
      final ok = concordDelayToModel({
        'name': 'NodeA',
        'url': 'https://example.com',
        'value': 42,
      });
      expect(ok.name, 'NodeA');
      expect(ok.url, 'https://example.com');
      expect(ok.value, 42);

      final timeout = concordDelayToModel({'name': 'NodeB', 'value': 0});
      expect(timeout.value, -1);
      expect(timeout.url, '');
    });

    test('converts proxy and rule providers with subscription info', () {
      final providers = concordProviderListToModels({
        'providers': [
          {
            'name': 'sub',
            'type': 'proxy',
            'path': 'sub.yaml',
            'count': 3,
            'vehicle_type': 'HTTP',
            'updated_at': 1700000000000,
            'subscription_info': {
              'upload': 10,
              'download': 20,
              'total': 100,
              'expire': 1800000000,
            },
          },
          {'name': 'cn-ip', 'type': 'rule', 'count': 500, 'updated_at': 0},
        ],
      });

      expect(providers, hasLength(2));
      expect(providers.first.type, 'Proxy');
      expect(providers.first.vehicleType, 'HTTP');
      expect(providers.first.count, 3);
      expect(providers.first.subscriptionInfo?.total, 100);
      expect(
        providers.first.updateAt,
        DateTime.fromMillisecondsSinceEpoch(1700000000000),
      );
      expect(providers.last.type, 'Rule');
      expect(providers.last.vehicleType, 'File');
      expect(providers.last.subscriptionInfo, isNull);
      expect(providers.last.updateAt, DateTime.fromMillisecondsSinceEpoch(0));
      expect(concordProviderListToModels({}), isEmpty);
    });
  });

  group('china_geodata', () {
    test('builds China-direct rule providers and rule lines', () {
      final providers = buildChinaDirectRuleProviders(
        cnDomainMrsPath: '/tmp/cn_domain.mrs',
        cnIpMrsPath: '/tmp/cn_ip.mrs',
      );
      expect(
        providers.keys,
        containsAll([
          concordAs132203Provider,
          concordCnDomainProvider,
          concordCnIpProvider,
        ]),
      );
      expect(providers[concordCnDomainProvider]?['format'], 'mrs');
      expect(providers[concordCnIpProvider]?['behavior'], 'ipcidr');

      final lines = buildChinaDirectRuleLines(hasCnDomain: true, hasCnIp: true);
      expect(lines, [
        'RULE-SET,$concordCnDomainProvider,DIRECT',
        'RULE-SET,$concordCnIpProvider,DIRECT,no-resolve',
        'RULE-SET,$concordAs132203Provider,DIRECT,no-resolve',
      ]);
    });

    test('stages China geodata only when both MRS files exist', () async {
      final root = await Directory.systemTemp.createTemp('myntra-geodata-');
      addTearDown(() async {
        if (await root.exists()) await root.delete(recursive: true);
      });

      final src = await Directory('${root.path}/src').create();
      final home = await Directory('${root.path}/home').create();

      final missing = await stageChinaGeodata(homeDir: home, sourceDir: src);
      expect(missing.cnDomainPath, isNull);
      expect(missing.cnIpPath, isNull);

      await File('${src.path}/cn_domain.mrs').writeAsBytes([1, 2, 3]);
      await File('${src.path}/cn_ip.mrs').writeAsBytes([4, 5, 6]);

      final staged = await stageChinaGeodata(homeDir: home, sourceDir: src);
      expect(staged.cnDomainPath, isNotNull);
      expect(staged.cnIpPath, isNotNull);
      expect(await File(staged.cnDomainPath!).readAsBytes(), [1, 2, 3]);
      expect(await File(staged.cnIpPath!).readAsBytes(), [4, 5, 6]);
    });
  });
}
