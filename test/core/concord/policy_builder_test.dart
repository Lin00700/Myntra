import 'package:fl_clash/common/task.dart';
import 'package:fl_clash/core/concord/concord.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('buildConcordPolicy', () {
    test(
      'builds lockdown groups, UDP pairing, Safeguard, and fail-closed rules',
      () {
        const yaml = '''
proxies:
  - {name: Edge Naive, type: naive, server: edge.example.com, port: 443, username: u, password: p}
  - {name: Edge HY2, type: hysteria2, server: edge.example.com, port: 443, password: p}
  - {name: Lonely HTTP, type: http, server: lonely.example.com, port: 8080}
''';

        final built = buildConcordPolicy(
          yaml,
          const ConcordPolicyOptions(mixedPort: 7890),
        );

        expect(built.selectableNodes, ['Edge Naive', 'Lonely HTTP']);
        expect(built.allNodes, ['Edge Naive', 'Edge HY2', 'Lonely HTTP']);
        expect(built.initialSelection[concordLockdownGroup], 'Edge Naive');
        expect(built.initialSelection[concordUdpCarrierGroup], 'Edge HY2');
        expect(built.initialUdpCarrier, 'Edge HY2');

        final groups = (built.config['proxy-groups'] as List)
            .cast<Map<String, dynamic>>();
        final myntra = groups.firstWhere(
          (g) => g['name'] == concordLockdownGroup,
        );
        final safeguard = groups.firstWhere(
          (g) => g['name'] == concordSafeguardGroup,
        );
        final udp = groups.firstWhere(
          (g) => g['name'] == concordUdpCarrierGroup,
        );

        expect(myntra['proxies'], ['Edge Naive', 'Lonely HTTP']);
        expect(myntra['empty-fallback'], 'REJECT');
        expect(safeguard['proxies'], ['Myntra', 'Edge Naive', 'Lonely HTTP']);
        expect(safeguard['empty-fallback'], 'REJECT');
        expect(udp['hidden'], isTrue);
        expect(udp['proxies'], [
          'REJECT',
          'Edge Naive',
          'Edge HY2',
          'Lonely HTTP',
        ]);

        final rules = (built.config['rules'] as List).cast<String>();
        expect(rules.first, 'IP-CIDR6,::/0,REJECT,no-resolve');
        expect(rules, contains('DOMAIN-SUFFIX,anthropic.com,Safeguard'));
        expect(rules, contains('DOMAIN-SUFFIX,claude.ai,Safeguard'));
        expect(rules, contains('PROCESS-NAME-WILDCARD,claude*,Safeguard'));
        expect(rules.sublist(rules.length - 3), [
          'NETWORK,UDP,Myntra UDP',
          'NETWORK,TCP,Myntra',
          'MATCH,REJECT',
        ]);
      },
    );

    test('rejects UDP when selected node has no same-server UDP carrier', () {
      const yaml = '''
proxies:
  - {name: Lonely HTTP, type: http, server: lonely.example.com, port: 8080}
  - {name: Other HY2, type: hysteria2, server: other.example.com, port: 443, password: p}
''';

      final built = buildConcordPolicy(
        yaml,
        const ConcordPolicyOptions(
          mixedPort: 7890,
          selectedGroups: {concordLockdownGroup: 'Lonely HTTP'},
        ),
      );

      expect(built.initialUdpCarrier, isNull);
      expect(built.initialSelection[concordUdpCarrierGroup], 'REJECT');
    });

    test(
      'preserves pinned per-group rules and strips DIRECT/serverless escape paths',
      () {
        const yaml = '''
proxies:
  - {name: NodeA, type: http, server: a.example.com, port: 8080}
  - {name: NodeB, type: http, server: b.example.com, port: 8080}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA, NodeB]}
  - {name: Stream, type: select, proxies: [NodeB, DIRECT]}
  - {name: Auto, type: url-test, proxies: [NodeA, NodeB], url: http://cp.cloudflare.com, interval: 300}
rule-providers:
  used-set: {type: http, behavior: domain, url: https://example.com/used.yaml, path: ./used.yaml}
  unused-set: {type: http, behavior: domain, url: https://example.com/unused.yaml, path: ./unused.yaml}
rules:
  - DOMAIN-SUFFIX,stream.example.com,Stream
  - DOMAIN-SUFFIX,leak.example.com,DIRECT
  - DOMAIN-SUFFIX,blocked.example.com,REJECT
  - RULE-SET,used-set,Stream
  - GEOSITE,google,Stream
  - DOMAIN-SUFFIX,catchall.example.com,Main
  - MATCH,Main
''';

        final built = buildConcordPolicy(
          yaml,
          const ConcordPolicyOptions(mixedPort: 7890),
        );

        expect(built.pinnedRules, [
          'DOMAIN-SUFFIX,stream.example.com,Stream',
          'DOMAIN-SUFFIX,blocked.example.com,REJECT',
          'RULE-SET,used-set,Stream',
        ]);

        final groups = (built.config['proxy-groups'] as List)
            .cast<Map<String, dynamic>>();
        final stream = groups.firstWhere((g) => g['name'] == 'Stream');
        expect(stream['proxies'], ['NodeB']);
        expect(stream['empty-fallback'], 'REJECT');
        expect(stream['exclude-type'], contains('Direct'));

        final ruleProviders =
            built.config['rule-providers'] as Map<String, dynamic>;
        expect(ruleProviders.keys, ['used-set']);
        expect(
          (ruleProviders['used-set'] as Map)['proxy'],
          concordLockdownGroup,
        );
      },
    );

    test(
      'keeps rule-providers referenced inside compound rules and drops compound external GEOIP even with LAN',
      () {
        const yaml = '''
proxies:
  - {name: NodeA, type: http, server: a.example.com, port: 8080}
  - {name: NodeB, type: http, server: b.example.com, port: 8080}
proxy-groups:
  - {name: Main, type: select, proxies: [NodeA]}
  - {name: Stream, type: select, proxies: [NodeB]}
rule-providers:
  nested-set: {type: http, behavior: domain, url: https://example.com/nested.yaml, path: ./nested.yaml}
  unused-set: {type: http, behavior: domain, url: https://example.com/unused.yaml, path: ./unused.yaml}
rules:
  - AND,((RULE-SET,nested-set),(NETWORK,TCP)),Stream
  - AND,((GEOIP,LAN),(GEOIP,US)),Stream
  - AND,((GEOIP,LAN),(NETWORK,TCP)),Stream
  - MATCH,Main
''';

        final built = buildConcordPolicy(
          yaml,
          const ConcordPolicyOptions(mixedPort: 7890),
        );

        expect(built.pinnedRules, [
          'AND,((RULE-SET,nested-set),(NETWORK,TCP)),Stream',
          'AND,((GEOIP,LAN),(NETWORK,TCP)),Stream',
        ]);
        final ruleProviders =
            built.config['rule-providers'] as Map<String, dynamic>;
        expect(ruleProviders.keys, ['nested-set']);
      },
    );

    test(
      'preserves selected provider node across routing-mode rebuilds even when inline proxies exist',
      () {
        const yaml = '''
proxies:
  - {name: InlineA, type: http, server: a.example.com, port: 8080}
proxy-providers:
  sub:
    type: file
    path: ./sub.yaml
''';

        final built = buildConcordPolicy(
          yaml,
          const ConcordPolicyOptions(
            mixedPort: 7890,
            routingMode: ConcordRoutingMode.chinaDirect,
            selectedGroups: {concordLockdownGroup: 'ProviderNode1'},
          ),
        );

        expect(built.initialSelection[concordLockdownGroup], 'ProviderNode1');
      },
    );

    test(
      'does not force HTTP proxy-provider bootstrap through empty Myntra group',
      () {
        const yaml = '''
proxy-providers:
  remote-sub:
    type: http
    url: https://example.com/sub.yaml
    path: ./remote-sub.yaml
''';

        final built = buildConcordPolicy(
          yaml,
          const ConcordPolicyOptions(mixedPort: 7890),
        );

        final providers =
            built.config['proxy-providers'] as Map<String, dynamic>;
        expect(
          (providers['remote-sub'] as Map).containsKey('proxy'),
          isFalse,
        );
      },
    );

    test(
      'enables China-direct MRS and AS132203 rules without generic DIRECT catch-all',
      () {
        const yaml = '''
proxies:
  - {name: NodeA, type: http, server: a.example.com, port: 8080}
''';

        final built = buildConcordPolicy(
          yaml,
          const ConcordPolicyOptions(
            mixedPort: 7890,
            routingMode: ConcordRoutingMode.chinaDirect,
            cnDomainMrsPath: './geodata/cn_domain.mrs',
            cnIpMrsPath: './geodata/cn_ip.mrs',
          ),
        );

        final ruleProviders =
            built.config['rule-providers'] as Map<String, dynamic>;
        expect(
          ruleProviders.keys,
          containsAll([
            concordCnDomainProvider,
            concordCnIpProvider,
            concordAs132203Provider,
          ]),
        );

        final rules = (built.config['rules'] as List).cast<String>();
        final safeguardIdx = rules.indexOf(
          'PROCESS-NAME-WILDCARD,claude*,Safeguard',
        );
        final cnDomainIdx = rules.indexOf(
          'RULE-SET,$concordCnDomainProvider,DIRECT',
        );
        final cnIpIdx = rules.indexOf(
          'RULE-SET,$concordCnIpProvider,DIRECT,no-resolve',
        );
        final asIdx = rules.indexOf(
          'RULE-SET,$concordAs132203Provider,DIRECT,no-resolve',
        );
        final udpIdx = rules.indexOf('NETWORK,UDP,Myntra UDP');

        expect(cnDomainIdx, greaterThan(safeguardIdx));
        expect(cnIpIdx, greaterThan(cnDomainIdx));
        expect(asIdx, greaterThan(cnIpIdx));
        expect(udpIdx, greaterThan(asIdx));
        expect(rules, isNot(contains('MATCH,DIRECT')));
      },
    );

    test(
      'adapts Concord RPC groups, delays, and providers into Myntra models',
      () async {
        final proxiesData = concordGroupsToProxiesData(
          {
            'order': ['Myntra', 'Auto'],
            'groups': [
              {
                'name': 'Myntra',
                'type': 'select',
                'now': 'NodeA',
                'all': ['NodeA', 'Auto'],
                'test_url': 'http://www.gstatic.com/generate_204',
                'hidden': false,
                'icon': '',
              },
              {
                'name': 'Auto',
                'type': 'url-test',
                'now': 'NodeA',
                'all': ['NodeA'],
                'test_url': 'http://www.gstatic.com/generate_204',
                'hidden': false,
                'icon': '',
              },
            ],
            'nodes': [
              {'name': 'NodeA', 'type': 'hysteria2'},
            ],
          },
          statesResult: {
            'proxies': [
              {'name': 'NodeA', 'udp': true, 'alive': true},
            ],
          },
        );

        final groups = await buildGroups(
          ComputeGroupsState(
            proxiesData: proxiesData,
            sortType: ProxiesSortType.none,
            delayMap: const {},
            selectedMap: const {'Myntra': 'NodeA'},
            defaultTestUrl: 'http://www.gstatic.com/generate_204',
          ),
        );
        expect(groups.map((g) => g.name), ['Myntra', 'Auto']);
        expect(groups.first.type, GroupType.Selector);
        expect(groups.last.type, GroupType.URLTest);

        final delay = concordDelayToModel({
          'name': 'NodeA',
          'url': 'http://example.com',
          'value': 42,
        });
        expect(delay.value, 42);
        final failedDelay = concordDelayToModel({
          'name': 'NodeA',
          'url': 'http://example.com',
          'value': -2,
        });
        expect(failedDelay.value, -1);

        final providers = concordProviderListToModels({
          'providers': [
            {
              'name': 'sub1',
              'type': 'proxy',
              'vehicle_type': 'HTTP',
              'count': 5,
              'path': './sub1.yaml',
              'updated_at': 1700000000000,
            },
          ],
        });
        expect(providers, hasLength(1));
        expect(providers.single.name, 'sub1');
        expect(providers.single.type, 'Proxy');
        expect(providers.single.count, 5);
      },
    );
  });
}
