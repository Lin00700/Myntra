// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'l10n.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get rule => '规则';

  @override
  String get rules => '规则';

  @override
  String get global => '全局';

  @override
  String get direct => '直连';

  @override
  String get dashboard => '首页';

  @override
  String get proxies => '代理';

  @override
  String get profile => '配置';

  @override
  String get profiles => '订阅';

  @override
  String get tools => '设置';

  @override
  String get logs => '日志';

  @override
  String get resources => '资源';

  @override
  String get trafficUsage => '流量统计';

  @override
  String get networkSpeed => '网络速度';

  @override
  String get outboundMode => '出站模式';

  @override
  String get serviceStatus => '服务状态';

  @override
  String get serviceRestricted => '访问受限';

  @override
  String get serviceAvailable => '可用';

  @override
  String get serviceUnavailable => '不可用';

  @override
  String get serviceFailed => '检测失败';

  @override
  String get serviceDisallowedIsp => '不允许的 ISP';

  @override
  String get serviceBlocked => '已被封禁';

  @override
  String get serviceUnsupportedRegion => '地区不支持';

  @override
  String get serviceOriginalsOnly => '仅限自制内容';

  @override
  String get serviceComingSoon => '即将上线';

  @override
  String get servicePending => '待检测';

  @override
  String get serviceManage => '管理服务';

  @override
  String get serviceCheckAll => '全部检测';

  @override
  String get upload => '上传';

  @override
  String get download => '下载';

  @override
  String get usedTraffic => '已用流量';

  @override
  String get totalTraffic => '总流量';

  @override
  String get expireTime => '到期时间';

  @override
  String get nullProfileDesc => '添加一个配置文件后即可开始使用';

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get defaultText => '默认';

  @override
  String get more => '更多';

  @override
  String get other => '其他';

  @override
  String get about => '关于';

  @override
  String get en => '英语';

  @override
  String get es => '西班牙语';

  @override
  String get fr => '法语';

  @override
  String get ja => '日语';

  @override
  String get ko => '韩语';

  @override
  String get ru => '俄语';

  @override
  String get zhCN => '中文简体';

  @override
  String get theme => '主题';

  @override
  String get extend => '扩展';

  @override
  String get runtimeConfig => '运行时配置';

  @override
  String get allowLan => '局域网代理';

  @override
  String get tun => '虚拟网卡';

  @override
  String get tunDesc => '虚拟网卡仅在管理员模式生效。';

  @override
  String get minimizeOnExit => '退出时最小化';

  @override
  String get autoLaunch => '自启动';

  @override
  String get silentLaunch => '静默启动';

  @override
  String get autoRun => '自动运行';

  @override
  String get autoRunDesc => '自动运行会在打开应用时启动代理。';

  @override
  String get logcat => '日志捕获';

  @override
  String get logcatDesc => '关闭日志捕获会隐藏日志入口。';

  @override
  String get updateChannel => '更新渠道';

  @override
  String get updateChannelStable => '正式版';

  @override
  String get updateChannelPre => '预览版';

  @override
  String get checkCertificate => '校验 TLS 证书';

  @override
  String get checkCertificateDesc => '关闭证书校验后，订阅和备份可能遭中间人攻击。';

  @override
  String get accessControl => '访问控制';

  @override
  String get edit => '编辑';

  @override
  String get confirm => '确定';

  @override
  String get update => '更新';

  @override
  String get add => '添加';

  @override
  String get save => '保存';

  @override
  String get delete => '删除';

  @override
  String get seconds => '秒';

  @override
  String get qrcode => '二维码';

  @override
  String get qrcodeDesc => '扫描二维码获取配置文件';

  @override
  String get url => 'URL';

  @override
  String get link => '链接';

  @override
  String get file => '文件';

  @override
  String get name => '名称';

  @override
  String get profileNameNullValidationDesc => '请输入配置名称';

  @override
  String get rename => '重命名';

  @override
  String get profileUrlNullValidationDesc => '请输入配置URL';

  @override
  String get profileUrlInvalidValidationDesc => '请输入有效配置URL';

  @override
  String get autoUpdate => '自动更新';

  @override
  String get autoUpdateInterval => '自动更新间隔';

  @override
  String get profileAutoUpdateIntervalNullValidationDesc => '请输入自动更新间隔时间';

  @override
  String get profileAutoUpdateIntervalInvalidValidationDesc => '请输入有效间隔时间格式';

  @override
  String get themeMode => '主题模式';

  @override
  String get themeColor => '主题色彩';

  @override
  String get preview => '预览';

  @override
  String get auto => '自动';

  @override
  String get light => '浅色';

  @override
  String get dark => '深色';

  @override
  String get importFromLink => '从链接导入';

  @override
  String get sendFromPhone => '从手机发送';

  @override
  String get sendFromPhoneTip => '用手机相机扫描二维码，在打开的页面里粘贴链接。两台设备需要连在同一个网络。';

  @override
  String get sendFromPhoneNoNetwork => '这台设备没有连接局域网';

  @override
  String get sendFromPhonePermissionDenied =>
      '从手机接收链接需要「附近的设备」权限，Myntra 才能访问局域网。请在应用设置中开启。';

  @override
  String get sendFromPhonePageTitle => '把链接发送到 Myntra';

  @override
  String get sendFromPhonePageHint => '订阅链接或代理分享链接';

  @override
  String get send => '发送';

  @override
  String get sendFromPhonePageSent => '已发送，请在另一台设备上确认导入。';

  @override
  String get sendFromPhoneConfirmTitle => '导入手机发来的链接？';

  @override
  String get shareQrcodeTip => '在另一台设备上用 Myntra 扫码即可导入此配置。';

  @override
  String get qrcodeTooLongTip => '链接过长，无法生成二维码，请改用“复制链接”。';

  @override
  String get submit => '提交';

  @override
  String createProfileFromUrlTip(Object url) {
    return '是否要通过 $url 创建配置？';
  }

  @override
  String get create => '创建';

  @override
  String get pleaseUploadValidQrcode => '请上传有效的二维码';

  @override
  String get blacklistMode => '黑名单模式';

  @override
  String get whitelistMode => '白名单模式';

  @override
  String get selectAll => '全选';

  @override
  String get cancelSelectAll => '取消全选';

  @override
  String get appAccessControl => '应用访问控制';

  @override
  String get accessControlAllowDesc => '只允许选中应用进入VPN';

  @override
  String get accessControlNotAllowDesc => '选中应用将会被排除在VPN之外';

  @override
  String get accessControlDisabledDesc => '应用访问控制已关闭';

  @override
  String accessControlSelectedCount(num count) {
    return '已选 $count';
  }

  @override
  String get port => '端口';

  @override
  String get logLevel => '日志等级';

  @override
  String get show => '显示';

  @override
  String get exit => '退出';

  @override
  String get systemProxy => '系统代理';

  @override
  String get safeMode => '安全模式';

  @override
  String safeModeAppTitle(Object appName) {
    return '$appName（安全模式）';
  }

  @override
  String get project => '项目';

  @override
  String get core => '内核';

  @override
  String get tabAnimation => '选项卡动画';

  @override
  String get desc => '基于ClashMeta的多平台代理客户端，简单易用，开源无广告。';

  @override
  String get startVpn => '正在启动VPN…';

  @override
  String get stopVpn => '正在停止VPN…';

  @override
  String get localNetworkDeniedTip => '本地网络权限被拒绝：已改用 gvisor 栈，局域网无法访问。';

  @override
  String get compatible => '兼容模式';

  @override
  String get notSelectedTip => '当前代理组无法选中';

  @override
  String get changeProxyFailedTip => '切换代理失败，已恢复上一次的选择';

  @override
  String get databaseWriteFailedTip => '保存更改失败，已回滚';

  @override
  String get tip => '提示';

  @override
  String get account => '账号';

  @override
  String get backup => '备份';

  @override
  String get backupSuccess => '备份成功';

  @override
  String get noInfo => '暂无信息';

  @override
  String get pleaseBindWebDAV => '请绑定WebDAV';

  @override
  String get bind => '绑定';

  @override
  String get connectivity => '连通性：';

  @override
  String get webDAVConfiguration => 'WebDAV配置';

  @override
  String get address => '地址';

  @override
  String get addressTip => '请输入有效的WebDAV地址';

  @override
  String get password => '密码';

  @override
  String get authentication => '认证';

  @override
  String get authenticationSystemProxyDesc => '认证启用时，系统代理不生效。';

  @override
  String get checkUpdate => '检查更新';

  @override
  String get discoverNewVersion => '发现新版本';

  @override
  String get checkUpdateError => '当前应用已经是最新版了';

  @override
  String get goDownload => '前往下载';

  @override
  String get unknown => '未知';

  @override
  String get country => '区域';

  @override
  String get search => '搜索';

  @override
  String get allowBypass => '允许应用绕过VPN';

  @override
  String get externalController => '外部控制器';

  @override
  String get externalControllerDesc => '外部控制器监听 9090 端口。';

  @override
  String get externalControllerSecret => '外部控制器密钥';

  @override
  String get ipv6Desc => '开启 IPv6 后才会接收 IPv6 流量。';

  @override
  String get app => '应用';

  @override
  String get general => '常规';

  @override
  String get startupAndBackground => '启动与后台';

  @override
  String get logsAndDiagnostics => '日志与诊断';

  @override
  String get userAgent => '用户代理';

  @override
  String get unifiedDelay => '统一延迟';

  @override
  String get tcpConcurrent => 'TCP并发';

  @override
  String get geodataLoader => 'Geo低内存模式';

  @override
  String get requests => '请求';

  @override
  String get recentRequests => '最近请求';

  @override
  String get alwaysFindProcess => '始终查找进程';

  @override
  String get init => '初始化';

  @override
  String get infiniteTime => '长期有效';

  @override
  String get connections => '连接';

  @override
  String get liveConnections => '实时连接';

  @override
  String get speed => '速度';

  @override
  String get closeActiveConnections => '关闭全部活动连接';

  @override
  String closeActiveConnectionsTip(int count) {
    return '关闭全部 $count 条活动连接？正在使用它们的应用会自行重连，进行中的下载或通话可能中断。';
  }

  @override
  String get connectionsAll => '全部';

  @override
  String get connectionsActive => '活动';

  @override
  String get connectionsFailed => '失败';

  @override
  String get connectionsDecrypted => '已解密';

  @override
  String get connectionRuleGlobal => '全局模式';

  @override
  String get connectionRuleNone => '未经规则';

  @override
  String get failureRefused => '连接被拒绝';

  @override
  String get failureUnreachable => '不可达';

  @override
  String get failureDns => 'DNS 解析失败';

  @override
  String get dnsNoSuchDomain => '域名不存在';

  @override
  String get dnsServerFailure => '上游出错';

  @override
  String get dnsRefused => '上游拒绝了查询';

  @override
  String get dnsTimedOut => '查询超时';

  @override
  String get dnsBlockedByRule => '被规则拦截';

  @override
  String get failureHandshake => '握手失败';

  @override
  String get failureOther => '其他错误';

  @override
  String get connectionClosed => '已关闭';

  @override
  String get timeline => '时间线';

  @override
  String get connectionInfo => '信息';

  @override
  String get decryption => '解密';

  @override
  String connectionRuleIndex(Object number) {
    return '第 $number 条';
  }

  @override
  String get handshake => '握手';

  @override
  String get now => '现在';

  @override
  String get mitmCertificateRefused => '客户端拒绝了证书';

  @override
  String get connectionEndLocal => '本地关闭';

  @override
  String get connectionEndRemote => '对端关闭';

  @override
  String get connectionEndFinished => '已结束';

  @override
  String get connectionEndReset => '被重置';

  @override
  String get connectionEndCore => '被核心关闭';

  @override
  String get fakeIpMapping => 'fake-ip 映射';

  @override
  String get dnsFromHosts => '来自 hosts';

  @override
  String get condition => '条件';

  @override
  String get addCondition => '添加条件';

  @override
  String get conditionField => '字段';

  @override
  String get conditionContains => '包含';

  @override
  String get conditionEquals => '等于';

  @override
  String get conditionTip =>
      '同一字段的条件满足其一即可，不同字段的都要满足。搜索框里也能这样写：host:github.com -app:slack';

  @override
  String get conditionNotContains => '不包含';

  @override
  String get conditionNotEquals => '不等于';

  @override
  String get editCondition => '编辑条件';

  @override
  String conditionValuesIn(String field) {
    return '当前连接里的$field';
  }

  @override
  String conditionShows(String count) {
    return '将筛出 $count 条连接';
  }

  @override
  String get conditionRows => '同一行满足其一，各行都要满足';

  @override
  String get clearAll => '清除全部';

  @override
  String get conditionOr => '或';

  @override
  String get selectConnection => '选择一条连接';

  @override
  String get selectConnectionHint => '这里会显示它的时间线、HTTP 请求和连接信息';

  @override
  String get selectDnsQuery => '选择一次查询';

  @override
  String get selectDnsQueryHint => '这里会显示它的应答、上游，以及相关的连接';

  @override
  String get relatedConnections => '相关的连接';

  @override
  String get upstream => '上游';

  @override
  String get dnsQueryFields => '查询';

  @override
  String dnsQueryAskedBy(String initiator) {
    return '$initiator发起';
  }

  @override
  String get dnsConditionTip => '同一字段的条件满足其一即可，不同字段的都要满足。';

  @override
  String dnsConditionValuesIn(String field) {
    return '当前查询里的$field';
  }

  @override
  String dnsConditionShows(String count) {
    return '将筛出 $count 次查询';
  }

  @override
  String get connectionPath => '链路';

  @override
  String get processPath => '进程路径';

  @override
  String get proxyNode => '节点';

  @override
  String get closingTime => '关闭时间';

  @override
  String processUid(int uid) {
    return 'UID $uid';
  }

  @override
  String get onlyThisApp => '只看此应用';

  @override
  String get onlyThisDomain => '只看此域名';

  @override
  String get hideThisHost => '隐藏此主机';

  @override
  String get copySummary => '复制摘要';

  @override
  String get copyDomain => '复制域名';

  @override
  String get copyAnswers => '复制应答';

  @override
  String get viewHttp => '查看 HTTP';

  @override
  String get inbound => '入站';

  @override
  String get intranetIP => '内网 IP';

  @override
  String get view => '查看';

  @override
  String get cut => '剪切';

  @override
  String get copy => '复制';

  @override
  String get clipboardWriteFailed => '无法复制到剪贴板，所选内容可能过大';

  @override
  String get paste => '粘贴';

  @override
  String get testUrl => '测速链接';

  @override
  String get delayTestTimeout => '延迟测试超时';

  @override
  String get sync => '同步';

  @override
  String get exclude => '从最近任务中隐藏';

  @override
  String get compact => '紧凑';

  @override
  String get tab => '标签页';

  @override
  String get list => '列表';

  @override
  String get delay => '延迟';

  @override
  String get style => '风格';

  @override
  String get size => '尺寸';

  @override
  String get sort => '排序';

  @override
  String get columns => '列数';

  @override
  String get proxyGroup => '策略组';

  @override
  String get go => '前往';

  @override
  String get externalLink => '外部链接';

  @override
  String get autoCloseConnections => '自动关闭连接';

  @override
  String get onlyStatisticsProxy => '仅统计代理流量';

  @override
  String get showNotificationStopAction => '通知栏显示停止按钮';

  @override
  String get pureBlackMode => '纯黑模式';

  @override
  String get sidebar => '侧边栏';

  @override
  String get backgroundBlur => '背景模糊';

  @override
  String get liquidGlass => '液态玻璃';

  @override
  String get keepAliveIntervalDesc => 'TCP保持活动间隔';

  @override
  String get entries => '个条目';

  @override
  String get local => '本地';

  @override
  String get remote => '远程';

  @override
  String get mode => '模式';

  @override
  String get time => '时间';

  @override
  String get source => '来源';

  @override
  String get action => '操作';

  @override
  String get intelligentSelected => '智能选择';

  @override
  String get clipboardImport => '剪贴板导入';

  @override
  String get clipboardNoPackageNames => '剪贴板中没有有效的包名';

  @override
  String get clipboardExport => '导出剪贴板';

  @override
  String get layout => '布局';

  @override
  String get tight => '紧凑';

  @override
  String get standard => '标准';

  @override
  String get ultra => '极致';

  @override
  String get loose => '宽松';

  @override
  String get profilesSort => '配置排序';

  @override
  String get start => '启动';

  @override
  String get runTime => '运行时长';

  @override
  String get stop => '暂停';

  @override
  String get key => '键';

  @override
  String get value => '值';

  @override
  String get options => '选项';

  @override
  String get enabled => '已开启';

  @override
  String get disabled => '已关闭';

  @override
  String get loopback => 'UWP 回环解锁';

  @override
  String get providers => '外部资源';

  @override
  String get proxyProviders => '代理集';

  @override
  String get ruleProviders => '规则集';

  @override
  String get providerUrlTip => '仅支持远程资源';

  @override
  String get ruleSetEmptyTip => '规则集中没有可用的条目';

  @override
  String get ruleSetMixedTip => '规则集同时包含域名和 IP 段，无法判断类型';

  @override
  String get ruleSetInvalidTip => '无法读取该 mrs 文件';

  @override
  String get subscriptionInfo => '订阅信息';

  @override
  String get server => '服务器';

  @override
  String get ntpInterval => '同步间隔（分钟）';

  @override
  String get dialerProxy => '拨号代理';

  @override
  String get writeToSystem => '写入系统';

  @override
  String get writeToSystemDesc => '写入系统在 Android 上不生效。';

  @override
  String get sniffer => '域名嗅探';

  @override
  String get overrideDestination => '覆盖目标地址';

  @override
  String get forceDnsMapping => '强制DNS映射';

  @override
  String get parsePureIp => '解析纯IP';

  @override
  String get forceDomain => '强制嗅探域名';

  @override
  String get forceDomainDesc => '强制嗅探域名中的域名同样会被嗅探，其余已有域名的连接不嗅探。';

  @override
  String get skipDomain => '跳过域名';

  @override
  String get skipSrcAddress => '跳过来源地址';

  @override
  String get skipDstAddress => '跳过目标地址';

  @override
  String get sniffProtocols => '协议';

  @override
  String get ports => '端口';

  @override
  String get overrideEntries => '覆写项';

  @override
  String get addOverrideEntry => '添加覆写项';

  @override
  String get dnsOverrideDesc => '添加的项覆写 URL 和文件配置的 DNS。';

  @override
  String get settingEntries => '设置项';

  @override
  String get addSettingEntry => '添加设置项';

  @override
  String get profileSettingsDesc => '仅作用于当前配置，未添加的项使用默认值。';

  @override
  String get healthCheck => '健康检查';

  @override
  String get discardChanges => '是否放弃更改？';

  @override
  String get quickEdit => '快速编辑';

  @override
  String get status => '状态';

  @override
  String get statusDesc => '关闭 DNS 后将使用系统 DNS。';

  @override
  String get respectRules => '遵守规则';

  @override
  String get respectRulesDesc => '遵守规则需配置 Proxy Server Nameserver。';

  @override
  String get dnsMode => 'DNS模式';

  @override
  String get fakeipRange => 'Fake-IP范围';

  @override
  String get fakeipFilter => 'Fake-IP过滤';

  @override
  String get useHosts => '使用Hosts';

  @override
  String get useSystemHosts => '使用系统Hosts';

  @override
  String get fallbackFilter => 'Fallback过滤';

  @override
  String get domain => '域名';

  @override
  String get listenRoutingMark => '监听路由标记';

  @override
  String get listenRoutingMarkDesc => '监听路由标记仅在 Linux 生效。';

  @override
  String get ipv6Timeout => 'IPv6超时（毫秒）';

  @override
  String get cacheAlgorithm => '缓存算法';

  @override
  String get cacheMaxSize => '缓存大小';

  @override
  String get fakeipRange6 => 'Fake-IP范围（IPv6）';

  @override
  String get fakeipFilterMode => 'Fake-IP过滤模式';

  @override
  String get fakeipTtl => 'Fake-IP TTL';

  @override
  String get reset => '重置';

  @override
  String get actionView => '显示/隐藏';

  @override
  String get actionStart => '启动/停止';

  @override
  String get actionMode => '切换模式';

  @override
  String get actionProxy => '系统代理';

  @override
  String get actionTun => '虚拟网卡';

  @override
  String get actionRuleMode => '规则模式';

  @override
  String get actionGlobalMode => '全局模式';

  @override
  String get actionDirectMode => '直连模式';

  @override
  String get actionDelayTest => '测试全部延迟';

  @override
  String get actionUpdateProfiles => '更新全部配置';

  @override
  String get disclaimer => '免责声明';

  @override
  String get disclaimerDesc =>
      '在使用 Myntra（以下简称“本软件”）前，请仔细阅读并充分理解本声明。点击“同意”表示你已阅读并理解以下内容；如不想继续，可点击“退出”。';

  @override
  String get disclaimerSoftwareTitle => '软件性质';

  @override
  String get disclaimerSoftwareContent =>
      '本软件是基于 Clash.Meta（mihomo）内核的开源网络代理客户端，仅提供配置管理、规则分流与流量转发等本地工具功能。';

  @override
  String get disclaimerNoServiceStatement =>
      '本软件自身不提供任何代理服务器、节点、订阅、机场或网络接入服务，也不与任何此类服务的提供者存在合作、代理或担保关系。';

  @override
  String get disclaimerUsageTitle => '使用说明';

  @override
  String get disclaimerUsageContent =>
      '任何人基于本软件开展的商业活动，包括付费分发、捆绑销售或作为商业服务的组成部分，均与本软件的开发者无关，开发者不为其提供背书、支持或担保。\n\n你须自行遵守所在国家或地区的法律法规，因违法使用本软件产生的后果由你自行承担。';

  @override
  String get disclaimerResponsibilityTitle => '用户责任';

  @override
  String get disclaimerResponsibilityContent =>
      '你应自行确认使用本软件在你所在国家或地区是合法的，并对使用本软件的全部行为及其后果独立承担法律责任。\n\n你导入的订阅、节点与配置由你自行选择和判断，其来源是否合法、内容是否安全、服务是否稳定，均由你与相关提供者自行负责。';

  @override
  String get disclaimerThirdPartyTitle => '第三方内容';

  @override
  String get disclaimerThirdPartyContent =>
      '订阅链接、配置文件、规则集、脚本、外部资源及外部链接均由第三方提供，开发者无法也不会对其合法性、准确性、安全性和可用性进行审查或担保。\n\n因使用第三方内容导致的数据泄露、财产损失、账号封禁或其他任何损失，由你与第三方自行解决，开发者不承担任何责任。';

  @override
  String get disclaimerWarrantyTitle => '无担保声明';

  @override
  String get disclaimerWarrantyContent =>
      '本软件按“现状”和“可用”的原则提供，不附带任何明示或默示的担保，包括但不限于适销性、特定用途适用性、不侵权以及持续可用、无错误、无安全漏洞的担保。\n\n开发者不保证本软件能满足你的需求，也不保证本软件的运行不会中断或不会出现错误。';

  @override
  String get disclaimerLiabilityTitle => '责任限制';

  @override
  String get disclaimerLiabilityContent =>
      '在适用法律允许的最大范围内，开发者及所有贡献者均不对因使用或无法使用本软件而产生的任何直接、间接、偶然、特殊、惩罚性或后果性损害承担责任，包括但不限于数据丢失、设备损坏、网络异常、业务中断、利润损失或因此引起的任何法律纠纷，即使已被告知发生此类损害的可能性。';

  @override
  String get disclaimerPrivacyTitle => '数据收集与隐私';

  @override
  String get disclaimerPrivacyContent =>
      '本软件不会收集或上传你的订阅地址、节点信息、配置内容、访问的网站、连接记录、流量内容和日志，这些数据仅保存在你的设备本地，开发者无法获取。\n\n本软件只会在你使用相应功能时访问外部网络，例如更新订阅时访问你提供的订阅地址、检查更新时访问 GitHub。\n\n本软件在所有平台上均未集成任何数据统计或崩溃上报服务。';

  @override
  String get disclaimerLicenseTitle => '开源协议';

  @override
  String get disclaimerLicenseContent =>
      '本软件以 GPL-3.0 协议开源，你可以依该协议运行、研究、修改和分发本软件；分发本软件或其修改版本时，须同样以 GPL-3.0 协议提供源代码并保留原有的版权声明。\n\n本软件包含的第三方组件（包括 Clash.Meta 内核）分别遵循其各自的开源协议。基于本软件修改或分发的版本所产生的任何问题，与原作者无关。';

  @override
  String get disclaimerChangesTitle => '声明变更';

  @override
  String get disclaimerChangesContent => '本声明可能随版本更新而修订，以每个版本附带的内容为准。';

  @override
  String get disclaimerAcceptTitle => '与开源协议的关系';

  @override
  String get disclaimerAcceptContent =>
      '本声明是对软件性质、风险与责任的说明，不是 GPL-3.0 之外的附加条款，也不限制该协议授予你的运行、复制、修改和分发等任何权利；两者不一致时，以 GPL-3.0 为准。';

  @override
  String get disclaimerRestateTitle => '复述声明';

  @override
  String get disclaimerRestateTip => '为确认你已知悉，请在下方输入框中完整复述以下声明：';

  @override
  String get disclaimerRestateHint => '在此输入上述声明';

  @override
  String get disclaimerRestateMismatch => '与声明内容不一致';

  @override
  String get disclaimerAcknowledgeTitle => '确认声明';

  @override
  String get disclaimerAcknowledgeTip => '为确认你已知悉，请阅读以下声明并勾选下方选项：';

  @override
  String get disclaimerAcknowledgeLabel => '我已阅读并理解此声明';

  @override
  String get agree => '同意';

  @override
  String get hotkeyManagement => '快捷键管理';

  @override
  String get hotkeyDesc => '全局快捷键在窗口隐藏时依然生效，点击操作即可录制组合键。';

  @override
  String get hotkeyNotSet => '未设置';

  @override
  String get pressKeyboard => '请按下组合键';

  @override
  String hotkeyNeedsModifier(Object modifiers) {
    return '至少包含 $modifiers 中的一个';
  }

  @override
  String hotkeyConflictWith(Object action) {
    return '已被“$action”使用，保存后将移到这里';
  }

  @override
  String get hotkeyUnavailable => '未能注册，可能已被其他应用占用';

  @override
  String get remove => '移除';

  @override
  String get noNetwork => '无网络';

  @override
  String get exportLogs => '导出日志';

  @override
  String get exportDiagnostics => '导出诊断信息';

  @override
  String get exportDiagnosticsDesc => '日志和运行状态，用于反馈问题；不含订阅链接、IP 和密码，含访问过的域名';

  @override
  String get exportSuccess => '导出成功';

  @override
  String get iconStyle => '图标样式';

  @override
  String get iconStyleFilled => '色块';

  @override
  String get iconStylePlain => '纯图标';

  @override
  String get iconStyleHidden => '隐藏';

  @override
  String get filter => '筛选';

  @override
  String get hideTimeoutProxies => '隐藏超时代理';

  @override
  String get stackMode => '栈模式';

  @override
  String get network => '网络';

  @override
  String get bypassDomain => '排除域名';

  @override
  String get pacMode => 'PAC 模式';

  @override
  String get pacScript => 'PAC 脚本';

  @override
  String get bypassDomainDesc => '排除域名仅在系统代理启用时生效。';

  @override
  String get bypassLocalWindowsOnly => '仅 Windows：不带点的内网主机名';

  @override
  String get resetTip => '确定要重置吗？';

  @override
  String get icon => '图标';

  @override
  String get noData => '暂无数据';

  @override
  String get fontFamily => '字体';

  @override
  String get installedFonts => '已安装字体';

  @override
  String get toggle => '切换';

  @override
  String get system => '系统';

  @override
  String get routeAddress => '路由地址';

  @override
  String get interfaceNameMode => '出站网卡';

  @override
  String get interfaceNameModeClear => '清空';

  @override
  String get interfaceNameModeFollow => '跟随配置';

  @override
  String get interfaceNameModeCustom => '自定义';

  @override
  String get interfaceName => '网卡名称';

  @override
  String get copyEnvVar => '复制环境变量';

  @override
  String get memoryInfo => '内存信息';

  @override
  String get total => '总计';

  @override
  String get releaseMemory => '释放内存';

  @override
  String get memoryCoreHeapInuse => '堆内存使用中';

  @override
  String get memoryCoreHeapIdle => '堆内存空闲';

  @override
  String get memoryCoreStack => '协程栈';

  @override
  String get memoryCoreRuntime => '运行时开销';

  @override
  String get memoryCoreNotRunning => '内核未运行';

  @override
  String get memoryAppResident => '常驻内存';

  @override
  String get memoryAppShared => '应用及共享';

  @override
  String get memoryEstimateDesc => '基于进程常驻内存估算，可能与系统显示的数值不同。';

  @override
  String get memoryEstimateSharedDesc =>
      '内核与应用运行在同一进程，内核部分按运行时统计估算，其余计入应用及共享内存。';

  @override
  String get memoryReleased => '内存已释放';

  @override
  String memoryReleasedSize(Object size) {
    return '已释放 $size';
  }

  @override
  String get releaseMemoryFailed => '释放内存失败';

  @override
  String get dialog => '对话框';

  @override
  String get cancel => '取消';

  @override
  String get fileIsUpdate => '文件有修改，是否保存修改';

  @override
  String get profileHasUpdate => '配置文件已经修改，是否关闭自动更新？';

  @override
  String get hasCacheChange => '是否缓存修改';

  @override
  String get copySuccess => '复制成功';

  @override
  String get copyLink => '复制链接';

  @override
  String get exportFile => '导出文件';

  @override
  String get cacheCorrupt => '缓存已损坏，是否清空？';

  @override
  String get detectionTip => '依赖第三方api，仅供参考';

  @override
  String get listen => '监听';

  @override
  String get undo => '撤销';

  @override
  String get redo => '重做';

  @override
  String get lineWrap => '自动换行';

  @override
  String get none => '无';

  @override
  String get advancedConfig => '进阶配置';

  @override
  String get addRule => '添加规则';

  @override
  String get content => '内容';

  @override
  String get ruleTarget => '规则目标';

  @override
  String get exitDefault => '默认';

  @override
  String get customExit => '自定义出口';

  @override
  String get inputExitName => '输入出口名称';

  @override
  String get scriptFailed => '脚本运行失败';

  @override
  String get sourceIp => '源IP';

  @override
  String get noResolve => '不解析IP';

  @override
  String get saveChanges => '是否保存更改？';

  @override
  String get applyNow => '立即应用';

  @override
  String get applied => '已应用';

  @override
  String get cannotSave => '无法保存';

  @override
  String get navigationBarStyle => '底栏';

  @override
  String get floating => '悬浮';

  @override
  String get docked => '固定';

  @override
  String get slide => '滑动';

  @override
  String get fade => '淡入';

  @override
  String get pureBlack => '纯黑';

  @override
  String get customColor => '自定义颜色';

  @override
  String get colorStyle => '配色风格';

  @override
  String get grid => '网格';

  @override
  String get spectrum => '光谱';

  @override
  String get sliders => '滑块';

  @override
  String get hue => '色相';

  @override
  String get saturation => '饱和度';

  @override
  String get brightness => '亮度';

  @override
  String get hex => '十六进制';

  @override
  String get monochromeScheme => '单色';

  @override
  String get vividStyle => '鲜明';

  @override
  String get tintedStyle => '氛围';

  @override
  String get softStyle => '柔和';

  @override
  String get developerMode => '开发者模式';

  @override
  String get developerModeEnableTip => '开发者模式已启用。';

  @override
  String get messageTest => '消息测试';

  @override
  String get messageTestTip => '这是一条消息。';

  @override
  String get crashTest => '崩溃测试';

  @override
  String get crashDetected => '检测到崩溃';

  @override
  String crashDetectedTip(Object name) {
    return '应用连续两次未能完成启动。为打断崩溃循环，已取消选中配置 $name，并跳过本次自动配置，你可以随时重新选中它。';
  }

  @override
  String get launchInterrupted => '启动未完成';

  @override
  String get launchInterruptedTip => '应用上次在启动过程中意外退出。已跳过本次自动配置，你可以手动启动重试。';

  @override
  String get clearData => '清除数据';

  @override
  String get textScale => '文本缩放';

  @override
  String get textScalePreview => '应用内的文字将以这个大小显示';

  @override
  String get followSystem => '跟随系统';

  @override
  String get internet => '互联网';

  @override
  String get systemApp => '系统应用';

  @override
  String get noNetworkApp => '无网络应用';

  @override
  String get restoreStrategy => '恢复策略';

  @override
  String get restoreStrategyOverride => '覆盖';

  @override
  String get restoreStrategyCompatible => '兼容';

  @override
  String get logsTest => '日志测试';

  @override
  String emptyTip(Object label) {
    return '$label不能为空';
  }

  @override
  String urlTip(Object label) {
    return '$label必须为URL';
  }

  @override
  String get invalidLinkTip => '不是有效的订阅链接或代理分享链接';

  @override
  String numberTip(Object label) {
    return '$label必须为数字';
  }

  @override
  String numberRangeTip(Object label, Object min, Object max) {
    return '$label必须在 $min 到 $max 之间';
  }

  @override
  String get interval => '间隔';

  @override
  String existsTip(Object label) {
    return '$label当前已存在';
  }

  @override
  String maxLengthTip(Object label, Object max) {
    return '$label最多$max个字符';
  }

  @override
  String get singleImport => '单条导入';

  @override
  String get batchImport => '批量导入';

  @override
  String get batchUrlInputTip => '每行一个URL';

  @override
  String get batchLinkInputTip => '每行一个链接';

  @override
  String batchPreviewTip(Object count, Object skipped) {
    return '将添加 $count 项，跳过 $skipped 项已存在';
  }

  @override
  String lineIssueTip(Object line, Object message) {
    return '第 $line 行：$message';
  }

  @override
  String singleValueTip(Object label) {
    return '$label只能是一项';
  }

  @override
  String deleteTip(Object label) {
    return '确定删除当前$label吗？';
  }

  @override
  String deleteMultipTip(Object label) {
    return '确定删除选中的$label吗？';
  }

  @override
  String nullTip(Object label) {
    return '暂无$label';
  }

  @override
  String get script => '脚本';

  @override
  String get color => '颜色';

  @override
  String get unnamed => '未命名';

  @override
  String get pleaseEnterScriptName => '请输入脚本名称';

  @override
  String get mixedPort => '混合端口';

  @override
  String get socksPort => 'Socks端口';

  @override
  String get redirPort => 'Redir端口';

  @override
  String get tproxyPort => 'Tproxy端口';

  @override
  String portTip(Object label) {
    return '$label 必须在 1024 到 49151 之间';
  }

  @override
  String get portConflictTip => '请输入不同的端口';

  @override
  String get import => '导入';

  @override
  String get importFile => '通过文件导入';

  @override
  String get importUrl => '通过URL导入';

  @override
  String get startFromScratch => '从零开始';

  @override
  String details(Object label) {
    return '$label详情';
  }

  @override
  String get creationTime => '创建时间';

  @override
  String get process => '进程';

  @override
  String get host => '主机';

  @override
  String get destination => '目标地址';

  @override
  String get destinationIPASN => '目标IP ASN';

  @override
  String get specialProxy => '特殊代理';

  @override
  String get specialRules => '特殊规则';

  @override
  String get remoteDestination => '远程目标';

  @override
  String get networkType => '网络类型';

  @override
  String get proxyChains => '代理链';

  @override
  String get log => '日志';

  @override
  String get connection => '连接';

  @override
  String get request => '请求';

  @override
  String get connected => '已连接';

  @override
  String get disconnected => '已断开';

  @override
  String get connecting => '连接中…';

  @override
  String get restartCoreTip => '您确定要重启核心吗？';

  @override
  String get forceRestartCoreTip => '您确定要强制重启核心吗？';

  @override
  String get dnsHijacking => 'DNS劫持';

  @override
  String get coreStatus => '核心状态';

  @override
  String get appendSystemDns => '追加系统DNS';

  @override
  String get editRule => '编辑规则';

  @override
  String get addedRules => '附加规则';

  @override
  String get addedRulesAfterScript => '在脚本之后插入，排在配置规则前面';

  @override
  String get controlGlobalAddedRules => '控制全局附加规则';

  @override
  String get quickActions => '快捷操作';

  @override
  String get rulePresetBlockQuic => '屏蔽 QUIC';

  @override
  String get rulePresetBlockStun => '屏蔽 STUN';

  @override
  String get rulePresetBlockDot => '屏蔽 DNS over TLS';

  @override
  String get rulePresetBlockLoopback => '防止代理回环';

  @override
  String get rulePresetSystemServicesDirect => 'Apple 与 Microsoft 直连';

  @override
  String get rulePresetBittorrentDirect => 'BT 下载直连';

  @override
  String get rulePresetLanDirect => '局域网直连';

  @override
  String get extendScript => '扩展脚本';

  @override
  String get goToConfigureScript => '前往配置脚本';

  @override
  String get goToConfigureAddedRules => '前往配置附加规则';

  @override
  String get editGlobalRules => '编辑全局规则';

  @override
  String get confirmForceCrashCore => '确定要强制崩溃核心？';

  @override
  String get confirmClearAllData => '确定要清除所有数据？';

  @override
  String get loading => '加载中…';

  @override
  String yearsAgo(num count) {
    return '$count 年前';
  }

  @override
  String monthsAgo(num count) {
    return '$count 个月前';
  }

  @override
  String daysAgo(num count) {
    return '$count 天前';
  }

  @override
  String hoursAgo(num count) {
    return '$count 小时前';
  }

  @override
  String minutesAgo(num count) {
    return '$count 分钟前';
  }

  @override
  String get justNow => '刚刚';

  @override
  String yearsAgoShort(num count) {
    return '$count 年前';
  }

  @override
  String monthsAgoShort(num count) {
    return '$count 个月前';
  }

  @override
  String daysAgoShort(num count) {
    return '$count 天前';
  }

  @override
  String hoursAgoShort(num count) {
    return '$count 小时前';
  }

  @override
  String minutesAgoShort(num count) {
    return '$count 分钟前';
  }

  @override
  String get noLongerRemind => '不再提示';

  @override
  String get turnOn => '开启';

  @override
  String get turnOff => '关闭';

  @override
  String get vpnConfigChangeDetected => 'VPN 相关配置已改动，点击重启';

  @override
  String get restart => '重启';

  @override
  String get speedStatistics => '网速统计';

  @override
  String get resetPageChangesTip => '当前页面存在更改，确定重置吗？';

  @override
  String get customProfile => '自定义';

  @override
  String get customResources => '自定义';

  @override
  String get unknownNetworkError => '未知网络错误';

  @override
  String get backupFromNewerVersion => '该备份来自更高版本的应用，请先更新应用再恢复';

  @override
  String get networkTimeoutError => '请求超时，请检查网络或代理后重试';

  @override
  String get networkHostLookupError => '无法解析服务器地址，请确认链接正确且 DNS 可用';

  @override
  String get monochromeIcon => '单色图标';

  @override
  String get networkConnectionError => '无法连接到服务器，请检查网络连接或代理设置';

  @override
  String get networkTlsError => '安全连接失败，服务器证书可能无效，或连接被拦截';

  @override
  String get networkCancelledError => '请求已取消';

  @override
  String networkAccessDeniedError(Object code) {
    return '服务器拒绝访问（HTTP $code），链接可能已过期或凭据有误';
  }

  @override
  String networkNotFoundError(Object code) {
    return '该地址下没有内容（HTTP $code），请确认链接是否正确';
  }

  @override
  String get networkRateLimitedError => '请求过于频繁（HTTP 429），请稍后再试';

  @override
  String networkServerError(Object code) {
    return '服务器出现问题（HTTP $code），请稍后再试';
  }

  @override
  String networkBadResponseError(Object code) {
    return '服务器拒绝了请求（HTTP $code）';
  }

  @override
  String networkRequestFailed(Object detail) {
    return '网络请求失败：$detail';
  }

  @override
  String get invalidBackupFile => '无效备份文件';

  @override
  String get pruneCache => '修剪缓存';

  @override
  String get backupAndRestore => '备份与恢复';

  @override
  String get restore => '恢复';

  @override
  String get restoreSuccess => '恢复成功';

  @override
  String get restoreOnlyConfig => '仅恢复配置文件';

  @override
  String get restoreAllData => '恢复所有数据';

  @override
  String get restoreOnlyServers => '仅恢复服务器';

  @override
  String get restoreNoServers => '这个备份里没有服务器';

  @override
  String get backupPanelPairings => '包含服务器配对';

  @override
  String get backupPanelPairingsDesc =>
      '备份里总会有服务器列表。打开后，连接服务器用的令牌和密钥也会用备份密码加密后放进备份，恢复后不用重新配对。';

  @override
  String get backupPassword => '备份密码';

  @override
  String get backupPasswordRepeat => '再输一次';

  @override
  String get backupPasswordRule => '至少 8 个字符';

  @override
  String get backupPasswordShort => '备份密码至少需要 8 个字符';

  @override
  String get backupPasswordMismatch => '两次输入的密码不一样';

  @override
  String get backupPasswordNote => 'Myntra 不会保存这个密码。忘了它，备份里的服务器配对就打不开了。';

  @override
  String get backupPasswordWrong => '备份密码不对';

  @override
  String get restorePanelPairingsDesc =>
      '这份备份里的服务器配对用密码加密了。输入备份密码来恢复它们；跳过的话只恢复服务器列表，之后这些服务器需要重新配对。';

  @override
  String get restorePanelPairingsSkip => '跳过';

  @override
  String get addProfile => '添加配置';

  @override
  String get delayTest => '延迟测试';

  @override
  String get proxyGroupEmpty => '策略组为空';

  @override
  String get confirmExitWindow => '确定要退出当前窗口吗？';

  @override
  String get optional => '可选';

  @override
  String get maxFailedTimes => '最大失败次数';

  @override
  String get testInterval => '测试间隔';

  @override
  String get excludeFilter => '排除筛选';

  @override
  String get expectedStatus => '预期状态';

  @override
  String get strategy => '策略';

  @override
  String get tolerance => '容差';

  @override
  String get inputProxyGroupName => '输入策略组名称';

  @override
  String get helperCorruptTip => 'Helper 服务不可用，无法启用 TUN 模式，请重新安装 Myntra。';

  @override
  String get tunAuthorizationFailed => 'Myntra 核心没拿到管理员权限，断网保护没有生效，点击重新授权。';

  @override
  String get sudoPasswordTitle => '输入 sudo 密码';

  @override
  String coreBlockedByPolicyTip(Object code) {
    return 'Windows 拒绝运行 MyntraCore.exe（错误 $code）。智能应用控制、AppLocker 等应用控制策略会拦截未签名程序，请在该策略中放行 Myntra 或关闭策略后重试。';
  }

  @override
  String get coreBlockedBySmartAppControlTip =>
      'Windows 智能应用控制拦截了未签名的 MyntraCore.exe。请打开 Windows 安全中心 → 应用和浏览器控制 → 智能应用控制设置，选择「关闭」后重新启动 Myntra。智能应用控制关闭后无法再开启，除非重装 Windows。';

  @override
  String get hideFromList => '从列表中隐藏';

  @override
  String get testWhenUsed => '使用时测试';

  @override
  String get disableUDP => '禁用UDP';

  @override
  String get confirmDeleteProxyGroup => '确定要删除当前策略组吗？';

  @override
  String get ruleEmpty => '规则为空';

  @override
  String get inputRuleContent => '输入规则内容';

  @override
  String get ruleSet => '规则集';

  @override
  String get selectRuleSet => '请选择规则集';

  @override
  String get splitStrategy => '分流策略';

  @override
  String get selectSplitStrategy => '请选择分流策略';

  @override
  String get noResolveHostname => '不解析主机名';

  @override
  String get matchSourceIp => '匹配来源IP';

  @override
  String get basicInfo => '基础信息';

  @override
  String get additionalParameters => '附加参数';

  @override
  String get proxyType => '代理类型';

  @override
  String get basicStrategy => '基础策略';

  @override
  String get editProxy => '编辑代理';

  @override
  String get addNodes => '添加节点';

  @override
  String get addProxyGroup => '添加策略组';

  @override
  String get editProxyGroup => '编辑策略组';

  @override
  String get iconUrl => '图标链接';

  @override
  String get iconRecords => '图标记录';

  @override
  String get custom => '自定义';

  @override
  String get ruleActionDomainDesc => '匹配完整域名';

  @override
  String get ruleActionDomainSuffixDesc => '匹配域名后缀';

  @override
  String get ruleActionDomainKeywordDesc => '匹配域名关键字';

  @override
  String get ruleActionDomainRegexDesc => '使用域名正则表达式匹配';

  @override
  String get ruleActionDomainWildcardDesc => '通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionGeositeDesc => '匹配 Geosite 内的域名';

  @override
  String get ruleActionIpCidrDesc => '匹配 IP 地址范围';

  @override
  String get ruleActionIpCidr6Desc => '匹配 IP 地址范围，IP-CIDR6 只是一个别名';

  @override
  String get ruleActionIpSuffixDesc => '匹配 IP 后缀范围';

  @override
  String get ruleActionIpAsnDesc => '匹配 IP 所属 ASN';

  @override
  String get ruleActionGeoipDesc => '匹配 IP 所属国家代码';

  @override
  String get ruleActionSrcGeoipDesc => '匹配来源 IP 所属国家代码';

  @override
  String get ruleActionSrcIpAsnDesc => '匹配来源 IP 所属 ASN';

  @override
  String get ruleActionSrcIpCidrDesc => '匹配来源 IP 地址范围';

  @override
  String get ruleActionSrcIpSuffixDesc => '匹配来源 IP 后缀范围';

  @override
  String get ruleActionDstPortDesc => '匹配请求目标端口范围';

  @override
  String get ruleActionSrcPortDesc => '匹配请求来源端口范围';

  @override
  String get ruleActionInPortDesc => '匹配入站端口';

  @override
  String get ruleActionInTypeDesc => '匹配入站类型';

  @override
  String get ruleActionInUserDesc => '匹配入站用户名，支持使用 / 分隔多个用户名';

  @override
  String get ruleActionInNameDesc => '匹配入站名称';

  @override
  String get ruleActionRematchNameDesc => '匹配重匹配名称，多个名称用/分隔';

  @override
  String get ruleActionProcessPathDesc => '使用完整进程路径匹配';

  @override
  String get ruleActionProcessPathRegexDesc => '使用进程路径正则表达式匹配';

  @override
  String get ruleActionProcessPathWildcardDesc => '使用进程路径通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionProcessNameDesc => '使用进程匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionProcessNameRegexDesc => '使用进程名称正则表达式匹配，在Android平台可以匹配包名';

  @override
  String get ruleActionProcessNameWildcardDesc => '使用进程名称通配符匹配，仅支持*和?通配符';

  @override
  String get ruleActionUidDesc => '匹配 Linux USER ID';

  @override
  String get ruleActionNetworkDesc => '匹配TCP或者UDP';

  @override
  String get ruleActionDscpDesc => '匹配DSCP标记（仅限 tproxy udp 入站）';

  @override
  String get ruleActionRuleSetDesc => '引用规则集合，需配置rule-providers';

  @override
  String get ruleActionAndDesc => '逻辑规则 AND';

  @override
  String get ruleActionOrDesc => '逻辑规则 OR';

  @override
  String get ruleActionNotDesc => '逻辑规则 NOT';

  @override
  String get ruleActionSubRuleDesc => '匹配至子规则，需要注意括号的使用';

  @override
  String get ruleActionMatchDesc => '匹配所有请求，无需条件';

  @override
  String get contentNotEmpty => '内容不能为空';

  @override
  String get splitStrategyNotEmpty => '分流策略不能为空';

  @override
  String get timeout => '超时';

  @override
  String get delayFailed => '失败';

  @override
  String invalidSubRule(Object subRule) {
    return '$subRule 是一个无效的SUB_RULE';
  }

  @override
  String invalidPolicy(Object target) {
    return '$target 是一个无效的策略';
  }

  @override
  String invalidProxyProvider(Object providerName) {
    return '$providerName 是一个无效的代理集';
  }

  @override
  String invalidRuleSet(Object ruleSet) {
    return '$ruleSet 不是有效的规则集';
  }

  @override
  String get invalidNetworkContent => '仅支持 tcp 或 udp';

  @override
  String get invalidRangeContent => '请输入数字或范围，如 80 或 8000-9000，多个用 / 分隔';

  @override
  String get invalidDscpContent => 'DSCP 标记不能超过 63';

  @override
  String get invalidCidrContent => '请输入 CIDR 格式的 IP 段，如 192.168.0.0/16';

  @override
  String get invalidPortRangeContent => '请输入端口或范围，如 443 或 8000-9000';

  @override
  String get invalidHostContent => '请输入域名或 IP 地址';

  @override
  String get invalidListenContent => '请输入地址和端口，如 0.0.0.0:1053';

  @override
  String invalidProxy(Object proxyName) {
    return '$proxyName 是一个无效的代理';
  }

  @override
  String get locationPermissionRequired => '需要位置权限';

  @override
  String locationPermissionGuide(Object appName) {
    return '1. 打开 系统设置 > 隐私与安全性\n2. 选择 定位服务\n3. 在右侧列表中找到并勾选 $appName\n\n完成设置后，返回应用即可正常使用。感谢您的配合。';
  }

  @override
  String get prerequisites => '前置条件';

  @override
  String get ignoreBatteryOptimization => '忽略电池优化';

  @override
  String get locationPermission => '位置权限';

  @override
  String get locationPermissionDesc =>
      '根据系统要求，获取Wi-Fi名称需要您授予位置权限。Android 上请选择“始终允许”，否则应用在后台时无法获取 Wi-Fi 名称。';

  @override
  String get excludeSsids => '排除SSIDs';

  @override
  String get excludeSsidsDesc => '连接到被排除 SSID 的 Wi-Fi 时，将会自动切换应用运行状态。';

  @override
  String get ssidsEmpty => 'SSIDs为空';

  @override
  String get onDemand => '按需运行';

  @override
  String get locationPermissionDeniedMessage =>
      '位置权限已被拒绝，无法获取当前 Wi-Fi 名称。请前往系统设置手动开启位置权限。';

  @override
  String get addSsid => '添加SSID';

  @override
  String get editSsid => '编辑SSID';

  @override
  String get authorized => '已授权';

  @override
  String get tapToAuthorize => '点击授权';

  @override
  String get suspended => '挂起中…';

  @override
  String get minutes => '分钟';

  @override
  String secondsCount(num count) {
    return '$count 秒';
  }

  @override
  String proxiesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label 个代理',
    );
    return '$_temp0';
  }

  @override
  String rulesCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label 条规则',
    );
    return '$_temp0';
  }

  @override
  String proxyGroupsCount(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$label 个策略组',
    );
    return '$_temp0';
  }

  @override
  String get changelogBreaking => '重大变更';

  @override
  String get changelogFeatures => '新功能';

  @override
  String get changelogFixes => '问题修复';

  @override
  String get changelogPerformance => '性能优化';

  @override
  String get changelogReverts => '已回滚';

  @override
  String get close => '关闭';

  @override
  String get back => '返回';

  @override
  String get minimize => '最小化';

  @override
  String get maximize => '最大化';

  @override
  String get unmaximize => '向下还原';

  @override
  String get pinWindow => '窗口置顶';

  @override
  String get unpinWindow => '取消置顶';

  @override
  String get exitFullScreen => '退出全屏';

  @override
  String get torch => '手电筒';

  @override
  String get pickFromAlbum => '从相册选择';

  @override
  String get scrollToSelected => '滚动到已选';

  @override
  String get showMore => '展开';

  @override
  String get showLess => '收起';

  @override
  String get previousMatch => '上一个匹配';

  @override
  String get nextMatch => '下一个匹配';

  @override
  String get clearSearch => '清除搜索';

  @override
  String get noSearchResults => '没有匹配的结果';

  @override
  String get noActiveConnections => '暂无活动连接';

  @override
  String get noFailedConnections => '暂无失败的连接';

  @override
  String get noFailedDnsQueries => '暂无失败的DNS查询';

  @override
  String get noCachedDnsQueries => '暂无命中缓存的DNS查询';

  @override
  String get noFailedHttpRequests => '暂无失败的 HTTP 请求';

  @override
  String get noRewrittenHttpRequests => '暂无改写过的 HTTP 请求';

  @override
  String get showPassword => '显示密码';

  @override
  String get hidePassword => '隐藏密码';

  @override
  String get authorize => '授权';

  @override
  String get installedAppsPermissionRequired => '需要读取应用列表权限';

  @override
  String get installedAppsPermissionDesc =>
      '当前系统在授权前不会提供已安装的应用列表，授权后即可配置分应用代理。';

  @override
  String get installedAppsPermissionDeniedMessage =>
      '读取应用列表权限已被拒绝，无法获取已安装的应用。请前往系统设置手动开启。';

  @override
  String get outboundIp => '出站 IP';

  @override
  String get ipAddress => 'IP 地址';

  @override
  String get ipQualityLevel => '等级';

  @override
  String get ipQualityGood => '优';

  @override
  String get ipQualityNormal => '普通';

  @override
  String get ipQualityRisky => '风险';

  @override
  String get ipType => '类型';

  @override
  String get ipTypeResidential => '住宅';

  @override
  String get ipTypeMobile => '移动网络';

  @override
  String get ipTypeBusiness => '商业';

  @override
  String get ipTypeHosting => '机房';

  @override
  String get ipFlags => '命中标记';

  @override
  String get ipFlagProxy => '代理';

  @override
  String get ipFlagVpn => 'VPN';

  @override
  String get ipFlagTor => 'Tor';

  @override
  String get ipFlagAbuser => '滥用记录';

  @override
  String get ipOrganization => '组织';

  @override
  String get ipAsn => 'ASN';

  @override
  String get ipQualitySource => '采用来源';

  @override
  String get ipQualitySources => '各来源';

  @override
  String get ipQualityFailed => '类型查询失败';

  @override
  String get ipQualityRetry => '重新查询';

  @override
  String get ipSourceNoType => '无法判定类型';

  @override
  String get ipSourceRateLimited => '限流';

  @override
  String get ipSourceIpMismatch => '出站 IP 不一致';

  @override
  String get hideIp => '隐藏 IP';

  @override
  String get unsupportedByConcordCore => 'Concord 核心不支持';

  @override
  String get editorUnavailable => '编辑器不可用';

  @override
  String get replace => '替换';

  @override
  String get replaceAll => '全部替换';

  @override
  String get cameraPermissionRequired => '需要相机权限';

  @override
  String get cameraPermissionDesc => '请在系统设置中允许访问相机以扫描二维码，或从相册选择二维码图片。';

  @override
  String get cameraUnavailable => '相机不可用';

  @override
  String get retry => '重试';

  @override
  String get invalidProfileQrcode => '该二维码不包含配置文件链接';

  @override
  String get dnsQueries => 'DNS查询';

  @override
  String get recordType => '记录类型';

  @override
  String get answers => '应答';

  @override
  String get responseCode => '响应码';

  @override
  String get error => '错误';

  @override
  String get initiator => '发起方';

  @override
  String get cache => '缓存';

  @override
  String get yes => '是';

  @override
  String get no => '否';

  @override
  String get nonTextProviderFile => '该外部资源不是文本文件';

  @override
  String get addCustomProxy => '添加代理';

  @override
  String get definitionNotMap => '配置必须是包含 name 和 type 的 YAML 映射';

  @override
  String get ruleTextInvalid => '规则必须以受支持的类型开头，例如 DOMAIN,example.com,DIRECT';

  @override
  String get ruleListInvalid =>
      '规则必须是 YAML 列表，每项一条规则，例如 - DOMAIN,example.com,DIRECT';

  @override
  String get shareLinksInvalid => '无法从链接中读取代理';

  @override
  String shareLinkUnreadable(Object link) {
    return '无法从 $link 中读取代理';
  }

  @override
  String proxiesProfileLabel(Object name, Object count) {
    return '$name 等 $count 个代理';
  }

  @override
  String get singleShareLinkOnly => '这里只能填写一条链接，多条请在列表的快速编辑中填写';

  @override
  String get username => '用户名';

  @override
  String get emptyFallback => '空组兜底';

  @override
  String get defaultSelected => '默认选中';

  @override
  String get hashByInUser => '按入站用户哈希';

  @override
  String get appProxiesEmpty => '暂无本地代理';

  @override
  String get nodes => '节点';

  @override
  String get localProxies => '本地代理';

  @override
  String get customIssueEmptyName => '名称为空';

  @override
  String customIssueReservedName(Object name) {
    return '$name 是内置策略名，不能在此使用';
  }

  @override
  String customIssueDuplicateName(Object name) {
    return '名称 $name 已被其他代理或策略组使用';
  }

  @override
  String customIssueCoreRejected(Object message) {
    return '内核无法解析该代理：$message';
  }

  @override
  String customIssueMissingProxies(Object names) {
    return '以下代理或策略不存在：$names';
  }

  @override
  String customIssueMissingProviders(Object names) {
    return '以下代理集不存在：$names';
  }

  @override
  String get customIssueNoProxySource => '未选择任何代理或代理集，内核会拒绝该策略组';

  @override
  String customIssueGroupLoop(Object path) {
    return '策略组之间存在循环引用：$path';
  }

  @override
  String customIssueInvalidEmptyFallback(Object name) {
    return '空组兜底只能是代理，$name 不存在或是策略组';
  }

  @override
  String customIssueInvalidFilter(Object name, Object message) {
    return '$name不是有效的正则：$message';
  }

  @override
  String customIssueMissingDialer(Object name) {
    return '拨号代理 $name 不存在';
  }

  @override
  String customIssueDialerLoop(Object proxy, Object target) {
    return '$proxy 经 $target 拨号，而 $target 又会回到 $proxy，形成环路';
  }

  @override
  String dialerProxyLoopStopped(Object name) {
    return '经 $name 拨号会绕回使用它的代理，连接已中止';
  }

  @override
  String customIssuesSummary(Object count) {
    return '$count 项存在问题，应用配置可能失败';
  }

  @override
  String providerInUse(Object label, Object profiles) {
    return '$label 仍被 $profiles 使用，删除后这些配置会异常。确定删除吗？';
  }

  @override
  String proxyGroupInUse(Object label) {
    return '$label 仍被当前配置的规则、策略组、拨号代理、DNS 或 NTP 引用，删除后这些引用会失效。确定删除吗？';
  }

  @override
  String proxiesRemovedTip(Object removed) {
    return '以下代理将被删除：$removed。改了名字的行按新代理处理，自定义配置中对被删除代理的引用会标为缺失。确定应用吗？';
  }

  @override
  String proxiesReplacedTip(Object removed, Object added) {
    return '以下代理将被删除：$removed。以下代理将新增：$added。改了名字的行按新代理处理，自定义配置中对被删除代理的引用会标为缺失。确定应用吗？';
  }

  @override
  String get fontSize => '大小';

  @override
  String get large => '大';

  @override
  String get extraLarge => '超大';

  @override
  String get switchProfile => '切换配置';

  @override
  String get lastUpdated => '上次更新';

  @override
  String get filters => '筛选';

  @override
  String get label => '标签';

  @override
  String get regex => '正则';

  @override
  String get matchCase => '区分大小写';

  @override
  String get iconSets => '图标集';

  @override
  String get invalidIconSet => '不是有效的图标集';

  @override
  String get recommendedIcons => '推荐';

  @override
  String get localImage => '本地图片';

  @override
  String get iconSetsEmptyTip => '暂无图标集，可在「自定义配置资源 → 图标集」中添加';

  @override
  String get outbound => '出站';

  @override
  String get strictRoute => '严格路由';

  @override
  String get congestionController => 'TCP 拥塞控制';

  @override
  String get congestionControllerDesc => 'TCP 拥塞控制仅在 mips 栈生效。';

  @override
  String get routeExcludeAddress => '排除路由地址';

  @override
  String get keepAliveIdle => 'TCP 保持活动空闲时间';

  @override
  String get disableKeepAlive => '禁用 TCP 保持活动';

  @override
  String get routingMark => '路由标记';

  @override
  String get strictRouteDesc => '关闭 IPv6 时，严格路由会阻断本机的 IPv6 连接。';

  @override
  String get initFailed => '启动失败';

  @override
  String get initFailedTip =>
      'Myntra 启动时出错，无法继续运行。可以复制错误详情用于反馈；如果问题反复出现，清除数据后通常可以重新启动。';

  @override
  String get errorDetails => '错误详情';

  @override
  String get stackTrace => '堆栈信息';

  @override
  String get clearDataAndExitTip => '将删除所有配置、设置和本地数据，随后关闭应用。重新打开即可从头开始。';

  @override
  String clearDataFailed(Object detail) {
    return '清除数据失败：$detail';
  }

  @override
  String get bypassPrivateRoute => '绕过私有路由地址';

  @override
  String get disableIcmpForwarding => '禁用ICMP转发';

  @override
  String get disableIcmpForwardingDesc => '禁用 ICMP 转发后，ping 不再显示真实延迟。';

  @override
  String get excludeInterface => '排除网卡';

  @override
  String get includeInterface => '包含网卡';

  @override
  String get includeInterfaceDesc => '设置后排除网卡不再生效。';

  @override
  String get includeUid => '包含用户 ID';

  @override
  String get excludeUid => '排除用户 ID';

  @override
  String get excludeSrcPort => '排除源端口';

  @override
  String get excludeDstPort => '排除目标端口';

  @override
  String get udpTimeout => 'UDP 超时';

  @override
  String get udpTimeoutDesc => 'UDP 超时以秒为单位，仅在 gvisor、system 和 mixed 栈生效。';

  @override
  String get dnsHijackDesc => '未添加时劫持所有发往 53 端口的 DNS 请求（any:53）。';

  @override
  String get tunOverrideDesc => '添加的项覆写所有配置的设置，自定义配置自己的项优先。';

  @override
  String get generalOverrideDesc => '添加的项覆写所有配置的对应设置。';

  @override
  String get profileTunSettingsDesc => '仅作用于当前配置，优先于网络设置中的覆写项。';

  @override
  String settingsCount(num count) {
    return '$count 项设置';
  }

  @override
  String sectionsInEffect(Object count) {
    return '$count 项生效';
  }

  @override
  String itemsCount(num count) {
    return '$count 项';
  }

  @override
  String get additionalPrefix => '名称前缀';

  @override
  String get additionalSuffix => '名称后缀';

  @override
  String get skipCertVerify => '跳过证书验证';

  @override
  String get ipVersion => 'IP 版本';

  @override
  String get addFilters => '添加筛选';

  @override
  String failedItem(Object label, Object message) {
    return '$label：$message';
  }

  @override
  String failedCount(Object count) {
    return '$count 项失败，点击查看';
  }

  @override
  String get importConfigInvalid => '此文件不是可导入的配置';

  @override
  String get importConfigReplaceTip => '导入会替换此配置现有的策略组、规则和设置';

  @override
  String get hostname => '主机名';

  @override
  String get cipher => '加密方式';

  @override
  String get protocol => '协议';

  @override
  String get protocolParam => '协议参数';

  @override
  String get obfs => '混淆';

  @override
  String get obfsParam => '混淆参数';

  @override
  String get obfsPassword => '混淆密码';

  @override
  String get obfsMode => '混淆模式';

  @override
  String get obfsHost => '混淆主机';

  @override
  String get plugin => '插件';

  @override
  String get pluginMode => '插件模式';

  @override
  String get pluginHost => '插件主机';

  @override
  String get pluginPath => '插件路径';

  @override
  String get pluginUsername => '插件用户名';

  @override
  String get pluginPassword => '插件密码';

  @override
  String get pluginCipher => '插件加密方式';

  @override
  String get privateKey => '私钥';

  @override
  String get publicKey => '公钥';

  @override
  String get privateKeyPassphrase => '私钥密码';

  @override
  String get preSharedKey => '预共享密钥';

  @override
  String get secretKey => '密钥';

  @override
  String get transport => '传输协议';

  @override
  String get uploadBandwidth => '上行带宽';

  @override
  String get downloadBandwidth => '下行带宽';

  @override
  String get protocolVersion => '协议版本';

  @override
  String get portHopping => '端口跳跃';

  @override
  String get hopInterval => '跳跃间隔';

  @override
  String get congestionControl => '拥塞控制';

  @override
  String get udpRelayMode => 'UDP 中继模式';

  @override
  String get allowedIps => '允许的 IP';

  @override
  String get remoteDnsResolve => '远程 DNS 解析';

  @override
  String get clientFingerprint => '客户端指纹';

  @override
  String get requestHeaders => '请求头';

  @override
  String transportHeaders(Object transport) {
    return '$transport 请求头';
  }

  @override
  String get required => '必填';

  @override
  String get ageSecretKey => 'age 私钥';

  @override
  String get ageEncryptedProfile => '配置已加密';

  @override
  String get ageSecretKeyRequiredTip => '该配置已用 age 加密，需要 age 私钥才能解密';

  @override
  String get currentOutboundDesc => '含启动键，不可移除';

  @override
  String get running => '运行中';

  @override
  String get root => 'Root';

  @override
  String get notRunning => '未运行';

  @override
  String trafficPeak(Object value) {
    return '峰值 $value';
  }

  @override
  String trafficTotal(Object value) {
    return '累计 $value';
  }

  @override
  String get ipQualityShort => '质量';

  @override
  String get ipTypeUnknown => '类型未知';

  @override
  String get tapIconToRetry => '点击图标重试';

  @override
  String get networkTakeover => '网络接管';

  @override
  String portValue(Object port) {
    return '端口 $port';
  }

  @override
  String serviceAbnormalCount(num count) {
    return '$count 项异常';
  }

  @override
  String get serviceAllAvailable => '全部可用';

  @override
  String get serviceShownOnDashboard => '显示在仪表盘';

  @override
  String groupTimeoutCount(Object count) {
    return '$count 超时';
  }

  @override
  String get groupCountUnit => '个';

  @override
  String groupCount(num count) {
    return '$count 个';
  }

  @override
  String get proxyGroupsAfterStart => '启动后在这里显示策略组';

  @override
  String get usedShort => '已用';

  @override
  String profileUpdatedAt(Object time) {
    return '更新于 $time';
  }

  @override
  String profileExpiresIn(Object date, num days) {
    return '$date 到期，剩余 $days 天';
  }

  @override
  String profileDaysLeft(num days) {
    return '剩余 $days 天';
  }

  @override
  String get target => '目标';

  @override
  String get outboundExit => '出口';

  @override
  String get duration => '时长';

  @override
  String get traffic => '流量';

  @override
  String get totalDownload => '下载总量';

  @override
  String get totalUpload => '上传总量';

  @override
  String get initiatorShort => '发起';

  @override
  String get result => '结果';

  @override
  String get elapsed => '耗时';

  @override
  String get connectionStats => '连接统计';

  @override
  String get connectionStatsDesc => '实时连接、最近请求、DNS查询';

  @override
  String get memoryInfoDesc => '应用与内核占用的内存';

  @override
  String get editDashboard => '编辑仪表盘';

  @override
  String get done => '完成';

  @override
  String get dashboardAddableSection => '可添加';

  @override
  String customImportDroppedSubRules(num count, Object label) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '自定义配置不支持子规则，已丢弃 $label 条 SUB-RULE 规则',
    );
    return '$_temp0';
  }

  @override
  String get autoInclude => '自动包含';

  @override
  String get allReferencedProxies => '全部被引用的代理';

  @override
  String get allReferencedProxyProviders => '全部被引用的代理集';

  @override
  String get clearDnsCache => '清除DNS缓存';

  @override
  String get dnsCacheCleared => 'DNS缓存已清除';

  @override
  String get clearDnsCacheFailed => '清除DNS缓存失败';

  @override
  String get select => '选中';

  @override
  String get preferred => '首选';

  @override
  String get addToLocalProxies => '添加到本地代理';

  @override
  String addedToLocalProxies(Object name) {
    return '已将 $name 添加到本地代理';
  }

  @override
  String alreadyInLocalProxies(Object name) {
    return '本地代理中已有 $name';
  }

  @override
  String get mitm => 'MITM';

  @override
  String get httpsDecryption => 'HTTPS 解密';

  @override
  String get httpCapture => '抓包';

  @override
  String get httpCaptureNoHosts => '在“主机名”中添加主机后才会记录。';

  @override
  String get httpCaptureLimit => '最多记录条数';

  @override
  String get httpCaptureMemoryOnly => '仅保存在内存中';

  @override
  String get httpRequests => 'HTTP 请求';

  @override
  String httpRequestCount(int count) {
    return '$count 个 HTTP 请求';
  }

  @override
  String latestHttpRequest(String request) {
    return '最近一次 $request';
  }

  @override
  String get httpRequestsMissing => '抓包开启前发出或已被清除的请求不在列表中。';

  @override
  String get noHttpRequests => '还没有请求';

  @override
  String get noHttpRequestsHint => '这条连接已经解密，上面的 HTTP 请求会出现在这里';

  @override
  String get httpRequestCleared => '这条请求的记录已清除';

  @override
  String get httpCaptureOff => '抓包未开启';

  @override
  String get inProgress => '进行中';

  @override
  String get method => '方法';

  @override
  String get originalUrl => '原 URL';

  @override
  String get httpTiming => '耗时';

  @override
  String get httpWaiting => '等待响应';

  @override
  String get httpReceiving => '接收';

  @override
  String get requestBody => '请求体';

  @override
  String get response => '响应';

  @override
  String get responseBody => '响应体';

  @override
  String get responseHeaders => '响应头';

  @override
  String get matchedRules => '命中的规则';

  @override
  String get overview => '概览';

  @override
  String get viewAll => '查看全部';

  @override
  String get copyAsBase64 => '复制为 Base64';

  @override
  String get copyAsCurl => '复制为 cURL';

  @override
  String get closeConnection => '关闭连接';

  @override
  String get copyHost => '复制主机';

  @override
  String get copyDestination => '复制目标地址';

  @override
  String get copyRequest => '复制请求';

  @override
  String get copyResponse => '复制响应';

  @override
  String get copyResponseBody => '复制响应体';

  @override
  String get httpBodyProtobufGuess => '按 Protobuf 解析，没有 .proto：只有字段编号，类型是推测的。';

  @override
  String get exportHar => '导出 HAR';

  @override
  String get mitmAddRejectRule => '添加拒绝规则';

  @override
  String get mitmAddMapLocalRule => '添加本地映射规则';

  @override
  String get httpExportPrivateTitle => '包含隐私信息';

  @override
  String get httpExportPrivate => '请求里可能有 Cookie、令牌、密码和表单内容，分享前请确认内容和对象。';

  @override
  String get mitmRuleCopiedForStash => '这个模块是 Stash 覆写，规则已复制，请手动添加。';

  @override
  String get binaryData => '二进制数据';

  @override
  String get httpBodyNotKept => '内存紧张时未记录这段内容。';

  @override
  String get httpBodyTruncated => '只记录了这段内容的开头部分。';

  @override
  String httpBodyUndecoded(Object encoding) {
    return '无法解码 $encoding，显示的是传输时的原始数据。';
  }

  @override
  String get mitmEnableTip =>
      '开启后，Myntra 能读取发往被解密主机的全部内容，包括 Cookie 和密码。请只为需要改写的主机开启。';

  @override
  String get generateCertificate => '生成证书';

  @override
  String get regenerateCertificate => '重新生成证书';

  @override
  String get regenerateCertificateTip =>
      '新证书会替换当前证书，Myntra 会尽量把当前证书从本机信任的根证书中移除。信任当前证书的其他设备都需要安装新证书。';

  @override
  String get exportCertificate => '导出证书';

  @override
  String get installCertificate => '安装到系统';

  @override
  String get installCertificateSuccess => '证书已安装';

  @override
  String validUntil(Object date) {
    return '有效期至 $date';
  }

  @override
  String get mitmCertificateExportTip => '导出后在要解密的设备上信任此证书。';

  @override
  String get mitmTrustReady => '已信任';

  @override
  String get mitmTrustUntrusted => '未完全信任';

  @override
  String get mitmTrustNotInstalled => '未安装';

  @override
  String get mitmTrustChecking => '正在检查…';

  @override
  String get mitmCertificateAndroidReadyTip => '只有信任用户证书的应用（多为浏览器）会被解密。';

  @override
  String get mitmAndroidRootDesc => '未 root 时只解密信任用户证书的应用。';

  @override
  String get mitmCertificateLinuxTip => 'Flatpak 版浏览器需要手动导入导出的证书。';

  @override
  String mitmCertutilMissing(Object command) {
    return 'Chrome 和 Firefox 使用自己的证书库，需要 certutil：$command';
  }

  @override
  String mitmMissingStores(Object stores) {
    return '尚未加入：$stores';
  }

  @override
  String get httpRequestsReadFailed => '无法读取请求';

  @override
  String get requestBodyReadFailed => '无法读取请求体';

  @override
  String get responseBodyReadFailed => '无法读取响应体';

  @override
  String mitmGrpcOverLimit(Object size) {
    return '解压后超过 $size MB，显示压缩数据';
  }

  @override
  String mitmUntrustedStores(Object stores) {
    return '已安装但未信任：$stores';
  }

  @override
  String get mitmSystemStoreFailed => '无法把证书加入系统信任的根证书';

  @override
  String get mitmRootUntilReboot =>
      '未找到可保留证书的 Magisk、KernelSU 或 APatch，重启手机后需要重新安装。';

  @override
  String get mitmRootPendingReboot => '证书将在重启手机后生效。';

  @override
  String get mitmInstallSystemCaTip =>
      '检测到 root，证书将以 Magisk、KernelSU 或 APatch 模块“FlClash MITM CA”加入系统信任的根证书。之后本机所有应用都会信任它，持有其私钥的人可以解密本机的 HTTPS 流量。如需撤销，可重新生成证书，或在 root 管理器中移除该模块并重启。若拒绝 root 授权，将改为安装用户证书。';

  @override
  String get mitmInstallUserCaTip =>
      '未检测到 root，证书只能安装为用户证书。只有信任用户证书的应用（多为浏览器）会被解密，其他应用访问列出的主机会失败，请不要列出它们的主机。Android 11 起需在系统设置中手动完成安装。';

  @override
  String mitmCertificateSavedTip(Object fileName) {
    return '已将 $fileName 保存到“下载”。请在系统设置的“安全 › 加密与凭据 › 安装证书 › CA 证书”中安装。';
  }

  @override
  String get openSettings => '打开设置';

  @override
  String mitmRemoveOldCertificateTip(Object name) {
    return '请在系统设置的“安全 › 加密与凭据 › 信任的凭据 › 用户”中移除旧证书 $name，再安装新证书。';
  }

  @override
  String mitmOldCertificateLeftTip(Object name) {
    return '无法移除旧证书 $name，请自行从信任的根证书中移除。';
  }

  @override
  String mitmOldSystemCertificateLeftTip(Object name) {
    return '旧证书 $name 仍在系统信任的证书中。请在 root 管理器中允许 Myntra 使用 root 后重新生成，或在其中移除“FlClash MITM CA”模块并重启。';
  }

  @override
  String get removeCertificate => '移除证书';

  @override
  String get removeCertificateSuccess => '已移除证书';

  @override
  String get mitmSystemStoreRemoveFailed => '无法把证书从系统信任的根证书中移除';

  @override
  String get mitmRemoveInSettings => '在系统设置中移除';

  @override
  String mitmRemoveUserCertificateTip(Object name) {
    return 'Android 不允许应用移除用户证书。请在“安全 › 加密与凭据 › 信任的凭据 › 用户”中移除 $name。';
  }

  @override
  String get mitmCannotRemove => '无法移除';

  @override
  String get mitmRemoveSystemCertificateTip =>
      '证书由 root 模块“FlClash MITM CA”加入系统。请在 root 管理器中允许 Myntra 使用 root 后再试，或在其中移除该模块并重启手机。';

  @override
  String get mitmDecryptHost => '解密此主机';

  @override
  String mitmDecryptHostTip(Object host) {
    return '要把 $host 加入主机名列表吗？之后 Myntra 能读取发往它的内容，包括 Cookie 和密码。';
  }

  @override
  String get mitmClientRefusedCertificate => '客户端拒绝了证书。请安装证书；如果应用固定了证书，请排除此主机。';

  @override
  String get mitmExcludeHost => '排除解密';

  @override
  String mitmExcludeHostTip(Object host) {
    return '要把 -$host 加到主机名列表顶部吗？之后不再解密该主机。';
  }

  @override
  String get urlRewrite => 'URL 重写';

  @override
  String get headerRewrite => 'Header 重写';

  @override
  String get bodyRewrite => 'Body 重写';

  @override
  String get mapLocal => '本地映射';

  @override
  String get requestBodyMock => '请求体替换';

  @override
  String get clientSourceAddress => '客户端地址';

  @override
  String get skipVerifyHostname => '不校验证书的主机';

  @override
  String get mitmModules => '模块';

  @override
  String get mitmModule => '模块';

  @override
  String get mitmModuleInvalid =>
      '这不是 Surge 模块、Loon 插件、Quantumult X 片段或 Stash 覆写';

  @override
  String get arguments => '参数';

  @override
  String get mitmRoutingRules => '分流规则';

  @override
  String get mitmIgnoredLines => '忽略的行';

  @override
  String get mitmModuleRulesDesc => '先于配置自身的规则匹配。';

  @override
  String get mitmRequestRulesDesc =>
      'URL-REGEX 和 USER-AGENT 规则改作 URL 重写，HTTPS 只对主机名中的主机生效。';

  @override
  String mitmModuleSystemTip(Object system) {
    return '为 $system 编写，部分行可能不适用于本设备。';
  }

  @override
  String mitmModuleRequirementTip(Object requirement) {
    return '模块要求 $requirement，本设备不满足，可能无法按预期工作。';
  }

  @override
  String mitmExitModules(Object modules) {
    return '来自模块：$modules';
  }

  @override
  String get mitmModuleRiskTitle => '启用此模块？';

  @override
  String get mitmNetworkRisk => '启用时会覆盖下列网络设置。';

  @override
  String mitmSkipVerifyRisk(Object hosts) {
    return '开启后，将不再校验下列主机的服务器证书，冒充这些服务器的连接不会被发现：$hosts';
  }

  @override
  String mitmClientSourceRisk(Object addresses) {
    return '它只为这些客户端解密：$addresses。开启 TUN 时，本机应用经 TUN 地址连入 Myntra，可能因此不再解密。';
  }

  @override
  String get mitmClientSourceTunTip => '开启 TUN 时，需包含 TUN 地址才能解密本机应用。';

  @override
  String get mitmNetworkChanges => '网络设置';

  @override
  String mitmChangeReplace(Object values) {
    return '替换为 $values';
  }

  @override
  String mitmChangeInsert(Object values) {
    return '在前面添加 $values';
  }

  @override
  String mitmChangeAppend(Object values) {
    return '添加 $values';
  }

  @override
  String get mitmChangeOverridesYours => '会盖过你的设置';

  @override
  String mitmChangeReplacedBy(Object module) {
    return '已被模块 $module 覆盖';
  }

  @override
  String mitmSkipSection(Object section) {
    return '不支持 [$section] 段';
  }

  @override
  String get mitmSkipSetting => '不支持此设置';

  @override
  String get mitmSkipScriptType => '不支持此类脚本';

  @override
  String get mitmSkipRule => '不支持此规则类型';

  @override
  String get mitmSkipHttpRulePolicy =>
      'URL-REGEX 和 USER-AGENT 规则只能用 REJECT 类策略';

  @override
  String get mitmSkipFinalRule => '模块的规则排在最前面，兜底规则会盖住后面的所有规则';

  @override
  String get mitmSkipDeviceRule => '这类规则依赖 Myntra 读不到的设备或网络信息';

  @override
  String get mitmSkipRequirement => '这一行的使用条件在本设备上不满足';

  @override
  String get mitmSkipManagedCa => 'CA 证书由 Myntra 管理，模块不能更改';

  @override
  String get mitmSkipProxies => '模块不能修改节点和策略组';

  @override
  String get mitmSkipAppOnly => '这是原 App 独有的功能，Myntra 没有对应项';

  @override
  String get mitmSkipReflect => 'Myntra 不能把数据包原路弹回';

  @override
  String get mitmSkipConditional => '不支持条件重写';

  @override
  String get mitmSkipSkipVerifyAll => '不会对全部主机关闭证书校验';

  @override
  String get mitmSkipRelativeData => '此行引用的文件不是附件，请改用 URL 或添加为附件';

  @override
  String get mitmSkipNotDownloaded => '其文件尚未下载';

  @override
  String get mitmSkipUnreadable => '无法识别此行';

  @override
  String get mitmAddLocalFile => '添加本地文件';

  @override
  String get mitmNewModule => '新建模块';

  @override
  String get mitmAttachments => '附件';

  @override
  String get mitmAttachmentsDesc => '行内按文件名引用附件，如 script-path=a.js。';

  @override
  String mitmFileTooLarge(Object size) {
    return '文件大于 $size MB';
  }

  @override
  String get mitmSkipDisabled => '已被参数关闭';

  @override
  String get mitmSkipEvent => '不支持此事件';

  @override
  String get mitmRunScript => '立即运行';

  @override
  String get mitmScriptCron => '定时';

  @override
  String get mitmScriptEvent => '事件';

  @override
  String get mitmScriptGeneric => '通用';

  @override
  String get mitmExcluded => '排除';

  @override
  String get mitmScriptNoOutput => '脚本已运行完毕，没有输出';

  @override
  String get mitmScriptRiskTitle => '运行此模块的脚本？';

  @override
  String get mitmModulesTurnedOff => '模块已关闭';

  @override
  String mitmModuleTurnedOffDesc(Object name) {
    return '$name 的更新带来了你未同意过的脚本或网络改动';
  }

  @override
  String mitmModulesTurnedOffDesc(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个模块的更新带来了你未同意过的脚本或网络改动',
    );
    return '$_temp0';
  }

  @override
  String get mitmScriptRisk =>
      '它的脚本能读取并修改所匹配主机的流量，包括 Cookie 和令牌，还能自行发送请求。只在信任其来源时开启。开启后，它之后的更新会直接生效。';

  @override
  String get mitmModuleUnreadableRisk => '无法读取模块文件，不清楚它会改动什么。只在信任其来源时开启。';

  @override
  String get skipServerCertVerify => '跳过服务器证书验证';

  @override
  String get blockQuic => '阻止 QUIC';

  @override
  String get http2 => 'HTTP/2';

  @override
  String get decryptUntrusted => '本机未信任时也解密';

  @override
  String invalidOfCount(Object invalid, Object total) {
    return '$total 条中 $invalid 条无效';
  }

  @override
  String get batchLineInputTip => '每行一项';

  @override
  String get downloadingUpdate => '正在下载更新';

  @override
  String get updateFailed => '更新失败';

  @override
  String get updateDownloadTest => '更新下载测试';

  @override
  String get liveStatusTest => '实时状态卡片测试';

  @override
  String get updateDownloadStarted => '已开始下载更新，可在首页查看进度';

  @override
  String get updateReady => '更新已就绪';

  @override
  String get updateReadyTip => '更新已下载，点击安装';

  @override
  String get stopUpdateDownloadTip => '要停止下载更新吗？';

  @override
  String get forceRestartCoreAsk => '强制重启核心？';

  @override
  String get forceRestartCoreAskDesc => '进行中的连接会断开';

  @override
  String get stopUpdateDownloadDesc => '已下载的部分会被删除';

  @override
  String get stopDownload => '停止';

  @override
  String get updateInstallFailed => '无法安装更新，可以前往发布页手动下载。';

  @override
  String get updateNotVerified => '下载的更新未通过校验。';

  @override
  String get updateRestartTip => 'Myntra 将关闭以安装更新，完成后自动重新打开。';

  @override
  String get updateDownloadFailed => '无法下载更新。';

  @override
  String get updateFileMissing => '未找到更新文件，请在发布页手动下载。';

  @override
  String updateRestartCountdown(Object version) {
    return '$version 已就绪，Myntra 几秒后重启完成更新。点按可改为退出时再装。';
  }

  @override
  String get updateOnExitTip => '更新将在退出 Myntra 时安装。';

  @override
  String get rollback => '回退';

  @override
  String rollbackTo(Object version) {
    return '回退到 $version';
  }

  @override
  String rollbackConfirm(Object version) {
    return 'Myntra 将关闭，换回 $version 后重新打开。在更新的版本发布前，自动更新会跳过当前这个版本。';
  }

  @override
  String get rollbackFailed => '无法回退到之前的版本。';

  @override
  String get defaultNameserverDesc => '用于解析其他 DNS 服务器的域名，只能填写 IP 地址。';

  @override
  String get nameserverDesc =>
      '默认使用的 DNS 服务器，如 223.5.5.5、tls://1.1.1.1、https://dns.google/dns-query。';

  @override
  String get fallbackDesc => 'Nameserver 的结果被 Fallback 过滤判定为污染时，改用这些服务器的结果。';

  @override
  String get proxyServerNameserverDesc => '仅用于解析代理服务器的域名。';

  @override
  String get proxyServerNameserverPolicyDesc =>
      '匹配的代理服务器域名改用此处指定的 DNS 服务器，优先于 Proxy Server Nameserver。';

  @override
  String get directNameserverDesc => '用于解析直连连接的域名。';

  @override
  String get nameserverPolicyDesc =>
      '匹配的域名改用此处指定的 DNS 服务器，优先于 Nameserver 和 Fallback。';

  @override
  String get fakeipFilterDesc =>
      '这些域名不使用 Fake-IP，返回真实 IP；过滤模式为 whitelist 时则只有它们使用 Fake-IP。';

  @override
  String get fallbackFilterGeositeDesc => '属于这些 GeoSite 分类的域名直接使用 Fallback 解析。';

  @override
  String get fallbackFilterIpcidrDesc =>
      'Nameserver 返回这些网段内的 IP 时，改用 Fallback 的结果。';

  @override
  String get fallbackFilterDomainDesc => '这些域名直接使用 Fallback 解析。';

  @override
  String get liveStatus => '实时状态';

  @override
  String get coreStopped => '核心已停止';

  @override
  String get coreStoppedDesc => '应用与核心的连接已断开';

  @override
  String coreStoppedWithReason(Object reason) {
    return '应用与核心的连接已断开：$reason';
  }

  @override
  String mixedPortReset(Object value, Object port) {
    return '混合端口不能是 $value，已恢复为 $port';
  }

  @override
  String get restartCore => '重启核心';

  @override
  String get installUpdate => '安装更新';

  @override
  String liveStatusPosition(Object index, Object count) {
    return '第 $index 项，共 $count 项';
  }

  @override
  String get coreStarting => '正在启动核心';

  @override
  String get coreStartingDesc => '正在连接核心';

  @override
  String get coreRunning => '核心运行中';

  @override
  String get coreRunningDesc => '应用已连接到核心';

  @override
  String get forceRestartCore => '强制重启';

  @override
  String get vpnPermissionNotGranted =>
      '未获得 VPN 权限，VPN 没有启动。其他应用设为始终开启的 VPN 时也会如此。';

  @override
  String get vpnServiceStartFailed => 'VPN 服务无法启动。';

  @override
  String get requestPath => '路径';

  @override
  String get statusCode => '状态码';

  @override
  String get contentKind => '类型';

  @override
  String get httpRewritten => '已改写';

  @override
  String get httpAnswerReject => '拒绝';

  @override
  String get httpAnswerRedirect => '重定向';

  @override
  String get httpAnswerScript => '脚本响应';

  @override
  String get httpBodyText => '文本';

  @override
  String get httpBodyImage => '图片';

  @override
  String get regexReplace => '正则替换';

  @override
  String get owningConnection => '所属连接';

  @override
  String get selectHttpRequest => '选择一个请求';

  @override
  String get selectHttpRequestHint => '这里会显示它的请求、响应和耗时';

  @override
  String httpConditionShows(String count) {
    return '将筛出 $count 个请求';
  }

  @override
  String httpConditionValuesIn(String field) {
    return '当前请求里的$field';
  }

  @override
  String get httpConditionTip => '同一字段的条件满足其一即可，不同字段的都要满足。';

  @override
  String get guardProtected => '已保护';

  @override
  String get guardBlocked => '已拦截全部流量';

  @override
  String get guardExposed => '保护失效';

  @override
  String get guardOff => '未连接';

  @override
  String get protection => '保护';

  @override
  String get routing => '线路';

  @override
  String get routingGlobal => '全局';

  @override
  String get routingChinaDirect => '国内直连';

  @override
  String get serverNode => '服务器';

  @override
  String get noServers => '还没有服务器。';

  @override
  String get mintyxDeploy => '用 Mintyx 部署';

  @override
  String get mintyxDeployHint =>
      '还没有服务器？用 Mintyx 在自己的 VPS 上一键部署，部署完会自动加到这里。部署时别退出 Myntra，部署器会在这台电脑上直接把服务器加进来。';

  @override
  String get guardProtectedDesc => '流量只能经隧道出去。';

  @override
  String get guardBlockedDesc => '隧道还没就绪，先拦下所有流量。';

  @override
  String get guardExposedDesc => '断网保护没有生效，流量可能绕过隧道，暴露你的真实 IP。';

  @override
  String get localProxyUnprotectedDesc =>
      '这里没有断网保护：只有设了这个代理的程序经服务器出去，其他程序照样直连，会暴露你的真实 IP。';

  @override
  String get guardOffDesc => '连接后，所有流量都只能经隧道出去。';

  @override
  String get guardOffUnprotectedDesc =>
      'Myntra 没有接管流量，流量可能直接连出、不经过隧道。点「连接」恢复保护；有意直连请先暂停保护。';

  @override
  String get pauseProtection => '暂停保护';

  @override
  String get pauseProtectionTitle => '暂停保护？';

  @override
  String get pauseProtectionDesc =>
      '暂停期间 Myntra 不拦截任何流量，开机也不拦，网络直接连出，真实 IP 可见。关掉开关或点「连接」即恢复。不暂停时，开机后在 Myntra 接手之前只放行局域网白名单里的设备。';

  @override
  String get pauseProtectionConfirm =>
      'Myntra 会断开并撤掉全部拦截，开机也不再拦截。之后所有流量直接走本地网络，真实 IP 可能暴露。';

  @override
  String get pauseProtectionFailed => '没能撤掉拦截。请重试；仍不行就重新安装 Myntra 后再暂停。';

  @override
  String get exitConfirmTitle => '退出 Myntra？';

  @override
  String get exitConfirmMessage =>
      '退出后，流量不再经过代理，直接连出，真实 IP 可能暴露，直到下次重启电脑。想一直受保护，就让 Myntra 保持运行。';

  @override
  String get pauseProtectionAdminPrompt => 'Myntra 需要管理员密码才能暂停保护。';

  @override
  String get pauseProtectionNeedsAdmin => '没有拿到管理员授权，保护仍然开着。';

  @override
  String get strictMode => '严格模式';

  @override
  String get strictModeDesc => '严格模式下，Myntra 没连接时一律断网；只有管理员能放行或关掉它。';

  @override
  String get strictModeTitle => '开启严格模式？';

  @override
  String strictModeConfirm(Object lan) {
    return '开启后，只要 Myntra 没连接，电脑就上不了网，重启后也一样。断开或退出时可以选择保持阻断，这不需要管理员；不经 Myntra 直接上网、关闭严格模式，都要管理员批准。暂停保护不可用。局域网只能访问下面这些范围，以后也不能再扩大：$lan。在 Mac 上，删除 Myntra 前请先关掉严格模式。';
  }

  @override
  String get strictModeNoLan => '无';

  @override
  String get strictModeUnavailable =>
      '严格模式需要 Myntra 核心有管理员权限。点击重新授权，然后再打开严格模式。';

  @override
  String get strictModeOffAdminPrompt => 'Myntra 需要管理员密码才能关闭严格模式。';

  @override
  String get coreAuthorizePrompt => 'Myntra 需要管理员密码，断网保护才能保护这台 Mac。';

  @override
  String get reauthorizeCore => '重新授权';

  @override
  String get coreNotAuthorized => 'Myntra 核心没有管理员权限。点「重新授权」，按系统提示完成授权。';

  @override
  String get coreNeedsAdminAccount =>
      '断网保护需要管理员账户。请把当前账户设为管理员，或换管理员账户登录，然后退出 Myntra 再重新打开。';

  @override
  String get coreNeedsApplicationsFolder =>
      '请先退出 Myntra，把它拖到「应用程序」文件夹，再从那里打开，断网保护才能生效。';

  @override
  String get allowDirectAdminPrompt =>
      'Myntra 需要管理员密码，才能让这台电脑不经 Myntra 直接上网，直到 Myntra 再次连接或启动，或电脑重启。';

  @override
  String get strictNeedsAdmin => '没有改动：严格模式下这一步要管理员批准。';

  @override
  String get guardHeld => '连接前全部拦截';

  @override
  String get guardHeldDesc => '严格模式下，Myntra 没连接时不放任何流量出去。';

  @override
  String get allowDirect => '允许直连…';

  @override
  String get guardAllowedUntilRestart => '已允许直连';

  @override
  String get guardAllowedDesc =>
      '管理员已允许这台电脑不经 Myntra 直接上网，直到 Myntra 再次连接或启动，或电脑重启。';

  @override
  String get strictDisconnectTitle => '要断开吗？';

  @override
  String get strictDisconnectMessage => '严格模式已开启。断开后这台电脑不能上网，除非管理员允许直连。';

  @override
  String get strictDisconnectKeepBlocked => '断开，保持阻断';

  @override
  String get strictDisconnectAllow => '断开并允许直连…';

  @override
  String get strictQuitTitle => '要退出 Myntra 吗？';

  @override
  String get strictQuitMessage => '严格模式已开启。退出后这台电脑不能上网，除非管理员允许直连。';

  @override
  String get strictQuitKeepBlocked => '退出，保持阻断';

  @override
  String get strictQuitAllow => '退出并允许直连…';

  @override
  String get allowDirectFailed => '没能允许直连，这台电脑仍不能上网。可以再点一次「允许直连」。';

  @override
  String get strictPauseBlocked => '严格模式下不能暂停保护，先关闭严格模式。';

  @override
  String strictLanRefused(Object entries) {
    return '严格模式只能访问开启时选定的局域网范围。没有加入：$entries';
  }

  @override
  String get lanAllowList => '局域网白名单';

  @override
  String get lanAllowListDesc =>
      '局域网设备默认也会被拦下。把要用的设备加进来，比如 NAS 192.168.1.10，或者整个网段 192.168.1.0/24。要搜到投屏、AirPlay 设备和打印机，还得加 224.0.0.251 和 239.255.255.250，AirDrop 要加 fe80::/10。放行路由器（或包含路由器的网段）后，程序就能向路由器查到你的真实公网 IP。';

  @override
  String get lanAllowListInvalid =>
      '请输入局域网地址或网段，如 192.168.1.10 或 192.168.1.0/24';

  @override
  String get allowAnyway => '仍然放行';

  @override
  String lanAllowRouterConfirm(String entries, String router) {
    return '$entries 包含你的路由器 $router。放行后，这台电脑上的任何程序都能绕过保护，向路由器查到你的真实公网 IP。仍要放行吗？';
  }

  @override
  String lanAllowSubnetConfirm(String entries) {
    return '$entries 是整个网段。如果其中有路由器（包括以后连上的其他网络里的路由器），这台电脑上的任何程序都能向它查到你的真实公网 IP。仍要放行吗？';
  }

  @override
  String get wslRestart => '重启 WSL';

  @override
  String get wslRestartMessage =>
      'WSL 可能还在用旧的联网方式运行，隧道一断（比如 Myntra 意外退出），它就会绕过保护。重启后它的网络改由 Windows 代为收发，和其他程序一样受保护。重启会结束 WSL 里正在运行的所有程序。重启后如果 WSL 没有网络，先运行 wsl --update 更新 WSL。';

  @override
  String get wslRestartPending => 'WSL 还没停下来，重启前会一直用旧的联网方式。下次连接时 Myntra 会再问一次。';

  @override
  String get wslOutdatedTitle => '更新 WSL';

  @override
  String get wslOutdatedMessage =>
      '这台电脑上的 WSL 版本太旧，Myntra 保护不了它，WSL 2 里的程序可以绕过保护、暴露你的真实 IP。先运行 wsl --update 更新，再运行 wsl --shutdown 重启 WSL。';

  @override
  String get protectionPaused => '保护已暂停';

  @override
  String get protectionPausedDesc => '流量直接连出，重启后也一样。点「连接」恢复保护。';

  @override
  String get connect => '连接';

  @override
  String get disconnect => '断开';

  @override
  String get concordDisconnecting => '正在断开…';

  @override
  String get concordConnectionFailed => 'Concord 未能完成操作。';

  @override
  String get concordSessionEnded => 'Concord 会话意外结束。';

  @override
  String get concordFixtureMode => '合成开发数据 — 不产生网络流量';

  @override
  String get concordManualProxyOnly => '仅支持手动设置代理的应用。退出后需重新导入。';

  @override
  String exitAddress(String address) {
    return '出口 $address';
  }

  @override
  String get exitChecking => '正在查出口地址';

  @override
  String get exitUnavailable => '查不到出口地址';

  @override
  String currentNode(String name) {
    return '节点 $name';
  }

  @override
  String udpVia(String name) {
    return 'UDP 经 $name';
  }

  @override
  String get udpBlocked => 'UDP 已拦截：这台服务器没有 hy2';

  @override
  String get udpPairHint => 'hy2 节点需和 naive 用同一个服务器地址。';

  @override
  String get addServer => '添加服务器';

  @override
  String get addServerHint =>
      '粘贴分享链接（naive+https://、naive+quic://、hysteria2://）或订阅地址，一行一条';

  @override
  String get addServerEmpty => '先粘贴链接';

  @override
  String serverLinksCount(int count) {
    return '$count 条服务器链接';
  }

  @override
  String subscriptionUrlsCount(int count) {
    return '$count 个订阅地址';
  }

  @override
  String unreadableLinesCount(int count) {
    return '$count 行无法识别';
  }

  @override
  String get protocolAll => '全部';

  @override
  String nodeUsed(String size) {
    return '已用 $size';
  }

  @override
  String get resetNodeUsage => '清零已用流量';

  @override
  String get resetAllNodeUsage => '清零所有服务器的流量';

  @override
  String nodeWarningHint(String service) {
    return '这个节点上，$service 从节点自己的 IP 出去，不走固定出口。';
  }

  @override
  String get setTrafficQuota => '设置流量额度';

  @override
  String get quotaResetDay => '每月重置日（1–31）';

  @override
  String get quotaLimit => '每月总流量（GB）';

  @override
  String get quotaResetDayInvalid => '请输入 1 到 31 之间的日期';

  @override
  String get quotaLimitInvalid => '请输入大于 0 的流量';

  @override
  String quotaUsed(String used, String limit) {
    return '已用 $used / $limit GB';
  }

  @override
  String quotaResetsIn(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days 天后重置',
    );
    return '$_temp0';
  }

  @override
  String get quotaLocalOnly => '本机统计';

  @override
  String get quotaLocalOnlyDesc =>
      '只统计这台电脑经 Myntra 走的流量，统计不到其他设备，也和服务商自己的计费口径不同（有的上下行都算，有的按双倍算）。';

  @override
  String get homeTipPurpose =>
      'Myntra 是为跑 AI agent 的电脑设计的：连接期间，所有连接要么走代理，要么被直接拦下，agent 和其他程序都绕不过去。';

  @override
  String homeTipPurposeLanBlocked(String purpose) {
    return '$purpose局域网设备默认也会被拦下，比如路由器后台、NAS 和共享文件夹、打印机、投屏和 AirPlay。要用的话，在「设置」→「常规」的局域网白名单里添加，那里写了该加什么。';
  }

  @override
  String homeTipPurposeWithWsl(String purpose) {
    return '${purpose}WSL 2 也受同样的保护：它的网络由 Windows 代为收发，所以在 WSL 里 ping 不通。';
  }

  @override
  String homeTipPurposeWslOutdated(String purpose) {
    return '$purpose不过这台电脑上的 WSL 版本太旧，不在保护范围内：用 wsl --update 更新之前，WSL 2 里的程序可以绕过保护。';
  }

  @override
  String get homeTipRouting =>
      '全局：所有流量都强制走代理。\n国内直连：本地应用走你本地的网络，比如微信、KakaoTalk、Naver，俄罗斯的 VK、Yandex，伊朗的 Rubika、Digikala；其他的都走代理。';

  @override
  String get homeTipServers => '粘贴分享链接添加服务器，或者在「订阅」里导入订阅。点一下就切换。';

  @override
  String get homeTipNext => '下一条';

  @override
  String get homeTipSkip => '跳过';

  @override
  String get homeTipDone => '知道了';

  @override
  String get showHomeTipsAgain => '重新显示新手提示';

  @override
  String get panelServers => '服务器';

  @override
  String get mintyxPanel => 'Mintyx 面板';

  @override
  String get addPanelServer => '添加 Mintyx 面板';

  @override
  String get addPanelServerHint => '粘贴面板给出的连接码，或填写面板地址和 API 令牌。';

  @override
  String get panelNameHint => '名称（可选）';

  @override
  String get panelAddressHint => '地址，https://…';

  @override
  String get panelTokenHint => 'API 令牌，mtx_…';

  @override
  String panelPinnedCertificate(String fingerprint) {
    return '已固定证书，SHA-256：$fingerprint';
  }

  @override
  String get panelPlainHttpWarning => '明文 HTTP：令牌和面板返回的内容都不加密传输。';

  @override
  String get panelTrustCertificate => '信任这个证书？';

  @override
  String panelTrustCertificateDesc(String host, String fingerprint) {
    return '系统不信任 $host 的证书。只有在这个 SHA-256 指纹与你服务器上的一致时才信任它：\n\n$fingerprint';
  }

  @override
  String get trust => '信任';

  @override
  String get panelReplaceCertificate => '替换证书？';

  @override
  String panelReplaceCertificateDesc(String name, String current, String next) {
    return '面板“$name”添加时用的是另一个证书。只有你自己更换了面板的证书时才替换，否则可能有人在拦截连接。\n\n现在：$current\n替换为：$next';
  }

  @override
  String get panelSystemTrust => '系统信任的任意证书';

  @override
  String get panelLinkNotPanel => '这不是 Mintyx 面板的连接码';

  @override
  String get panelLinkInvalidUrl => '请填写面板的 http:// 或 https:// 地址';

  @override
  String get panelLinkInvalidToken => 'API 令牌以 mtx_ 开头';

  @override
  String get panelLinkInvalidFingerprint => '证书指纹应为 64 位十六进制字符';

  @override
  String get panelCertificateChanged => '面板的证书与添加时的不同。如果证书已更新，请用新的连接码重新添加。';

  @override
  String get panelCertificateUntrusted => '面板的证书不受信任';

  @override
  String get panelNotMintyx => '这个地址上没有 Mintyx 面板应答';

  @override
  String get panelUnauthorized => '面板拒绝了令牌，它可能已被撤销';

  @override
  String get panelReadOnly => '这个令牌只读，不能做修改';

  @override
  String get panelRateLimited => '请求过于频繁，请稍后再试';

  @override
  String panelRequestFailed(int status) {
    return '面板拒绝了请求（HTTP $status）';
  }

  @override
  String get panelTokenMissing => '这台设备上已没有这个面板的令牌，请重新添加';

  @override
  String get panelSecretStoreFailed => '无法使用系统的凭据存储';

  @override
  String get panelUnreachable => '无法连接';

  @override
  String get panelNeedsPairing => '需要重新配对';

  @override
  String panelNeedsPairingSsh(String host, String port) {
    return '打开 Mintyx 部署器，连上这台服务器（地址 $host，SSH 端口 $port），客户端选 Myntra，勾上「只重新配对」，点「开始部署」。服务器上的账号和线路不会被改动。';
  }

  @override
  String get mintyxGetDeployer => '下载 Mintyx 部署器';

  @override
  String get panelRepairTerminal => '会用终端的话，也可以在这台电脑上运行下面的命令：';

  @override
  String get panelNeedsPairingDirect => '在面板里生成新的连接码，然后重新添加这台服务器。';

  @override
  String get panelConnectionConnected => '已连接';

  @override
  String get panelConnectionReconnecting => '正在重新连接';

  @override
  String get panelConnectionDisconnected => '已断开';

  @override
  String get panelConnectionReconnect => '重新连接';

  @override
  String get panelConnectionLastError => '最近的错误';

  @override
  String panelRestoreAdded(int count) {
    return '加回了 $count 台服务器。';
  }

  @override
  String panelRestoreRefilled(int count) {
    return '这台电脑上已有的 $count 台服务器缺少配对，已从备份补上。';
  }

  @override
  String panelRestoreReplaced(int count) {
    return '这台电脑上已有的 $count 台服务器原来的配对已经不能用了，已换成备份里的。';
  }

  @override
  String panelRestoreWorking(int count) {
    return '其中 $count 台可以连接。';
  }

  @override
  String panelRestoreKept(int count) {
    return '$count 台服务器这台电脑上已经有了，保持原样。';
  }

  @override
  String get panelRestoreNewer =>
      '这份备份里的服务器来自更高版本的 Myntra，这次没有恢复。请先更新 Myntra，再恢复一次。';

  @override
  String get panelRestoreUnreadable => '这份备份里的服务器配对有一部分读不出来，没有恢复。';

  @override
  String get xrayRunning => 'Xray 运行中';

  @override
  String get xrayStopped => 'Xray 已停止';

  @override
  String get panelXrayRestartingOften => 'Xray 频繁重启';

  @override
  String panelServerLinesIssue(String verdict, String lines) {
    return '$verdict：$lines';
  }

  @override
  String panelServersOk(int count) {
    return '$count 台正常';
  }

  @override
  String panelServersNeedAttention(int count) {
    return '$count 台需要注意';
  }

  @override
  String get panelUngrouped => '未分组';

  @override
  String get panelMoveToGroup => '移到分组';

  @override
  String get panelNewGroup => '新分组…';

  @override
  String get panelGroupName => '分组名称';

  @override
  String get panelRemoveFromGroup => '移出分组';

  @override
  String get panelAllVisitors => '所有访客';

  @override
  String get panelAllVisitorsEmpty => '这里没有访客';

  @override
  String get panelAllServers => '全部服务器';

  @override
  String get panelGroups => '分组';

  @override
  String get panelSortLastActive => '最近活跃';

  @override
  String get panelSortUsage => '用量';

  @override
  String panelVisitorLastActive(String time) {
    return '最近活跃：$time';
  }

  @override
  String get panelLastActiveNever => '从未';

  @override
  String get panelHost => '主机';

  @override
  String get panelHostUptime => '运行时长';

  @override
  String panelHostUptimeDays(int days, int hours) {
    return '$days 天 $hours 小时';
  }

  @override
  String panelHostUptimeHours(int hours, int minutes) {
    return '$hours 小时 $minutes 分钟';
  }

  @override
  String panelHostUptimeMinutes(int minutes) {
    return '$minutes 分钟';
  }

  @override
  String get panelHostLoad => '负载';

  @override
  String panelHostCpus(int count) {
    return '$count 核';
  }

  @override
  String get panelHostMemory => '内存';

  @override
  String panelHostMemoryValue(String available, String total) {
    return '可用 $available / 共 $total';
  }

  @override
  String panelHostDisk(String mount) {
    return '硬盘 $mount';
  }

  @override
  String get panelHostDisks => '硬盘';

  @override
  String panelHostDiskValue(String free, String total) {
    return '剩余 $free / 共 $total';
  }

  @override
  String get panelOverviewAllGood => '一切正常';

  @override
  String panelOverviewNeedsAttention(int count) {
    return '$count 项需要注意';
  }

  @override
  String get panelOverviewXrayDown => 'Xray 没有在运行';

  @override
  String get panelOverviewStopped => '已停止';

  @override
  String get panelOverviewNotFound => '找不到程序';

  @override
  String get panelOverviewXrayStoppedDetail => 'Xray 重新运行之前，所有线路都用不了。';

  @override
  String get panelOverviewXrayMissingDetail => '重新运行一次部署程序就会装上。';

  @override
  String panelOverviewXrayRestarts(int count) {
    return '过去一小时重启了 $count 次';
  }

  @override
  String get panelOverviewCaddyMissing => '没有安装 Caddy';

  @override
  String panelOverviewFirewallClosed(int count) {
    return '防火墙挡住了 $count 条线路';
  }

  @override
  String panelOverviewFirewallUnknown(int count) {
    return '$count 条线路的端口可能要自己放行';
  }

  @override
  String get panelOverviewSshPassword => 'SSH 还能用密码登录';

  @override
  String get panelOverviewSshPasswordDetail => '网上一直有程序在自动猜密码，改用密钥登录后就猜不进来了。';

  @override
  String panelOverviewLinesOn(int chained) {
    return '已启用 · 经出口 $chained';
  }

  @override
  String get panelHostUnavailable => '读不到';

  @override
  String panelHostDiskFull(String mount) {
    return '硬盘 $mount 快满了';
  }

  @override
  String panelHostDiskLow(String mount) {
    return '硬盘 $mount 空间不多';
  }

  @override
  String get panelHostMemoryOut => '内存快用完了';

  @override
  String get panelHostMemoryLow => '可用内存不多';

  @override
  String get panelHostLoadHigh => '负载较高';

  @override
  String get panelHostDiskFullHint =>
      '硬盘快满了。在服务器上运行 journalctl --vacuum-size=100M 可以清掉旧日志。';

  @override
  String get panelHostMemoryOutHint =>
      '内存快用完了。装上「应用」里的 htop 能看到谁在占用，加 swap 也有帮助。';

  @override
  String get panelActivityMonitor => '活动监视器';

  @override
  String panelLinesCount(int count) {
    return '$count 条线路';
  }

  @override
  String panelVisitorsCount(int count) {
    return '$count 位访客';
  }

  @override
  String get panelLines => '线路';

  @override
  String get panelVisitors => '访客';

  @override
  String get restartXray => '重启 Xray';

  @override
  String get restartXrayTip => 'Xray 重启期间，经过这台服务器的连接会断开。';

  @override
  String get openInBrowser => '在浏览器中打开';

  @override
  String get refresh => '刷新';

  @override
  String removePanelServerTip(String name) {
    return '移除 $name？这台设备上的令牌会一并删除，面板本身不受影响。';
  }

  @override
  String get importAsProfile => '导入为订阅';

  @override
  String importVisitorTip(String name) {
    return '把 $name 的订阅添加到订阅列表？';
  }

  @override
  String get profileAlreadyAdded => '已在订阅列表中';

  @override
  String get visitorQuotaReached => '流量已用尽';

  @override
  String get visitorExpired => '已到期';

  @override
  String panelUsage(String used, String quota) {
    return '已用 $used / $quota';
  }

  @override
  String get panelUnsupported => '目前只能在 Windows 和 macOS 上管理 Mintyx 面板';

  @override
  String get panelOutdated => '这台服务器上的 Mintyx 版本较旧，更新后才能在 Myntra 里开关线路';

  @override
  String get panelListSaveFailed => '服务器列表保存失败';

  @override
  String get panelLineMissing => '面板上已经没有这条线路';

  @override
  String panelLineRefused(String message) {
    return '面板无法更改这条线路：$message';
  }

  @override
  String get panelManualConnect => '手动直连已公开的面板';

  @override
  String panelServerAdded(String name) {
    return '已添加服务器 $name';
  }

  @override
  String get panelSshHostKeyChanged =>
      '服务器 SSH 主机密钥与配对时不同，已拒绝连接。请用 mintyx-deploy 重新配对。';

  @override
  String get panelSshAuthFailed => 'SSH 密钥认证被服务器拒绝，请重新配对';

  @override
  String get panelSshChannelFailed => '无法通过 SSH 隧道连到服务器上的面板';

  @override
  String get panelSshConnectFailed => '无法建立到服务器的 SSH 连接';

  @override
  String get panelSshKeyInvalid => '这台设备上保存的 SSH 密钥无效，请重新配对';

  @override
  String get refreshSubscription => '刷新本地订阅';

  @override
  String get refreshSubscriptions => '刷新全部本地订阅';

  @override
  String refreshVisitorTip(String name) {
    return '通过隧道重新拉取 $name 的订阅内容？';
  }

  @override
  String get subscriptionRefreshed => '已刷新本地订阅';

  @override
  String panelNotApplied(String message) {
    return '已保存，但 Xray 应用新配置失败：$message';
  }

  @override
  String get panelPortTaken => '这个端口已被占用，换一个试试';

  @override
  String get panelNameTaken => '这个名字已经用过了';

  @override
  String get panelSecretTaken => '别的访客已经在用这个 UUID；是自动生成的话请重试';

  @override
  String get panelHy2SecretTaken =>
      '另一个访客已经在用这个 Hysteria2 密码（Hysteria2 只靠密码区分访客）';

  @override
  String get panelSubTokenTaken => '订阅令牌与已有访客重复，请重试';

  @override
  String get panelNoCaddy => '这台服务器没有装 Naive 线路需要的 Caddy。重新运行一次部署程序就会装上。';

  @override
  String get panelCertNoAddress => '这个域名还没有解析记录。先在域名服务商那里把它解析到服务器的 IP，等几分钟再试。';

  @override
  String get panelCertElsewhere =>
      '这个域名没有解析到这台服务器。检查解析记录；开着 Cloudflare 一类的 CDN 代理时，先把这个域名的代理关掉。';

  @override
  String get panelCertPort80Busy =>
      '服务器的 80 端口被别的程序占着，申请证书要用它。先停掉占着 80 端口的程序，比如自己装的 Nginx 或 Caddy。';

  @override
  String get panelCertUnreachable =>
      'Let\'s Encrypt 从外面连不上服务器的 80 端口。面板已经在 ufw / firewalld 里放行了它，请到云服务商的控制台，在安全组（云防火墙）里也放行 80/tcp。';

  @override
  String get panelCertWrongAnswer =>
      'Let\'s Encrypt 访问这个域名的 80 端口时，响应的不是这台面板。检查域名是不是还指向别的服务器，或者前面有 CDN。';

  @override
  String get panelCertRateLimited =>
      '申请得太频繁，Let\'s Encrypt 暂时不给这个域名发证书了。过一段时间（通常一小时）再试。';

  @override
  String get panelCertCaUnreachable => '服务器连不上 Let\'s Encrypt，稍后再试。';

  @override
  String panelCertCaRefused(String message) {
    return 'Let\'s Encrypt 没有给这个域名发证书（$message）';
  }

  @override
  String panelInvalid(String message) {
    return '填写的内容有误（$message）';
  }

  @override
  String get panelNotFound => '要操作的对象已不存在';

  @override
  String get panelInternalError => '面板内部出错';

  @override
  String get panelManage => '管理';

  @override
  String get panelExitsAndRouting => '出口与走向';

  @override
  String get panelRules => '分流规则';

  @override
  String get panelReach => '中国大陆连通性';

  @override
  String get panelAttacks => '攻击记录';

  @override
  String get panelApps => '应用';

  @override
  String get panelAudit => '操作记录';

  @override
  String get panelEngineLogs => 'Xray 日志';

  @override
  String get panelSettingsTitle => '面板设置';

  @override
  String get panelAddLine => '新建线路';

  @override
  String get panelAddVisitor => '新建访客';

  @override
  String get panelDesktopWindow => '窗口';

  @override
  String get panelDesktopZoom => '缩放';

  @override
  String get panelDesktopNextWindow => '下一个窗口';

  @override
  String get panelDesktopTileWindows => '显示全部窗口';

  @override
  String get panelAppCenter => '应用中心';

  @override
  String get panelQuickOpen => '快速打开';

  @override
  String get panelQuickOpenHint => '前往页面、线路、访客或服务器';

  @override
  String get panelQuickOpenSections => '板块';

  @override
  String get panelQuickOpenManagement => '管理功能';

  @override
  String get xrayNotFound => '找不到 Xray 程序';

  @override
  String get panelCaddyMissing => '未安装';

  @override
  String get panelCaddyIdle => '未运行：没有开启的 Naive 线路';

  @override
  String panelStartedAt(String time) {
    return '面板启动于 $time';
  }

  @override
  String get panelSshPasswordWarning =>
      '这台服务器的 SSH 还能用密码登录。网上一直有程序在自动猜密码，改用密钥登录后就猜不进来了。';

  @override
  String get panelSshKeyGuide => '看看怎么改';

  @override
  String get panelAccount => '账号与安全';

  @override
  String get panelLoadFailed => '加载失败';

  @override
  String get panelFeatureOutdated =>
      '这台服务器上的 Mintyx 版本较旧，还没有这项功能。更新 Mintyx 后再试。';

  @override
  String panelLinesSummary(int total, int enabled, int chained) {
    return '$total 条 · 已启用 $enabled · 经出口 $chained';
  }

  @override
  String get panelLinesEmpty => '还没有线路。先建一条，再给访客分享。';

  @override
  String get panelVisitorsEmpty => '还没有访客。新建一个，然后把订阅发给对方。';

  @override
  String panelLinesFirewallUnknown(String rules) {
    return '面板没认出服务器的防火墙（没有开着的 ufw 或 firewalld，可能用的是自己写的 nftables 规则），所以没有替你放行端口。服务器有防火墙的话，请自己放行：$rules。';
  }

  @override
  String panelLinesFirewallClosed(String rules) {
    return '服务器防火墙没有放行这些端口：$rules。可能是放行失败了（见操作记录），或线路是以前建的。请自己放行，或者打开线路点一次保存，让面板去放行。';
  }

  @override
  String get panelLineNew => '新建线路';

  @override
  String get panelLineEdit => '编辑线路';

  @override
  String get panelLineType => '线路类型';

  @override
  String get panelLineTypeLocked => '线路类型建好后不能再改。';

  @override
  String get panelLineForward => '端口转发';

  @override
  String get panelLineRealityDesc => '最省心的选择：不需要域名和证书，伪装成访问一个大网站。';

  @override
  String get panelLineXhttpDesc => '走普通 HTTPS，可以放在 CDN 后面，需要一个域名。';

  @override
  String get panelLineHysteria2Desc => '基于 UDP，网络差时更快；需要域名和证书。';

  @override
  String get panelLineNaiveDesc =>
      '走 HTTPS，客户端连接的方式和 Chrome 浏览器完全一样，看起来就是在浏览网页；需要域名和证书。';

  @override
  String get panelLineForwardDesc =>
      '把这个端口收到的流量原样转给另一台机器的端口，比如从这台服务器的公网 IP 访问一台不对外开放的服务。没有访客和订阅。';

  @override
  String get panelLineRegion => '服务器所在地区';

  @override
  String get panelLineRegionHelp =>
      '这台服务器在哪里，面板就从当地的大站里挑一个响应最快的当伪装网站，可能要等上一分钟。';

  @override
  String get panelRegionAuto => '不确定（自动选择）';

  @override
  String get panelRegionJp => '日本';

  @override
  String get panelRegionKr => '韩国';

  @override
  String get panelRegionHk => '香港';

  @override
  String get panelRegionTw => '台湾';

  @override
  String get panelRegionSg => '新加坡';

  @override
  String get panelRegionUs => '美国';

  @override
  String get panelRegionEu => '欧洲';

  @override
  String get panelRegionOther => '其他地区';

  @override
  String get panelLinePortInvalid => '端口要在 1 到 65535 之间';

  @override
  String get panelLineHost => '连接地址';

  @override
  String get panelLineHostHelp => '连接地址是客户端连这条线路用的域名或 IP，留空就用面板设置里的公共地址。';

  @override
  String get panelLineAdvanced => '高级设置';

  @override
  String get panelLineListen => '监听地址';

  @override
  String get panelLineListenAll => '所有地址';

  @override
  String get panelLineListenHelp =>
      '填了监听地址，线路就只在服务器的这个 IP 上接受连接，比如只填本机的公网 IPv4，就不会监听 IPv6；要填网卡上的地址（云主机在 NAT 后面时填内网地址）。';

  @override
  String get panelLineRealityPortHelp =>
      'REALITY 默认用 443 端口。443 被别的程序占着时，保存后面板会停掉那个程序（系统服务会被停用、不再开机自启），并记入操作记录。';

  @override
  String get panelLineRealityPortRisk =>
      '不是 443：在少见的端口上跑一个冒充大网站的 TLS 服务比较显眼，更容易被识别和封锁。只在 443 已经给了别的线路，或者这条线路只给自己的中转连时这样用。';

  @override
  String get panelLineEnabled => '启用这条线路';

  @override
  String get panelLineCoverSite => '伪装网站';

  @override
  String get panelLineServerNamesHelp =>
      '别人看到你的设备在访问伪装网站。填一个离服务器近、支持 TLS 1.3 和 HTTP/2 的大站域名，不必是你自己的；多个用逗号分开，分享链接用第一个。';

  @override
  String get panelLineTargetKind => '认不出的连接交给';

  @override
  String get panelLineTargetSite => '一个网站';

  @override
  String panelLineTargetNaive(String name, String domain) {
    return '本机的 Naive 线路「$name」（$domain）';
  }

  @override
  String get panelLineTargetNaiveHelp =>
      '交给 Naive 线路时，两条线路共用这个端口：Naive 线路改为只在本机监听，它的访客连这条线路的端口，分享链接和订阅会自动改好。伪装网站要包含 Naive 线路的域名。';

  @override
  String get panelLineTarget => '转发目标';

  @override
  String get panelLineTargetHelp =>
      '不是你的设备的连接，会被原样转给转发目标，让服务器看起来就是那个网站；通常填「伪装网站:443」。';

  @override
  String get panelLineShortIds => '短 ID';

  @override
  String get panelLineShortIdHelp => '短 ID 已自动生成，一般不用改；多个用逗号分开，分享链接用第一个。';

  @override
  String get panelLineShortIdInvalid => '短 ID 是最多 16 位、位数为偶数的十六进制数';

  @override
  String get panelLineAllowNoShortId => '也接受不带短 ID 的客户端';

  @override
  String get panelLineGenerate => '自动生成';

  @override
  String get panelKeepCurrent => '保持不变';

  @override
  String get panelLinePrivateKeyHelp =>
      '私钥空着会自动生成一对密钥。从别的面板搬线路时，填原来的私钥（xray x25519 打印的那串），公钥会自动算出来，客户端不用改。';

  @override
  String get panelLinePrivateKeyHelpEdit => '私钥空着保持现在的密钥；填了就换成这个私钥，公钥跟着变。';

  @override
  String get panelLinePublicKeyPending => '保存时自动生成';

  @override
  String get panelLineSecurity => '加密方式';

  @override
  String get panelLineSecurityTls => '本机 HTTPS（直连）';

  @override
  String get panelLineSecurityNone => '交给 CDN（套 CDN 时选）';

  @override
  String get panelLineSecurityHelp =>
      '如果域名开了 Cloudflare 这类 CDN 代理，加密方式选「交给 CDN」：HTTPS 由 CDN 负责，本机只收普通 HTTP。没用 CDN 就选「本机 HTTPS」，并填写证书。';

  @override
  String get panelLineCertFile => '证书文件路径';

  @override
  String get panelLineKeyFile => '私钥文件路径';

  @override
  String get panelLinePath => '路径';

  @override
  String get panelLineObfsPassword => '混淆密码';

  @override
  String get panelLineObfsHelp =>
      '设置混淆密码后，流量看起来不再像 Hysteria2，可以应付按特征封锁 UDP 的网络。留空表示不混淆，分享链接会自动带上它。';

  @override
  String get panelLineCoverHelp =>
      '没带正确账号的访问（比如有人直接用浏览器打开这个地址）看到的是伪装网站。填 https:// 开头、只到域名的网址，例如 https://www.example.com。留空则显示一个空页面。';

  @override
  String get panelLineForwardHost => '目标地址';

  @override
  String get panelLineForwardPort => '目标端口';

  @override
  String get panelLineForwardNetwork => '传输协议';

  @override
  String get panelLineForwardSources => '只允许这些来源';

  @override
  String get panelLineForwardHostHelp =>
      '目标地址填目标机器的 IP 或域名，在服务器所在内网也可以；不能填 127.0.0.1、localhost 这类本机地址：那会把只在本机监听的服务（比如 Xray 的管理接口）开到公网。';

  @override
  String get panelLineForwardNetworkHelp =>
      '一条线路只转一种传输协议；TCP 和 UDP 都要转就再建一条，端口号可以相同。';

  @override
  String get panelLineForwardSourcesHelp =>
      '只允许这些 IP 或网段（比如 203.0.113.0/24）使用这个端口，每行一个或用逗号分开，最多 64 个；别的地址连上来会被直接断开。留空则谁都能用这个端口。';

  @override
  String get panelLineCoverCdn => '伪装网站在 CDN 后面，已去掉 CDN 的响应头：别人访问这条线路时看不出是反代。';

  @override
  String panelLineCoverCdnNamed(String cdn) {
    return '伪装网站在 $cdn 后面，已去掉 $cdn 的响应头：别人访问这条线路时看不出是反代。';
  }

  @override
  String panelLineDeleteTip(String name) {
    return '删除线路「$name」？访客的分享链接和订阅里会去掉这条线路，正通过它连接的设备会立刻断开。';
  }

  @override
  String panelLineDeleteForwardTip(String name) {
    return '删除端口转发「$name」？这个端口会立刻停止转发，经过它的连接会断开。';
  }

  @override
  String panelLineViaExit(String name) {
    return '经出口「$name」出网';
  }

  @override
  String panelLineFirewallClosed(String rule) {
    return '服务器防火墙没有放行 $rule。请自己放行，或者打开线路保存一次，让面板去放行。';
  }

  @override
  String panelLineFirewallUnknown(String rule) {
    return '面板没认出服务器的防火墙，没有替你放行 $rule。服务器有防火墙的话，请自己放行。';
  }

  @override
  String panelLineSources(int count) {
    return '限 $count 个来源';
  }

  @override
  String panelLineNaiveFront(String name, String port) {
    return '经 REALITY 线路「$name」的 $port 端口对外';
  }

  @override
  String panelLineNaiveFrontOff(String name) {
    return 'REALITY 线路「$name」已停用，这条线路暂时连不上';
  }

  @override
  String get panelLineNameHelp => '名称是给自己看的，比如「东京直连」。';

  @override
  String get panelLinePortHelp => '已自动挑了一个空闲端口。服务器防火墙要放行它。';

  @override
  String get panelLinePortHelpNaive =>
      '已自动挑了一个空闲端口（443 留给 REALITY）。服务器防火墙要放行这个 TCP 端口。';

  @override
  String get panelLinePortHelpForward =>
      '这台服务器上接收流量的端口，已自动挑了一个空闲的。面板会按下面选的 TCP 或 UDP 在防火墙放行它。';

  @override
  String get panelLineXhttpDomainHelp => '域名要指向这台服务器（或 CDN）。';

  @override
  String get panelLinePathHelp => '路径是请求走的网址路径，已随机生成，一般不用改。';

  @override
  String get panelLineCertHelp => '填服务器上证书文件（fullchain）和配套私钥文件的完整路径。';

  @override
  String get panelLineCertSource => '证书';

  @override
  String get panelLineCertAuto => '自动申请';

  @override
  String get panelLineCertFiles => '服务器上的证书文件';

  @override
  String get panelLineCertAutoHelp =>
      '保存时面板先确认域名解析到了这台服务器，再用 80 端口向 Let\'s Encrypt 申请证书，大约要半分钟，到期前自动续签。云服务商如果有安全组，要在那里放行 TCP 80。选这一项即表示同意 Let\'s Encrypt 的订户协议。';

  @override
  String get panelLineHysteria2DomainHelp => '域名是证书对应的域名，客户端用它校验服务器。';

  @override
  String get panelLineNaiveDomainHelp =>
      '域名要指向这台服务器，并和证书对得上。客户端用它连接并校验服务器，所以这类线路不另填连接地址。';

  @override
  String get panelLineCreated => '线路已建好';

  @override
  String get panelLineCreatedUseHere => '线路已建好。点按可在这台电脑上使用这条线路。';

  @override
  String get panelLineUseHere => '在这台电脑上使用这条线路';

  @override
  String panelLineUsedHere(String name) {
    return '已把「$name」加到首页的服务器里';
  }

  @override
  String panelLineAlreadyHere(String name) {
    return '「$name」已经在首页的服务器里了';
  }

  @override
  String get panelLineHereNoVisitor =>
      '这台服务器上没有叫「Myntra」的访客，取不到这条线路的链接。在「访客」里新建一个叫 Myntra 的访客，再试一次。';

  @override
  String panelLineHereNotAllowed(String name) {
    return '访客「Myntra」的可用线路里没有「$name」。在「访客」里把这条线路加进它的可用线路，再试一次。';
  }

  @override
  String panelLineHereNoLink(String name) {
    return '「$name」没有 Myntra 能用的分享链接。端口转发和已停用的线路都没有分享链接。';
  }

  @override
  String get panelLineSaved => '线路已保存';

  @override
  String get panelLineDeleted => '线路已删除';

  @override
  String panelLineFrontedDelete(String name) {
    return 'REALITY 线路「$name」把认不出的连接交给这条线路。先把它的「认不出的连接交给」改成别的，再删除这条线路。';
  }

  @override
  String panelLineFrontedDisable(String name) {
    return 'REALITY 线路「$name」正把认不出的连接交给这条线路。先停用它，或把它的「认不出的连接交给」改成别的，才能停用这条线路。';
  }

  @override
  String panelLineFrontedDomain(String name, String domain) {
    return 'REALITY 线路「$name」把连接交给这条线路，但它的伪装网站里没有 $domain。先把这个域名加进它的伪装网站。';
  }

  @override
  String get panelLineNaiveRecheck => '点按可重新检查。';

  @override
  String get panelLineRegionReplaces => '换地区会重新挑选，并替换下面的伪装网站和转发目标。';

  @override
  String get panelVisitorActive => '正常';

  @override
  String get panelVisitorPausedByYou => '已手动停用';

  @override
  String get panelVisitorOn => '启用';

  @override
  String get panelVisitorNearQuota => '流量快用完';

  @override
  String get panelVisitorNearExpiry => '快到期';

  @override
  String get panelVisitorEnableHint => '因流量用完或到期而停用的访客，续期或清零流量后会自动恢复。';

  @override
  String panelVisitorUsageUnlimited(String used) {
    return '$used，不限量';
  }

  @override
  String get panelVisitorResetDay => '流量每月重置';

  @override
  String panelVisitorNextReset(String date) {
    return '$date 重置流量';
  }

  @override
  String get panelVisitorResetDayNever => '不重置';

  @override
  String panelVisitorResetDayOption(int day) {
    return '每月 $day 号';
  }

  @override
  String get panelVisitorExpiry => '到期时间';

  @override
  String get panelVisitorNever => '永不';

  @override
  String get panelVisitorEndsToday => '今天到期';

  @override
  String get panelVisitorExit => '出口';

  @override
  String get panelVisitorExitLine => '跟线路走（默认）';

  @override
  String get panelVisitorExitHelp =>
      '这个访客的流量在每条线路上都走这个出口，优先于线路自己的出口；分流规则里命中的规则仍然优先。';

  @override
  String get panelVisitorLines => '可用线路';

  @override
  String get panelVisitorLinesAll => '所有线路（以后新建的也算）';

  @override
  String get panelVisitorLinesSome => '只用指定线路';

  @override
  String get panelVisitorLinesHelp => '选了指定线路，这个访客只出现在这些线路的入口上，分享链接和订阅里也只有它们。';

  @override
  String get panelVisitorLinesGone => '原来给他的线路都被删了，现在哪条线路也用不了。重新选几条，或者改成所有线路。';

  @override
  String get panelVisitorNoLines => '可用线路都被删了，现在连不上';

  @override
  String get panelVisitorPickLine => '至少选一条线路';

  @override
  String get panelVisitorCreatedAt => '创建时间';

  @override
  String get panelVisitorSubscriptions => '订阅地址';

  @override
  String get panelVisitorSubscriptionsHint =>
      '推荐用订阅：在客户端里添加一次，以后线路变化会自动更新。点按即可复制。';

  @override
  String get panelVisitorFormatLinks => '通用（多数客户端）';

  @override
  String get panelVisitorFormatMyntra => 'Myntra（含 Naive）';

  @override
  String panelVisitorOmitted(String line, String reason) {
    return '未包含 $line：$reason';
  }

  @override
  String get panelVisitorLinks => '单条线路链接';

  @override
  String get panelVisitorLinksHint => '只想导入某一条线路时用。点按即可复制。';

  @override
  String get panelVisitorNoLinks => '目前没有可用的线路。';

  @override
  String get panelVisitorRemoteLines => '其他服务器上的线路';

  @override
  String get panelVisitorRemoteHint =>
      '在另一台服务器的面板里给这位访客建好线路，把那台服务器给出的分享链接贴到这里。这位访客的订阅会同时包含本机和这些线路，换服务器时不用重新导入。';

  @override
  String get panelVisitorRemoteBalanceHint =>
      'Clash Meta / mihomo 订阅会把所有线路放进「Load Balance」组并默认使用它：同一个网站固定走同一台服务器，连不上的服务器自动跳过。通用订阅只是把这些线路一起放进去。';

  @override
  String get panelVisitorRemoteEmpty => '还没有合并其他服务器的线路。';

  @override
  String get panelVisitorRemoteAdd => '添加线路';

  @override
  String get panelVisitorRemoteEdit => '编辑线路';

  @override
  String get panelVisitorRemoteAdded => '已加入订阅';

  @override
  String panelVisitorRemoteDeleteTip(String name) {
    return '从订阅里去掉「$name」？';
  }

  @override
  String get panelVisitorRemoteDeleted => '已从订阅里去掉';

  @override
  String get panelVisitorRemoteLink => '分享链接';

  @override
  String get panelVisitorRemoteLinkHelp =>
      '支持 VLESS + REALITY、VLESS + XHTTP（TLS）、Hysteria2，也就是 Mintyx 面板建的三种线路。编辑时空着则保留原来的链接。';

  @override
  String get panelVisitorRemoteLinkRequired => '请粘贴另一台服务器给这位访客的分享链接';

  @override
  String get panelVisitorRemoteNameHelp => '名称不填就用链接 # 后面的备注。';

  @override
  String get panelVisitorResetTraffic => '清零流量';

  @override
  String panelVisitorResetTip(String name) {
    return '把「$name」的已用流量清零？';
  }

  @override
  String get panelVisitorResetDone => '流量已清零';

  @override
  String get panelVisitorRotate => '更换密钥';

  @override
  String panelVisitorRotateTitle(String name) {
    return '更换「$name」的密钥？';
  }

  @override
  String get panelVisitorRotateTip =>
      '旧的分享链接和订阅地址会立刻失效，对方需要重新导入新的。适合设备丢失或链接泄露时使用。';

  @override
  String get panelVisitorRotateDone => '密钥已更换，请把新链接发给对方';

  @override
  String panelVisitorDeleteTip(String name) {
    return '删除访客「$name」？对方的设备将无法再连接。';
  }

  @override
  String get panelVisitorDeleted => '访客已删除';

  @override
  String get panelVisitorNew => '新建访客';

  @override
  String get panelVisitorEdit => '编辑访客';

  @override
  String get panelVisitorCreateDone => '访客已建好';

  @override
  String get panelVisitorSaved => '已保存';

  @override
  String get panelVisitorNameHint => '比如：妈妈的手机';

  @override
  String get panelVisitorQuotaGb => '流量上限（GB）';

  @override
  String get panelVisitorUnlimited => '不限';

  @override
  String get panelVisitorQuotaHelp => '空着或填 0 表示不限。用完后自动停用。';

  @override
  String get panelVisitorResetDayHelp =>
      '到这一天的 0 点（按面板设置里的时区），已用流量清零，因流量用完而停用的会自动恢复。没有这一天的月份按月底算。';

  @override
  String get panelVisitorExpiryHelp => '格式为 YYYY-MM-DD。到期当天结束后自动停用；空着表示永不到期。';

  @override
  String get panelVisitorExpiryInvalid => '请按 YYYY-MM-DD 填写日期';

  @override
  String get panelVisitorExpiryPast => '这个日期已经过了';

  @override
  String get panelVisitorClearExpiry => '改为永不到期';

  @override
  String get panelVisitorQuickExpiry => '快捷选择';

  @override
  String get panelVisitorIn30Days => '30 天后';

  @override
  String get panelVisitorIn1Year => '1 年后';

  @override
  String get panelVisitorCredentials => 'UUID 和 Hysteria2 密码（从别的面板搬过来时用）';

  @override
  String get panelVisitorSecretHelpNew =>
      'UUID 空着会随机生成。从别的面板搬过来时填原来的 UUID，设备上的链接和订阅就不用换。';

  @override
  String get panelVisitorSecretHelpEdit => 'UUID 空着保持不变。换掉以后，这个访客旧的链接和订阅都会失效。';

  @override
  String get panelVisitorSecretInvalid =>
      '要填 UUID，比如 b831381d-6324-4d53-ad4f-8cda48b30811';

  @override
  String get panelVisitorRandom => '随机生成';

  @override
  String get panelVisitorHy2Secret => 'Hysteria2 密码';

  @override
  String get panelVisitorHy2SecretHelp =>
      'Hysteria2 密码空着就用 UUID 当密码。原来的面板给 Hysteria2 单独设了密码时填在这里。';

  @override
  String get panelVisitorHy2SecretHelpSet => 'Hysteria2 密码已单独设置，空着保持不变。';

  @override
  String get panelVisitorHy2SecretInvalid => 'Hysteria2 密码最多 128 个字符，不能有空格';

  @override
  String get panelVisitorHy2SecretRemove => '删掉单独的密码，改用 UUID';

  @override
  String panelVisitorExitNote(String name) {
    return '→ 出口 $name';
  }

  @override
  String panelVisitorLinesNote(String names) {
    return '只能用：$names';
  }

  @override
  String panelVisitorEndedOn(String date) {
    return '$date 已到期';
  }

  @override
  String get panelVisitorAppsTitle => '还没装客户端？';

  @override
  String get panelVisitorAppsHint => '选好设备的系统，装上面任意一个 App（请装最新版），再导入对应的订阅地址。';

  @override
  String get panelVisitorAppsAndroid => '安卓';

  @override
  String panelVisitorAppsUse(String format) {
    return '导入「$format」订阅地址';
  }

  @override
  String get panelVisitorAppsGuide => '去哪下载、怎么导入，看这篇指南';

  @override
  String panelVisitorDeleteProfilesTip(String names) {
    return '同时删除本机订阅里的「$names」？它用的是这个访客的密钥，已经连不上了。';
  }

  @override
  String get panelVisitorRotateDoneHere => '密钥已更换，本机的订阅也已换成新的。请把新链接发给对方';

  @override
  String get panelVisitorRotateDoneStale => '密钥已更换，但本机的订阅没能跟着换：请更新它，或删掉后重新导入';

  @override
  String get panelVisitorRemoteNameHelpEdit =>
      '名称不填时：贴了新链接就用链接 # 后面的备注；没贴新链接就改成「协议 地址」，比如「VLESS 198.51.100.8」。';

  @override
  String get panelVisitorQuotaInvalid => '流量上限请填 GB 数，不要用千位分隔符';

  @override
  String get panelExitList => '出口';

  @override
  String get panelExitAdd => '添加出口';

  @override
  String get panelExitMeasure => '测延迟';

  @override
  String get panelExitEmpty => '还没有出口。点“添加出口”，粘贴另一台服务器的分享链接，再给线路选上它。';

  @override
  String get panelExitShareLink => '分享链接';

  @override
  String get panelExitKindFreedom => '本机网卡';

  @override
  String get panelExitAnyInterface => '默认路由';

  @override
  String get panelExitLatencyUdp => 'UDP 测不了';

  @override
  String get panelExitLatencyLocal => '本机';

  @override
  String get panelExitLatencyInner => '经上一跳';

  @override
  String get panelExitLatencyFailed => '连不上';

  @override
  String get panelExitLatencyMeasuring => '测量中';

  @override
  String panelExitLatencyRtt(int ms) {
    return '从本机连它的 TCP 握手：$ms ms';
  }

  @override
  String get panelExitLatencyLocalHelp => '从本机直接出去，不用测延迟。';

  @override
  String get panelExitLatencyInnerHelp => '这个出口只在别的出口后面用到，本机不直接连它，所以不测。';

  @override
  String panelExitLatencyError(String error) {
    return '连不上：$error';
  }

  @override
  String get panelExitDuplicate => '复制一份';

  @override
  String get panelExitDuplicateHelp => '同一台服务器既想当终点、又想当中间一跳时，复制一份分别连。';

  @override
  String panelExitDuplicated(String name) {
    return '已复制为「$name」';
  }

  @override
  String get panelExitCreated => '出口已添加，给线路选上它就会生效';

  @override
  String get panelExitDelete => '删除出口';

  @override
  String panelExitDeleteTip(String name) {
    return '删除出口「$name」？它保存的设置会一起删掉，要再用只能重新添加。';
  }

  @override
  String get panelExitDeleted => '出口已删除';

  @override
  String get panelExitInUse => '这个出口还在用';

  @override
  String get panelExitUnlinkTip =>
      '仍要删除的话：用它的线路和出口改为直接出网，用它的访客改回跟线路走，兜底改回直连，指向它的分流规则会被停用并改成直连。';

  @override
  String get panelExitDeleteAnyway => '删除并断开';

  @override
  String panelExitEditTitle(String name) {
    return '出口：$name';
  }

  @override
  String get panelExitKind => '类型';

  @override
  String get panelExitLinkHelp =>
      '支持 vless、trojan、hysteria2、ss、socks、wireguard 链接，也可以整段粘贴 WireGuard 配置文件。密钥只存在服务器上，不会再显示出来。';

  @override
  String get panelExitLinkKeep => '留空则保留原来的链接；粘贴新链接会替换它。';

  @override
  String get panelExitLinkRequired => '请粘贴出口服务器的分享链接';

  @override
  String get panelExitPreview => '识别结果';

  @override
  String get panelExitNameHelp => '留空则用链接里 # 后面的备注，没有就自动起名。';

  @override
  String get panelExitRegion => '地区';

  @override
  String get panelExitRegionNone => '不标注';

  @override
  String get panelExitSecurity => '加密';

  @override
  String get panelExitSecurityNone => '无';

  @override
  String get panelExitPinned => '已固定证书';

  @override
  String get panelExitPlaintext => '本机到这个出口之间的流量不加密，只适合同一内网里的机器。';

  @override
  String get panelExitUdp =>
      '走 UDP（Hysteria2、WireGuard）。如果它前面还有一跳，那一跳要能转发 UDP。';

  @override
  String get panelExitWithPsk => '带预共享密钥';

  @override
  String get panelExitWgPasteHint =>
      '手上有 WireGuard 配置文件（[Interface] 开头）的话，切到「分享链接」整段粘贴更省事。';

  @override
  String get panelExitWgEndpoint => '服务器地址（Endpoint）';

  @override
  String get panelExitWgEndpointHelp =>
      '最好填 IP。填域名的话保存时会先解析成 IP 再存：让 Xray 启动时自己解析，WARP 有时会连不上。';

  @override
  String get panelExitWgEndpointRequired => '请填 地址:端口';

  @override
  String get panelExitWgPeerPublicKey => '服务器公钥（PublicKey）';

  @override
  String get panelExitWgKeyRequired => '请填密钥';

  @override
  String get panelExitWgPrivateKey => '私钥（PrivateKey）';

  @override
  String get panelExitWgPrivateKeyHelp => '密钥只存在服务器上，不会再显示出来。';

  @override
  String get panelExitWgPrivateKeyKeep => '留空则保留原来的私钥。';

  @override
  String get panelExitWgAddresses => '本机地址（Address）';

  @override
  String get panelExitWgAddressesHelp =>
      '多个地址用逗号隔开，比如 172.16.0.2/32；只填 IPv4 也可以。';

  @override
  String get panelExitWgAddressesRequired => '至少填一个地址';

  @override
  String get panelExitWgReserved => 'Reserved';

  @override
  String get panelExitWgReservedHelp =>
      'Reserved 连 Cloudflare WARP 时要填：三个数字，或 WARP 给的 client_id。别的服务器留空。';

  @override
  String get panelExitWgReservedBad => '要三个 0 到 255 的数字，比如 12,34,56';

  @override
  String get panelExitWgMtuRange => 'MTU 要在 576 到 9000 之间；留空用 1420';

  @override
  String get panelExitWgKeepAlive => '保活间隔（秒）';

  @override
  String get panelExitWgKeepAliveRange => '保活间隔要在 0 到 65535 秒之间；留空不发保活包';

  @override
  String get panelExitWgPreSharedKey => '预共享密钥（PresharedKey）';

  @override
  String get panelExitWgPskKeep => '已设置；留空则保留';

  @override
  String get panelExitWgRemovePsk => '去掉预共享密钥';

  @override
  String get panelExitFreedomHelp =>
      '不经过别的服务器，从本机另一张网卡或另一个地址出去，比如本机另装的 WARP 网卡。';

  @override
  String get panelExitFreedomInterface => '网卡';

  @override
  String get panelExitFreedomInterfaceHelp =>
      '网卡名，比如 warp0、wg0；留空走默认路由。源地址是用本机哪个 IP 发出去；留空自动选。';

  @override
  String get panelExitFreedomSendThrough => '源地址';

  @override
  String get panelExitFreedomDomainStrategy => '域名解析';

  @override
  String get panelExitFreedomDomainStrategyHelp =>
      '比如 UseIPv4：先在本机把域名解析成 IPv4 再连。开着「出站只用 IPv4」时，不选就自动用 ForceIPv4。';

  @override
  String get panelExitFreedomStrategyDefault => '默认（AsIs，交给系统）';

  @override
  String get panelExitTcpTitle => 'TCP 调优（可选）';

  @override
  String get panelExitTcpHelp => '只在本机直接连这个出口时起作用，它在链里当后一跳时不起作用。不清楚就保持默认。';

  @override
  String get panelExitTcpFastOpen => 'TCP Fast Open';

  @override
  String get panelExitTcpKeepAliveIdle => '保活空闲时间（秒）';

  @override
  String get panelExitTcpKeepAliveInterval => '保活间隔（秒）';

  @override
  String get panelExitTcpSystem => '系统默认';

  @override
  String get panelExitTcpKeepAliveRange => '保活时间要在 1 到 32767 秒之间；留空用系统的设置';

  @override
  String get panelExitTcpCongestion => '拥塞控制';

  @override
  String get panelExitTcpCongestionHelp =>
      'bbr 需要服务器内核支持。内核里没有选中的算法时，连这个出口会全部失败。';

  @override
  String get panelExitRoutingLines => '线路从哪出去';

  @override
  String get panelExitRoutingLinesHelp =>
      '每条线路的流量从这里选的出口出去，再经这个出口的下一跳，直到某一跳直接出网。';

  @override
  String get panelExitRoutingNext => '出口的下一跳';

  @override
  String get panelExitRoutingNextHelp => '设了下一跳的出口会把流量再交给下一跳，一条线路最多经过四个出口。';

  @override
  String get panelExitRoutingDirect => '直接出网';

  @override
  String get panelExitRoutingPending => '未应用';

  @override
  String panelExitRoutingApply(int count) {
    return '应用更改（$count）';
  }

  @override
  String get panelExitRoutingApplyHint => '应用时 Xray 会重启一次，正在用的连接会断开后重连。';

  @override
  String get panelExitRoutingApplied => '已应用，Xray 已按新线路重启';

  @override
  String get panelExitRoutingDiscard => '放弃更改';

  @override
  String panelExitRoutingLoop(String path) {
    return '这样连会绕成一个圈：$path';
  }

  @override
  String panelExitRoutingTooLong(int count) {
    return '一条线路最多经过 $count 个出口';
  }

  @override
  String get panelExitRoutingLeaveTip =>
      '这些走向更改还没有应用。应用时 Xray 会重启一次，正在用的连接会断开后重连。';

  @override
  String get panelExitSaved => '出口已保存';

  @override
  String get panelExitTcpFastOpenHelp =>
      'TCP Fast Open 建立连接时少等一个来回。出口服务器那边也要开着才有效果。';

  @override
  String get panelExitTcpKeepAliveHelp =>
      '保活：连接空闲多久后开始发保活包，之后每隔多久发一次。留空用系统的设置。';

  @override
  String get panelExitRoutingLive => '正在走线路流量';

  @override
  String get panelExitRoutingIdle => '没有线路经过';

  @override
  String panelExitRoutingBroken(String names) {
    return '出口连不上：$names';
  }

  @override
  String get panelRuleAdd => '新建规则';

  @override
  String get panelRuleNew => '新建分流规则';

  @override
  String get panelRuleEdit => '编辑分流规则';

  @override
  String get panelRuleEmpty => '还没有规则，流量按访客和线路的出口走。';

  @override
  String get panelRuleOrderTip =>
      '从上往下，第一条条件全部满足的规则说了算。面板设置里的流量拦截（大陆、BT、IPv6）和内网拦截总是最先生效。';

  @override
  String get panelRuleAnyVisitor => '所有访客';

  @override
  String get panelRuleAnyLine => '所有线路';

  @override
  String get panelRuleVisitorsGone => '限定的访客都已删除，这条不生效';

  @override
  String get panelRuleLinesGone => '限定的线路都已删除，这条不生效';

  @override
  String panelRuleViaLines(String names) {
    return '经 $names';
  }

  @override
  String panelRuleFrom(String list) {
    return '来自 $list';
  }

  @override
  String get panelRuleListSeparator => '、';

  @override
  String get panelRuleDirect => '直连';

  @override
  String get panelRuleBlock => '拦截';

  @override
  String panelRuleToExit(String name) {
    return '出口 $name';
  }

  @override
  String panelRuleDeleteTip(String name) {
    return '删除规则「$name」？它匹配的流量会交给后面的规则处理。';
  }

  @override
  String get panelRuleFallbackTitle => '没有命中规则的流量';

  @override
  String get panelRuleFallback => '兜底出口';

  @override
  String get panelRuleFallbackDirect => '从本机直连';

  @override
  String get panelRuleFallbackTip => '设了自己出口的访客走访客的出口，连了出口的线路走线路的出口，其余的走兜底出口。';

  @override
  String get panelRuleEnabled => '启用';

  @override
  String get panelRuleVisitors => '哪些访客';

  @override
  String get panelRuleLines => '从哪些线路进来';

  @override
  String get panelRuleChosen => '指定';

  @override
  String get panelRulePickVisitor => '至少选一个访客';

  @override
  String get panelRulePickLine => '至少选一条线路';

  @override
  String get panelRuleDomains => '目标域名';

  @override
  String get panelRuleDomainsTip =>
      '每行一个。geosite:openai 是一组域名；domain:example.com 含子域名；full:api.example.com 只匹配这一个；regexp: 后面写正则。只写域名等于 domain:。';

  @override
  String get panelRuleIps => '目标 IP';

  @override
  String get panelRuleIpsTip =>
      '每行一个：IP、网段（如 203.0.113.0/24），或 geoip:telegram 这样的列表。';

  @override
  String get panelRuleSources => '来源 IP';

  @override
  String get panelRuleSourcesTip =>
      '访客连上来时的 IP 或网段，每行一个。Naive 线路上来源总是本机，按来源匹配不到。';

  @override
  String get panelRuleNetwork => '传输';

  @override
  String get panelRuleNetworkAny => '不限';

  @override
  String get panelRuleNetworkBoth => 'TCP 和 UDP';

  @override
  String get panelRuleProtocols => '协议';

  @override
  String get panelRuleProtocolsTip => '按 Xray 嗅探到的协议匹配。';

  @override
  String get panelRuleSendTo => '去哪';

  @override
  String get panelRuleChooseExit => '选择出口';

  @override
  String get panelRulePickExit => '选一个出口';

  @override
  String get panelRuleNoExits => '还没有出口，先在「出口与走向」里添加。';

  @override
  String get panelRuleNeedCondition => '至少填一个条件。想让其余流量都走某个出口，用规则页底部的兜底出口。';

  @override
  String get panelRuleChooseVisitors => '选择访客';

  @override
  String get panelRuleChooseLines => '选择线路';

  @override
  String get panelRuleNameTip => '给自己看的，比如「AI 网站走美国」。';

  @override
  String get panelRuleChecked => '保存前会让 Xray 检查，通不过的不会保存。';

  @override
  String get panelReachCheckNow => '立即检测';

  @override
  String get panelReachChecking => '正在从各地探测，大约需要半分钟…';

  @override
  String get panelReachChecked => '检测完成';

  @override
  String get panelReachCheckTooSoon => '连通性检测暂时受限，请稍后再试';

  @override
  String get panelReachCheckBusy => '现在没法检测：可能已有一轮在进行，或者还没有可检测的线路';

  @override
  String get panelReachOff => '还没有开启。开启后，面板会定时从中国大陆的网络测试这台服务器还能不能连上，被墙时发邮件告诉你。';

  @override
  String get panelReachNoHost => '还没有填写服务器地址，没法检测。请到「面板设置」里填写公共地址。';

  @override
  String get panelReachNoLines => '还没有启用的线路，暂时没有可检测的内容。';

  @override
  String get panelReachErrorRateLimited =>
      'Globalping 的免费额度暂时用完了，这一轮没测成，额度恢复后会自动重试。这不代表线路被墙。';

  @override
  String get panelReachErrorTooManyLines => '线路太多，一轮测不完，有些线路这次没有检测。';

  @override
  String get panelReachErrorProbeFailed => '这一轮检测没能完成，下一轮会自动重试。这不代表线路被墙。';

  @override
  String get panelReachAlertError =>
      '有提醒邮件没发出去，下一轮检测时会重发。请在「定时检测与邮件提醒」里检查邮件服务器。';

  @override
  String get panelReachIpOnly => '只检测了 IP';

  @override
  String get panelReachVerdictOk => '正常';

  @override
  String get panelReachVerdictPortBlocked => '端口可能被墙';

  @override
  String get panelReachVerdictIpBlocked => 'IP 可能被墙';

  @override
  String get panelReachVerdictDown => '线路不通';

  @override
  String get panelReachVerdictUnknown => '暂时无法判断';

  @override
  String get panelReachNotChecked => '还没有检测过。';

  @override
  String get panelReachAdvicePortBlocked =>
      '中国大陆连不上这个端口，其他地区正常。可以先给这条线路换一个端口；如果换了很快又连不上，多半是 IP 被墙了。';

  @override
  String get panelReachAdviceIpBlocked =>
      '中国大陆完全连不上这台服务器，其他地区正常。换端口没有用，需要找服务商更换 IP。';

  @override
  String get panelReachAdviceDown =>
      '其他地区也连不上，多半不是被墙，而是服务器或 Xray 没在运行。请先看看引擎状态和服务器防火墙。';

  @override
  String get panelReachAdviceUnknown => '这一轮没拿到足够的数据，等下一轮检测就好。';

  @override
  String panelReachPending(String result) {
    return '最近一轮的结果是「$result」，还要再确认才会下结论，现在不用着急处理。';
  }

  @override
  String get panelReachIpOnlyHint =>
      '这条线路走 UDP，探测点测不了 UDP 端口。这里只能说明服务器 IP 通不通，端口有没有被封无法确认。';

  @override
  String panelReachProbes(int cn, int cnTotal, int ctl, int ctlTotal) {
    return '大陆探测点 $cn/$cnTotal 能连上，其他地区 $ctl/$ctlTotal';
  }

  @override
  String panelReachSince(String time) {
    return '从 $time 起';
  }

  @override
  String get panelReachLastCheck => '上次检测';

  @override
  String get panelReachNextCheck => '下次检测';

  @override
  String get panelReachNever => '从未';

  @override
  String get panelReachSettings => '定时检测与邮件提醒';

  @override
  String panelReachEvery(int minutes) {
    return '每 $minutes 分钟';
  }

  @override
  String get panelReachScheduleOff => '未开启';

  @override
  String get panelReachEnabled => '开启定时检测';

  @override
  String get panelReachDisclosure =>
      '检测借助公开的网络测量服务 Globalping 完成。开启后，面板会把服务器地址和线路端口发给 Globalping，对方会看到这些信息。除此之外，面板只会连接你在下面填写的邮件服务器，不经过其他任何第三方，也不经过 Mintyx 项目方的服务器。';

  @override
  String get panelReachInterval => '检测间隔（分钟）';

  @override
  String get panelReachIntervalHelp =>
      '10 到 1440 之间，默认 30。免费额度有限，线路多时实际间隔会自动拉长。';

  @override
  String get panelReachConfirm => '连续几轮结果一致才提醒';

  @override
  String get panelReachConfirmHelp =>
      '默认 2 轮，避免网络偶尔抖动造成误报。恢复正常也要同样轮数，线路反复跳动时不会每次都发邮件。';

  @override
  String panelReachRange(String label, int min, int max) {
    return '$label必须在 $min 到 $max 之间';
  }

  @override
  String get panelReachMail => '邮件提醒';

  @override
  String get panelReachMailHelp =>
      '用你自己的邮箱发信。不想收邮件就把发信服务器留空，检测结果仍然可以在本页看到。邮箱账号一般就是完整的邮箱地址，服务器不需要登录时留空。很多邮箱要用单独生成的「授权码」，而不是登录密码。多个收件地址用英文逗号隔开。';

  @override
  String get panelReachSmtpHost => '发信服务器（SMTP）';

  @override
  String get panelReachSecurity => '加密方式';

  @override
  String get panelReachSecurityStarttls => 'STARTTLS（常用端口 587）';

  @override
  String get panelReachSecurityTls => 'SSL/TLS（常用端口 465）';

  @override
  String get panelReachSecurityNone => '不加密（仅适用于无需登录的服务器）';

  @override
  String get panelReachUsername => '邮箱账号';

  @override
  String get panelReachPassword => '密码或授权码';

  @override
  String get panelReachPasswordKeep => '已保存，留空表示不修改';

  @override
  String get panelReachFrom => '发件地址';

  @override
  String get panelReachTo => '收件地址';

  @override
  String get panelReachNoneSignIn =>
      '登录邮箱必须加密。请选 STARTTLS 或 SSL/TLS，或者把邮箱账号留空。';

  @override
  String get panelReachPasswordAgain => '改了发信服务器或邮箱账号后，需要重新填写密码';

  @override
  String get panelReachTest => '发一封测试邮件';

  @override
  String get panelReachTestSent => '测试邮件已发出，请查收（也看看垃圾邮件箱）';

  @override
  String panelReachTestFailed(String error) {
    return '没发出去。邮件服务器的回复是：$error';
  }

  @override
  String panelAttackSubtitle(int days) {
    return '谁在扫你的服务器、猜你的密码、探测你的线路。只保留最近 $days 天活跃过的来源。';
  }

  @override
  String get panelAttackClear => '清空记录';

  @override
  String panelAttackClearConfirm(int count) {
    return '清空全部攻击记录？已记录的 $count 个来源及其历史都会删除，之后从现在开始重新记录。';
  }

  @override
  String get panelAttackCleared => '已清空';

  @override
  String get panelAttackSshUnavailable =>
      '这台服务器没有 systemd 日志，读不到 SSH 的登录记录，下面只有针对线路的探测。';

  @override
  String get panelAttackSshError => '上一次读取 SSH 日志失败了，面板会从现在起重新读取。';

  @override
  String get panelAttackEmpty => '还没有记录到攻击。服务器对公网开放后，通常几分钟内就会有人来扫描。';

  @override
  String get panelAttackEmptyStarting => '正在读取日志，稍等一会儿…';

  @override
  String get panelAttackStatHits => '攻击次数';

  @override
  String get panelAttackStatSources => '来源 IP';

  @override
  String get panelAttackKinds => '攻击类型';

  @override
  String get panelAttackKindSshLogin => 'SSH 密码爆破';

  @override
  String get panelAttackKindSshInvalidUser => 'SSH 猜用户名';

  @override
  String get panelAttackKindSshScan => 'SSH 扫描';

  @override
  String get panelAttackKindLineProbe => '线路探测';

  @override
  String get panelAttackKindLineBadAuth => '线路凭证无效';

  @override
  String get panelAttackKindSshLoginDesc => '对 root 等真实存在的账号反复尝试登录';

  @override
  String get panelAttackKindSshInvalidUserDesc => '用 admin、test 这类不存在的用户名碰运气';

  @override
  String get panelAttackKindSshScanDesc => '连上 SSH 端口探一下就走，没有尝试登录';

  @override
  String get panelAttackKindLineProbeDesc => '连到线路端口但握手不对，多为扫描器或主动探测';

  @override
  String get panelAttackKindLineBadAuthDesc => '协议对了但密钥不对，也可能是已停用访客的设备';

  @override
  String panelAttackIps(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 个 IP';
  }

  @override
  String panelAttackHits(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    return '$countString 次';
  }

  @override
  String panelAttackTrend(int days) {
    return '最近 $days 天';
  }

  @override
  String get panelAttackTrendUtc => '按 UTC 日期统计';

  @override
  String get panelAttackOrigins => '来自哪里';

  @override
  String get panelAttackOriginsOff =>
      '归属地查询没有开启，所以这里只有 IP，没有国家、运营商和举报邮箱。可以在本页底部开启。';

  @override
  String panelAttackOriginsPaused(String time) {
    return '查询太频繁，注册机构要求稍等。$time 之后继续。';
  }

  @override
  String panelAttackOriginsError(String error) {
    return '上一次查询失败：$error';
  }

  @override
  String get panelAttackOriginsWorking => '正在查询归属地，过一会儿再来看。';

  @override
  String get panelAttackOriginsNone => '没有查到任何来源的归属地。';

  @override
  String get panelAttackCountries => '按国家或地区';

  @override
  String get panelAttackNetworks => '攻击最多的网络';

  @override
  String get panelAttackNoAbuse => '没有登记举报邮箱';

  @override
  String get panelAttackCopyEmail => '复制举报邮箱';

  @override
  String panelAttackOriginsNote(int done, int pending) {
    return '已查到 $done 个来源，还有 $pending 个在排队。国家是 IP 段的注册地，不一定是机器实际所在的位置。';
  }

  @override
  String get panelAttackSources => '攻击来源';

  @override
  String get panelAttackFilterKind => '按攻击类型筛选';

  @override
  String get panelAttackFilterAll => '全部类型';

  @override
  String get panelAttackClearFilters => '清除筛选';

  @override
  String get panelAttackEmptyFiltered => '没有符合筛选条件的来源';

  @override
  String get panelAttackLookupFailed => '没查到';

  @override
  String get panelAttackLookupPending => '排队查询中';

  @override
  String panelAttackLastSeen(String time) {
    return '最近一次 $time';
  }

  @override
  String get panelAttackLoadMore => '加载更多';

  @override
  String panelAttackShown(int count) {
    return '共 $count 个来源';
  }

  @override
  String get panelAttackFirstSeen => '首次出现';

  @override
  String get panelAttackLastSeenTitle => '最近一次';

  @override
  String get panelAttackDid => '做了什么';

  @override
  String get panelAttackOrigin => '归属';

  @override
  String get panelAttackCountry => '国家或地区';

  @override
  String get panelAttackNetwork => '网络';

  @override
  String get panelAttackNetRange => 'IP 段';

  @override
  String get panelAttackRegistry => '注册机构';

  @override
  String get panelAttackAbuseContact => '举报邮箱';

  @override
  String get panelAttackReport => '举报信';

  @override
  String get panelAttackReportIntro =>
      '这是写给对方网络运营商的举报信，用英文是因为各家的滥用投诉部门都看英文。面板不会替你发信，请用你自己的邮箱发出。';

  @override
  String get panelAttackReportNoAddress =>
      '这个 IP 段没有登记举报邮箱，或者还没查到。可以稍后再试，或到该网络的官网找 abuse 联系方式。';

  @override
  String get panelAttackReportLookupOff =>
      '归属地查询没有开启，所以不知道该发给谁。在攻击记录页开启后，这里会自动填好运营商的举报邮箱。';

  @override
  String get panelAttackReportTo => '收件人';

  @override
  String get panelAttackReportSubject => '邮件标题';

  @override
  String get panelAttackReportBody => '正文';

  @override
  String get panelAttackReportHint =>
      '用 Gmail、QQ 邮箱等网页邮箱的话，把收件人、标题、正文分别复制过去即可。发信会让对方看到你的服务器 IP 和你的邮箱地址。';

  @override
  String get panelAttackReportCopyAll => '复制全部';

  @override
  String get panelAttackReportOpenMail => '用邮件 App 打开';

  @override
  String get panelAttackLookupTitle => '攻击来源查询';

  @override
  String get panelAttackLookup => '查询攻击来源的归属地和举报邮箱';

  @override
  String get panelAttackLookupDisclosure =>
      '攻击记录只读取这台服务器自己的日志，默认不联网。开启后，面板会查询每个来源 IP 属于哪个国家、哪家运营商，以及该向谁举报。查询使用各地区互联网注册机构的公开接口（RDAP）：面板会连接 IANA（data.iana.org）以及 APNIC、ARIN、RIPE NCC、LACNIC、AFRINIC 等注册机构的服务器，并把攻击者的 IP 发给它们，对方也会看到这台服务器的地址。不经过其他第三方，也不经过 Mintyx 项目方的服务器。';

  @override
  String get panelAttackCopyIp => '复制 IP';

  @override
  String get panelAttackReportNoMailApp =>
      '没有邮件 App 能打开这封举报信。请点“复制全部”，再粘贴到你的邮箱里发送。';

  @override
  String get panelAppCategoryWeb => '网站服务';

  @override
  String get panelAppCategoryContainer => '容器';

  @override
  String get panelAppCategoryTools => '工具';

  @override
  String get panelAppCategoryAi => 'AI 智能体';

  @override
  String get panelAppDescNginx => '网站服务器，也能做反向代理。装好后占用 80 端口。';

  @override
  String get panelAppDescCaddy => '配置简单的网站服务器，能自动申请 HTTPS 证书。装好后占用 80 端口。';

  @override
  String get panelAppDescDocker => '用容器运行各种现成的服务。';

  @override
  String get panelAppDescVnstat => '按天、按月统计整台服务器网卡的流量。';

  @override
  String get panelAppDescIperf3 => '测速工具，用来测服务器和另一台机器之间的带宽。';

  @override
  String get panelAppDescHtop => '在终端里看 CPU、内存和进程的占用。';

  @override
  String get panelAppDescFail2ban =>
      '拦住反复猜 SSH 密码的 IP：默认 10 分钟内登录失败 5 次，这个 IP 就有 10 分钟连不上 SSH。只管 SSH，不管线路。自己输错太多次也会被拦住，等 10 分钟就好。';

  @override
  String get panelAppDescClaudeCode =>
      'Anthropic 的编程智能体，在终端里使用。装好后用 SSH 登录服务器，运行 claude 登录账号。';

  @override
  String get panelAppDescCodex =>
      'OpenAI 的编程智能体，在终端里使用，可以用 ChatGPT 账号登录。装好后用 SSH 登录服务器，运行 codex。';

  @override
  String get panelAppDescHermesAgent =>
      'Nous Research 的开源智能体，也能在 Telegram 等聊天软件里用。装好后用 SSH 登录服务器，运行 hermes setup 完成设置；要在聊天软件里一直能用，再运行 hermes gateway install。';

  @override
  String get panelAppDescOpenclaw =>
      '开源的个人 AI 助理，在 WhatsApp、Telegram 等聊天软件里和它对话。装好后用 SSH 登录服务器，运行 openclaw onboard --install-daemon 完成设置并让它常驻。';

  @override
  String get panelAppStatusNotInstalled => '未安装';

  @override
  String get panelAppStatusInstalled => '已安装';

  @override
  String get panelAppStatusStopped => '已停止';

  @override
  String get panelAppStatusFailed => '启动失败';

  @override
  String get panelAppVersion => '版本';

  @override
  String get panelAppInstall => '安装';

  @override
  String get panelAppUninstall => '卸载';

  @override
  String get panelAppStart => '启动';

  @override
  String get panelAppStop => '停止';

  @override
  String get panelAppBusyInstall => '正在安装…';

  @override
  String get panelAppBusyRemove => '正在卸载…';

  @override
  String get panelAppBusyStart => '正在启动…';

  @override
  String get panelAppBusyStop => '正在停止…';

  @override
  String get panelAppBusyRestart => '正在重启…';

  @override
  String panelAppDoneInstall(String name) {
    return '$name 已安装';
  }

  @override
  String panelAppDoneRemove(String name) {
    return '$name 已卸载';
  }

  @override
  String panelAppDoneStart(String name) {
    return '$name 已启动';
  }

  @override
  String panelAppDoneStop(String name) {
    return '$name 已停止';
  }

  @override
  String panelAppDoneRestart(String name) {
    return '$name 已重启';
  }

  @override
  String panelAppFailedInstall(String name) {
    return '$name 安装失败';
  }

  @override
  String panelAppFailedRemove(String name) {
    return '$name 卸载失败';
  }

  @override
  String panelAppFailedStart(String name) {
    return '$name 启动失败';
  }

  @override
  String panelAppFailedStop(String name) {
    return '$name 停止失败';
  }

  @override
  String panelAppFailedRestart(String name) {
    return '$name 重启失败';
  }

  @override
  String panelAppStopConfirm(String name) {
    return '停止 $name？在你再次启动之前，服务器开机时它也不会自动启动。';
  }

  @override
  String panelAppRemoveConfirm(String name) {
    return '卸载 $name？程序会从服务器上删除，它的配置文件会留在服务器上。';
  }

  @override
  String get panelAppUnsupported => '这台服务器上不能管理应用';

  @override
  String get panelAppUnsupportedOs => '面板没有运行在 Linux 上。';

  @override
  String get panelAppUnsupportedRoot => '面板不是以 root 身份运行的，没有权限安装软件。';

  @override
  String get panelAppUnsupportedSystemd => '这台服务器没有使用 systemd。';

  @override
  String get panelAppUnsupportedApt => '目前只支持用 apt 的系统（Debian、Ubuntu）。';

  @override
  String panelAppPortTaken(int port) {
    return '端口 $port 已被占用，可能是某条线路或别的软件在用。先把它让出来再安装。';
  }

  @override
  String get panelAppJobBusy => '上一个操作还没结束，等它完成再试。';

  @override
  String get panelAppStateChanged => '应用的状态刚刚变了，看一下最新状态再试。';

  @override
  String get panelAppSource => '软件来自系统自带的软件源（apt），由服务器自己下载，不经过任何第三方。';

  @override
  String get panelAppLog => '命令输出';

  @override
  String get panelAppLastAction => '最近一次操作';

  @override
  String get panelAuditEmpty => '还没有记录';

  @override
  String get panelAuditLoadMore => '加载更早的记录';

  @override
  String get panelAuditNoMore => '没有更早的记录了';

  @override
  String panelAuditByToken(String name) {
    return '令牌：$name';
  }

  @override
  String panelAuditByKey(String name) {
    return '登录密钥：$name';
  }

  @override
  String panelAuditRepeated(int count, String time) {
    return '共 $count 次，最后一次 $time';
  }

  @override
  String get panelAuditByCli => '服务器命令行';

  @override
  String get panelAuditByServer => '服务器本机';

  @override
  String get panelAuditActionSetup => '初始化管理员';

  @override
  String get panelAuditActionLoginOk => '登录成功';

  @override
  String get panelAuditActionLoginFail => '登录失败';

  @override
  String get panelAuditActionLogout => '退出登录';

  @override
  String get panelAuditActionPasswordChange => '修改密码';

  @override
  String get panelAuditActionPasswordReset => '在服务器上重置密码';

  @override
  String get panelAuditActionTotpEnable => '开启两步验证';

  @override
  String get panelAuditActionTotpDisable => '关闭两步验证';

  @override
  String get panelAuditActionTokenCreate => '生成 API 令牌';

  @override
  String get panelAuditActionTokenRevoke => '撤销 API 令牌';

  @override
  String get panelAuditActionTokenRefused => '拒绝令牌调用';

  @override
  String get panelAuditActionApiCall => '令牌调用接口';

  @override
  String get panelAuditActionFirewallOpen => '防火墙放行线路端口';

  @override
  String get panelAuditActionFirewallOpenFail => '防火墙放行端口失败';

  @override
  String get panelAuditActionFirewallClose => '撤掉线路端口的放行';

  @override
  String get panelAuditActionFirewallCloseFail => '撤掉端口放行失败';

  @override
  String get panelAuditActionLineCreate => '新建线路';

  @override
  String get panelAuditActionLineUpdate => '修改线路';

  @override
  String get panelAuditActionLineDelete => '删除线路';

  @override
  String get panelAuditActionLineEnable => '启用线路';

  @override
  String get panelAuditActionLineDisable => '停用线路';

  @override
  String get panelAuditActionPortFree => '停掉占用端口的程序';

  @override
  String get panelAuditActionLineCoverSwitch => '自动更换伪装站';

  @override
  String get panelAuditActionClientCreate => '新建访客';

  @override
  String get panelAuditActionClientUpdate => '修改访客';

  @override
  String get panelAuditActionClientDelete => '删除访客';

  @override
  String get panelAuditActionClientDisable => '停用访客';

  @override
  String get panelAuditActionClientEnable => '恢复访客';

  @override
  String get panelAuditActionClientResetTraffic => '清零访客流量';

  @override
  String get panelAuditActionClientRotate => '更换访客密钥';

  @override
  String get panelAuditActionClientCycleReset => '按月清零访客流量';

  @override
  String get panelAuditActionClientRemoteLineCreate => '合并其他服务器的线路';

  @override
  String get panelAuditActionClientRemoteLineUpdate => '修改合并的线路';

  @override
  String get panelAuditActionClientRemoteLineDelete => '去掉合并的线路';

  @override
  String get panelAuditActionExitCreate => '添加出口';

  @override
  String get panelAuditActionExitUpdate => '修改出口';

  @override
  String get panelAuditActionExitDelete => '删除出口';

  @override
  String get panelAuditActionRoutingUpdate => '修改线路走向';

  @override
  String get panelAuditActionRuleCreate => '新建分流规则';

  @override
  String get panelAuditActionRuleUpdate => '修改分流规则';

  @override
  String get panelAuditActionRuleDelete => '删除分流规则';

  @override
  String get panelAuditActionRuleReorder => '调整分流规则顺序';

  @override
  String get panelAuditActionRuleFallback => '修改兜底出口';

  @override
  String get panelAuditActionEngineRestart => '重启引擎';

  @override
  String get panelAuditActionSettingsUpdate => '修改设置';

  @override
  String get panelAuditActionSettingsTraffic => '修改流量规则';

  @override
  String get panelAuditActionSettingsConnection => '修改连接超时';

  @override
  String get panelAuditActionReachConfigure => '修改连通性检测设置';

  @override
  String get panelAuditActionReachCheck => '手动检测连通性';

  @override
  String get panelAuditActionReachTestEmail => '发送测试邮件';

  @override
  String get panelAuditActionAttackConfigure => '修改攻击来源查询设置';

  @override
  String get panelAuditActionAttackClear => '清空攻击记录';

  @override
  String get panelAuditActionAppInstall => '安装应用';

  @override
  String get panelAuditActionAppInstallFail => '安装应用失败';

  @override
  String get panelAuditActionAppRemove => '卸载应用';

  @override
  String get panelAuditActionAppRemoveFail => '卸载应用失败';

  @override
  String get panelAuditActionAppStart => '启动应用';

  @override
  String get panelAuditActionAppStartFail => '启动应用失败';

  @override
  String get panelAuditActionAppStop => '停止应用';

  @override
  String get panelAuditActionAppStopFail => '停止应用失败';

  @override
  String get panelAuditActionAppRestart => '重启应用';

  @override
  String get panelAuditActionAppRestartFail => '重启应用失败';

  @override
  String get panelAuditActionLoginKeyAdd => '添加登录密钥';

  @override
  String get panelAuditActionLoginKeyExchange => '用令牌换登录密钥';

  @override
  String get panelAuditActionLoginKeyUpdate => '修改登录密钥';

  @override
  String get panelAuditActionLoginKeyRevoke => '删除登录密钥';

  @override
  String get panelAuditActionCertIssue => '签发证书';

  @override
  String get panelAuditActionCertIssueFail => '签发证书失败';

  @override
  String get panelAuditActionCertRenew => '续期证书';

  @override
  String get panelAuditActionCertRenewFail => '续期证书失败';

  @override
  String get panelAuditActionTerminalOpen => '打开终端';

  @override
  String get panelSettingsGeneral => '连接与订阅';

  @override
  String get panelSettingsPublicHost => '公共地址';

  @override
  String get panelSettingsPublicHostTip => '客户端连接这台服务器用的域名或 IP，会写进分享链接里。';

  @override
  String get panelSettingsSubscriptionBaseUrl => '订阅地址前缀';

  @override
  String get panelSettingsSubscriptionBaseUrlTip =>
      '生成订阅地址时用的开头部分，例如 https://example.com:8443。留空则按访问面板的地址推断。';

  @override
  String get panelSettingsRegion => '服务器所在地区';

  @override
  String get panelSettingsRegionTip => '新建 REALITY 线路时，面板按这个地区挑伪装站点。';

  @override
  String get panelSettingsTimeZone => '时区';

  @override
  String get panelSettingsTimeZoneTip =>
      '访客流量按月重置时，按这个时区的 0 点算。改了时区，每位访客的下次重置会挪到新时区的 0 点，已用流量不清零。';

  @override
  String get panelSettingsPublicHostInvalid => '请填写域名或 IP 地址，不要带 http:// 或端口';

  @override
  String get panelSettingsSubscriptionBaseUrlInvalid =>
      '请填写 http:// 或 https:// 开头、带主机名、不带查询参数的地址，例如 https://example.com:8443';

  @override
  String get panelSettingsTimeZoneInvalid => '请选择服务器认得的时区，例如 Asia/Shanghai';

  @override
  String get panelSettingsNotSet => '未设置';

  @override
  String get panelSettingsTraffic => '流量规则';

  @override
  String get panelSettingsTrafficTip => '对所有线路生效。保存后 Xray 会按新规则重启，正在进行的连接会断一下。';

  @override
  String get panelSettingsBlockChina => '拦截发往中国大陆的流量';

  @override
  String get panelSettingsBlockChinaTip =>
      '按 geosite:cn 和 geoip:cn 拦截，拦哪些网站取决于 Xray 读的 geo 文件。';

  @override
  String get panelSettingsBlockBitTorrent => '拦截 BT';

  @override
  String get panelSettingsBlockBitTorrentTip => 'BT 下载最容易给服务器招来版权投诉。';

  @override
  String get panelSettingsBlockIpv6 => '拦截 IPv6 目标';

  @override
  String get panelSettingsBlockIpv6Tip => '所有 IPv6 地址都不放行。';

  @override
  String get panelSettingsIpv4Only => '出站只用 IPv4';

  @override
  String get panelSettingsIpv4OnlyTip =>
      '这台服务器和它连出去的出口都只用 IPv4，域名只解析出 IPv4 地址。只有 IPv6 地址的网站会打不开。';

  @override
  String get panelSettingsDnsServers => 'DNS 服务器';

  @override
  String get panelSettingsDnsServersTip =>
      '只用 IPv4 时，Xray 用它们解析域名。每行一个，例如 https+local://1.1.1.1/dns-query、tcp://8.8.8.8:53 或一个 IP 地址，最多 8 个。';

  @override
  String get panelSettingsDnsDefault => '恢复默认';

  @override
  String panelSettingsDnsInvalid(String server) {
    return 'DNS 服务器地址无效：$server';
  }

  @override
  String panelSettingsDnsDuplicate(String server) {
    return '重复填写了：$server';
  }

  @override
  String get panelSettingsDnsTooMany => '最多填 8 个 DNS 服务器';

  @override
  String get panelSettingsDnsRequired => '只用 IPv4 时至少要填一个 DNS 服务器';

  @override
  String panelSettingsDnsCount(int count) {
    return '$count 个';
  }

  @override
  String get panelSettingsConnection => '连接超时';

  @override
  String get panelSettingsConnectionTip => '对所有线路生效。保存后 Xray 会重启，正在进行的连接会断一下。';

  @override
  String get panelSettingsConnIdle => '空闲断开时间';

  @override
  String panelSettingsConnIdleTip(int n) {
    return '连接多少秒没有数据就断开。留空用默认的 $n 秒。长时间挂着的聊天、游戏连接常被断时可以调大，调小能早点释放服务器的连接。可填 10–86400。';
  }

  @override
  String get panelSettingsHandshake => '握手限时';

  @override
  String panelSettingsHandshakeTip(int n) {
    return '新连接要在多少秒内完成握手，超时就断开。留空用 Xray 默认的 $n 秒。网络很差的客户端总连不上时可以调大。可填 1–60。';
  }

  @override
  String get panelSettingsConnIdleRange => '请填 10–86400 之间的数字，或者留空';

  @override
  String get panelSettingsHandshakeRange => '请填 1–60 之间的数字，或者留空';

  @override
  String panelSettingsDefaultValue(String value) {
    return '默认（$value）';
  }

  @override
  String get panelLogEmpty => '暂时没有日志';

  @override
  String get panelLogCopyAll => '全部复制';

  @override
  String get panelAccountSignIn => '登录';

  @override
  String get panelAccountSignInNote => '使用面板的管理员账号登录。Myntra 不会保存密码。';

  @override
  String get panelAccountCode => '验证码';

  @override
  String get panelAccountCodeNote => '输入身份验证器 App 中的 6 位验证码。';

  @override
  String get panelAccountCodeSixDigits => '验证码是 6 位数字';

  @override
  String get panelAccountPasswordAgain => '返回重新输入密码';

  @override
  String get panelAccountWrongLogin => '用户名或密码不对';

  @override
  String get panelAccountWrongCode => '验证码不对，请检查手机时间是否准确';

  @override
  String get panelAccountSignInExpired => '登录已超时，请重新输入密码';

  @override
  String get panelAccountLocked => '失败次数过多，请 15 分钟后再试';

  @override
  String get panelAccountSessionEnded => '面板上的登录已失效，请重新登录';

  @override
  String get panelAccountSignedIn => '已登录面板';

  @override
  String get panelAccountSessionNote => '离开此页面时 Myntra 会自动退出登录。';

  @override
  String get panelAccountSignOut => '退出登录';

  @override
  String get panelAccountChangePassword => '修改密码';

  @override
  String get panelAccountPasswordNote => '修改后，其他浏览器和设备上的登录会全部失效。';

  @override
  String get panelAccountCurrentPassword => '当前密码';

  @override
  String get panelAccountNewPassword => '新密码';

  @override
  String get panelAccountRepeatPassword => '确认新密码';

  @override
  String get panelAccountPasswordRule => '至少 10 个字符';

  @override
  String get panelAccountPasswordShort => '新密码至少需要 10 个字符';

  @override
  String get panelAccountPasswordTooLong => '新密码太长，最多 72 字节';

  @override
  String get panelAccountPasswordMismatch => '两次输入的密码不一样';

  @override
  String get panelAccountWrongPassword => '密码不对';

  @override
  String get panelAccountConfirmPassword => '输入面板密码确认';

  @override
  String get panelAccountTokenPasswordNote => '令牌在撤销前一直有效，所以新建令牌要输入面板密码。';

  @override
  String get panelAccountPasswordChanged => '密码已修改';

  @override
  String get panelAccountTotp => '两步验证';

  @override
  String get panelAccountTotpTurnOn => '开启两步验证';

  @override
  String get panelAccountTotpTurnOff => '关闭两步验证';

  @override
  String get panelAccountTotpOffNote => '开启两步验证后，登录时还需要输入手机身份验证器 App 中的验证码。';

  @override
  String get panelAccountTotpOnNote =>
      '如果手机丢失，可以在服务器上运行 mintyx reset-password -disable-totp 关闭它。';

  @override
  String get panelAccountTotpScan =>
      '用身份验证器 App（如 Google Authenticator 或 1Password）扫描二维码。';

  @override
  String get panelAccountTotpKey => '密钥';

  @override
  String get panelAccountTotpKeyNote => '也可以在 App 中手动输入密钥。';

  @override
  String get panelAccountTotpConfirmNote =>
      '输入密码和 App 显示的验证码以确认。其他浏览器和设备上的登录会失效。';

  @override
  String get panelAccountTotpEnabled => '两步验证已开启';

  @override
  String get panelAccountTotpDisabled => '两步验证已关闭';

  @override
  String get panelAccountTotpSetupExpired => '密钥已过期，请重新开始';

  @override
  String get panelAccountTotpDisableNote => '输入密码和当前验证码以关闭。';

  @override
  String get panelAccountTokens => 'API 令牌';

  @override
  String get panelAccountTokensNote => 'Myntra 和脚本通过这些令牌访问面板。长按或右键点按令牌可以撤销。';

  @override
  String get panelSignInMode => '登录方式';

  @override
  String get panelSignInPassword => '密码登录';

  @override
  String get panelSignInPasswordNote => '一档 · 配对令牌，账号页输面板密码';

  @override
  String get panelSignInKey => '公私钥登录';

  @override
  String get panelSignInKeyNote => '二档 · 私钥存在这台 Mac 的钥匙串里';

  @override
  String get panelSignInHardware => '硬件指纹';

  @override
  String get panelSignInHardwareNote => '三档 · 改动要按指纹或输这台 Mac 的登录密码';

  @override
  String get panelSignInPasswordFooter =>
      '一档：Myntra 用配对时拿到的令牌管理这台服务器，打开「账号与安全」要输面板密码。';

  @override
  String get panelSignInKeyFooter =>
      '二档：Myntra 用这台 Mac 钥匙串里的私钥登录，面板只存公钥；查看和改动都不用输入，配对令牌已作废。';

  @override
  String get panelSignInHardwareFooter =>
      '三档：查看照样用公私钥，不打扰；改线路、访客、账号要按指纹或输这台 Mac 的登录密码，确认一次管 5 分钟。改动用的私钥锁在这台 Mac 的安全芯片里，复制不出来。';

  @override
  String get panelSignInNoHardware => '这台 Mac 没有安全芯片，不能开硬件指纹。';

  @override
  String get panelSignInChanged => '登录方式已更改';

  @override
  String get panelSignInOldKeysLeft => '登录方式已更改，但面板上还留着这台设备的旧钥匙，到「账号与安全」里删掉它们。';

  @override
  String get panelSignInNotPairingToken =>
      '这个令牌不是配对用的，不能换成钥匙。请重新运行部署程序配对这台服务器，或在「账号与安全」里用密码登录，用那里生成的连接码重新配对。';

  @override
  String panelSignInTouchIdReason(Object name) {
    return '修改 $name 的设置';
  }

  @override
  String get panelSignInReadOnly => '这次登录只能查看，改动要按指纹或输这台 Mac 的登录密码';

  @override
  String get panelKeyRejected =>
      '面板不再接受这台设备的登录钥匙，可能已在别处被删掉。在「账号与安全」里用密码登录即可改回密码登录，也可以重新配对这台服务器。';

  @override
  String get panelKeyCannotSign =>
      '这台 Mac 已无法用登录钥匙签名，换到新 Mac 或恢复另一台 Mac 的备份后会这样。在「账号与安全」里用密码登录即可改回密码登录，也可以重新配对这台服务器。';

  @override
  String get loginKeyCancelled => '已取消指纹确认';

  @override
  String get loginKeyDenied => '指纹或密码没有通过';

  @override
  String loginKeyFailed(Object message) {
    return '登录钥匙出错：$message';
  }

  @override
  String get panelAccountKeySignIn => '用公私钥登录';

  @override
  String get panelAccountTouchIdSignIn => '按指纹登录';

  @override
  String get panelAccountKeySignInNote => '这台服务器用这台 Mac 的公私钥登录，不用输密码。';

  @override
  String get panelAccountTouchIdSignInNote =>
      '「账号与安全」要按指纹或输这台 Mac 的登录密码，确认一次管 5 分钟。';

  @override
  String get panelAccountKeySessionNote => '已用这台 Mac 的公私钥登录。';

  @override
  String get panelAccountLoginKeys => '登录钥匙';

  @override
  String get panelAccountNoLoginKeys => '还没有登录钥匙';

  @override
  String get panelAccountLoginKeysNote => '这些设备不用密码就能登录。设备丢了：长按或右键点按它的钥匙删除。';

  @override
  String get panelAccountThisDevice => '这台设备';

  @override
  String get panelLoginKeyHardware => '硬件';

  @override
  String get panelLoginKeySoftware => '软件';

  @override
  String get panelAccountRemoveLoginKey => '删除钥匙';

  @override
  String panelAccountRemoveLoginKeyTip(Object name) {
    return '删除「$name」？持有它的设备就不能再用它登录了。';
  }

  @override
  String panelAccountLoginKeyRemoved(Object name) {
    return '已删除「$name」';
  }

  @override
  String get panelAccountNoTokens => '还没有令牌';

  @override
  String get panelAccountNewToken => '生成令牌';

  @override
  String get panelAccountTokenScope => '权限';

  @override
  String get panelAccountTokenRead => '只读';

  @override
  String get panelAccountTokenWrite => '读写';

  @override
  String get panelAccountTokenScopeNote => '只读令牌只能查看，不能修改任何内容。任何令牌都不能管理账号。';

  @override
  String get panelAccountTokenNameNote => '用一个能看出令牌用在哪里的名字，例如设备或脚本名。';

  @override
  String get panelAccountTokenLimit => '一个面板最多保留 50 个令牌，请先撤销一个。';

  @override
  String get panelAccountTokenCreated => '已生成令牌';

  @override
  String get panelAccountTokenOnce => '请现在复制令牌：面板只保存它的哈希值，之后无法再次显示。';

  @override
  String panelAccountTokenUsed(String created, String used) {
    return '创建于 $created，上次使用 $used';
  }

  @override
  String panelAccountTokenUnused(String created) {
    return '创建于 $created，从未使用';
  }

  @override
  String get panelAccountRevoke => '撤销';

  @override
  String panelAccountRevokeTip(String name) {
    return '撤销「$name」？使用它的程序将无法再访问面板。如果本机 Myntra 正用它连接，在重新配对前将无法管理此服务器。';
  }

  @override
  String panelAccountTokenRevoked(String name) {
    return '已撤销「$name」';
  }

  @override
  String get panelAccountConnect => '连接其他设备';

  @override
  String get panelAccountCreateCode => '生成连接码';

  @override
  String get panelAccountConnectNote =>
      '会生成一个新的读写令牌。在另一台设备上扫描二维码，或把连接码粘贴到「添加 Mintyx 面板」。';

  @override
  String get panelAccountSshOnly =>
      '此面板只能通过 SSH 访问，无法用连接码分享。请用 mintyx-deploy 为另一台设备配对。';

  @override
  String get panelAccountConnectionCode => '连接码';

  @override
  String get panelAccountCopyCode => '复制连接码';

  @override
  String panelAccountConnectOnce(String name) {
    return '连接码包含新令牌「$name」，只显示这一次。在 API 令牌中撤销该令牌即可断开那台设备。';
  }

  @override
  String get panelAccountConnectPinned =>
      '连接码还记下了面板自己的证书，另一台设备只认它。面板前面还有换了证书的 HTTPS 反向代理时，那台设备会拒绝连接：让代理带上 X-Forwarded-Proto 请求头，再生成一次。';

  @override
  String panelAccountConnectLoopback(String host) {
    return '这个面板是通过本机地址（$host）配对的，比如经 SSH 隧道。连接码里也是这个地址，只有在这台电脑上、隧道开着时才连得上。';
  }

  @override
  String get panelAccountPlainHttpWarning =>
      '明文 HTTP：密码和登录后的会话都不加密传输，建议改用 HTTPS 或 SSH 配对。';

  @override
  String get panelVisitorSavedHere => '已保存，本机的订阅也已换成新的设置';

  @override
  String get panelVisitorSavedStale => '已保存，但本机的订阅没能跟着更新，还是旧的设置：请手动更新它';

  @override
  String panelVisitorDeleteProfilesTipMany(String names) {
    return '同时删除本机订阅里的$names？它们用的是这个访客的密钥，已经连不上了。';
  }

  @override
  String panelQuotedName(String name) {
    return '「$name」';
  }

  @override
  String get panelClock => '时钟';

  @override
  String get panelClockLocalTime => '本机时间';

  @override
  String get panelClockServerTime => '服务器时间';

  @override
  String get panelClockBothTimes => '两者都显示';

  @override
  String get panelClockSystemFormat => '系统格式';

  @override
  String get panelClock12Hour => '12 小时制';

  @override
  String get panelClock24Hour => '24 小时制';

  @override
  String get panelClockAm => '上午';

  @override
  String get panelClockPm => '下午';

  @override
  String get closeAllWindows => '关闭所有窗口';

  @override
  String get panelTerminal => '终端';

  @override
  String get panelTerminalClosed => '终端连接已断开';

  @override
  String panelTerminalExited(int code) {
    return '进程已退出，代码 $code';
  }

  @override
  String get panelAppOpen => '打开';

  @override
  String panelAppOpenStartConfirm(String name) {
    return '$name 尚未运行。要先启动它吗？';
  }

  @override
  String get panelAppStatusOthers => '其他账户已安装';

  @override
  String get panelAppOthers => '其他账户装的';

  @override
  String get panelAppOthersTip =>
      '这些账户在自己的家目录里装了一份。面板只列出来，不会卸载它们；需要的话仍可以给 root 另装一份。';

  @override
  String get panelHermesAgents => '这台服务器上的 Hermes';

  @override
  String get panelHermesAgentsTip =>
      '每一个都在自己的账户下运行，面板也以那个账户的身份执行 Hermes 的命令，不会用 root。';

  @override
  String get panelHermesOutdated =>
      '这台服务器上的 Mintyx 版本较旧，更新后才能在这里管理 Hermes Agent。';

  @override
  String panelHermesTitle(String account) {
    return 'Hermes（$account）';
  }

  @override
  String get panelHermesModel => '默认模型';

  @override
  String get panelHermesProvider => '服务商';

  @override
  String get panelHermesModelTip =>
      '只换模型，服务商不变。要换服务商得先登录新的服务商，请用 SSH 登录服务器运行 hermes model。';

  @override
  String get panelHermesModelInvalid =>
      '模型名只能用字母、数字和 . _ : / @ + -，以字母或数字开头，最多 128 个字符。';

  @override
  String get panelHermesSoul => '人设';

  @override
  String get panelHermesSoulHint => 'Hermes 是谁、怎么说话';

  @override
  String get panelHermesSoulTip =>
      '这是 Hermes 的 SOUL.md，保存时整份替换。面板会保留文件原来的属主和权限，原来只有 root 能改的人设，保存后仍然只有 root 能改。';

  @override
  String get panelHermesSoulTooLong => '人设最多 48 KiB 的文本。';

  @override
  String get panelHermesSoulRefused =>
      '人设文件是链接、不是普通文件或者太大，面板不会改它。请用 SSH 登录服务器处理。';

  @override
  String get panelHermesApplyTip => '换了模型或人设后，Hermes 在新对话（/new）或网关重启后才会用上。';

  @override
  String get panelHermesPause => '急停';

  @override
  String get panelHermesResume => '恢复';

  @override
  String get panelHermesPaused => '已急停';

  @override
  String get panelHermesPauseTip =>
      '急停后，定时任务、看板和网关都不再开始新的对话，正在进行的不会被打断。恢复后照常工作。';

  @override
  String get panelHermesPauseReason => '原因';

  @override
  String get panelHermesPauseReasonHint => '可不填';

  @override
  String get panelHermesPauseReasonInvalid => '原因最多 200 个字，不能换行。';

  @override
  String get panelHermesGateways => '网关';

  @override
  String get panelHermesGatewayMissing => '没有网关服务';

  @override
  String get panelHermesGatewayNone =>
      '网关让 Hermes 在聊天软件里一直能回复。用 SSH 登录服务器运行 hermes gateway install 装好后，就会显示在这里。';

  @override
  String panelHermesGatewaysUp(int running, int total) {
    return '网关 $running/$total 运行中';
  }

  @override
  String get panelHermesGatewayLog => '日志';

  @override
  String panelHermesGatewayStopConfirm(String unit) {
    return '停止 $unit？停下后 Hermes 不再回复聊天软件里的消息，在你再次启动之前，开机时也不会自动启动。';
  }

  @override
  String get panelHermesGatewayTip =>
      '启动网关会同时设为开机启动，停止会同时取消。日志里有别人发给 Hermes 的内容，只读的登录方式看不了。';

  @override
  String panelHermesCommandFailed(String message) {
    return 'Hermes 的命令失败了：$message';
  }

  @override
  String get panelReachHostAlerts => '主机资源提醒';

  @override
  String get panelReachHostAlertsHelp =>
      '服务器的磁盘或内存快用完时发一封邮件，恢复后再发一封。每 5 分钟检查一次，连续两次都告急才发。和定时检测互不影响，但要先填好下面的发信服务器。';

  @override
  String get panelSettingsMore => '更多设置';

  @override
  String get panelSettingsMoreTip => '网页面板设置里的其余部分在这几个页面里。';

  @override
  String get panelAuditActionHermesPause => 'Hermes 急停';

  @override
  String get panelAuditActionHermesResume => 'Hermes 恢复';

  @override
  String get panelAuditActionHermesModel => '更换 Hermes 模型';

  @override
  String get panelAuditActionHermesSoul => '修改 Hermes 人设';

  @override
  String get panelAuditActionHermesGatewayStart => '启动 Hermes 网关';

  @override
  String get panelAuditActionHermesGatewayStartFail => '启动 Hermes 网关失败';

  @override
  String get panelAuditActionHermesGatewayStop => '停止 Hermes 网关';

  @override
  String get panelAuditActionHermesGatewayStopFail => '停止 Hermes 网关失败';

  @override
  String get panelAuditActionHermesGatewayRestart => '重启 Hermes 网关';

  @override
  String get panelAuditActionHermesGatewayRestartFail => '重启 Hermes 网关失败';

  @override
  String get mintyxDeployGuide => '独立部署指南';

  @override
  String get mintyxDeployTitle => '部署 Mintyx 服务器';

  @override
  String get mintyxDeployAction => '开始部署';

  @override
  String get mintyxDeploySubtitle => '通过 SSH 连接一次，自动部署 Mintyx 面板、代理线路并配对到本机。';

  @override
  String get mintyxServerHostHint => '服务器 IP 或主机名';

  @override
  String get mintyxSshPortHint => 'SSH 端口';

  @override
  String get mintyxSshUserHint => 'SSH 用户名（root 或 sudo）';

  @override
  String get mintyxAuthPrivateKey => 'SSH 密钥';

  @override
  String get mintyxSshPasswordHint => 'SSH / sudo 密码';

  @override
  String get mintyxPrivateKeyHint => '粘贴 OpenSSH 或 PEM 私钥';

  @override
  String get mintyxImportKeyFile => '导入密钥文件';

  @override
  String get mintyxKeyPassphraseHint => '密钥口令（若已加密）';

  @override
  String get mintyxServerNameHint => '显示名称（选填）';

  @override
  String get mintyxDomainHint => '已解析到此 VPS 的域名（选填）';

  @override
  String get mintyxDomainTip =>
      '填写已解析到该服务器的域名，会自动申请 Let\'s Encrypt 证书并配置 NaiveProxy 与 Hysteria2 线路。';

  @override
  String get mintyxAdvancedOptions => '高级选项';

  @override
  String get mintyxSkipFirstLine => '跳过首条线路（用于 3x-ui 迁移）';

  @override
  String get mintyxSkipFirstLineTip => '创建管理员账号后即停止，保留 443 端口以便先导入 3x-ui 数据。';

  @override
  String get mintyxInvalidHost => '请输入有效的服务器 IP 地址或主机名。';

  @override
  String get mintyxInvalidPort => '请输入 1 到 65535 之间的 SSH 端口。';

  @override
  String get mintyxInvalidUser => '请输入不含空格的 SSH 用户名。';

  @override
  String get mintyxPasswordRequired => '请输入 SSH 密码。';

  @override
  String get mintyxPrivateKeyRequired => '请粘贴或导入 SSH 私钥。';

  @override
  String get mintyxHostKeyChangedTitle => 'SSH 主机密钥已变更';

  @override
  String mintyxHostKeyChangedDesc(
    String endpoint,
    String keyType,
    String previous,
    String presented,
  ) {
    return '$endpoint（$keyType）的 SSH 主机密钥与保存的不一致（例如重装了 VPS 系统）。\n\n当前保存：$previous\n服务器提供：$presented\n\n要替换保存的密钥并继续吗？';
  }

  @override
  String get mintyxStepInspect => '检查服务器环境';

  @override
  String get mintyxStepPanel => '安装 Mintyx 面板';

  @override
  String get mintyxStepXray => '安装代理内核';

  @override
  String get mintyxStepService => '启动系统服务';

  @override
  String get mintyxStepSetup => '初始化管理员账号';

  @override
  String get mintyxStepLine => '创建代理线路';

  @override
  String get mintyxStepFirewall => '放行防火墙端口';

  @override
  String get mintyxStepMyntra => '与 Myntra 配对';

  @override
  String get mintyxDeploySuccessTitle => '服务器部署完成';

  @override
  String get mintyxAlreadyDeployedTitle => '已连接现有 Mintyx 服务器';

  @override
  String get mintyxAlreadyDeployedNote => '该服务器已配置过 Mintyx，原有的管理员密码与线路保持不变。';

  @override
  String get mintyxAdminCredentials => '管理员凭据';

  @override
  String get mintyxAdminPasswordOnceNote => '请立即保存此管理员密码——它只会显示这一次。';

  @override
  String get mintyxCopyPassword => '复制密码';

  @override
  String get mintyxPairedStatus => '已与此设备配对';

  @override
  String get mintyxLineSkippedNote => '已按迁移选项跳过首条线路创建。';

  @override
  String get mintyxOpenServer => '打开服务器';

  @override
  String get panelRepairServer => '重新配对服务器';

  @override
  String get mintyxRepairSubtitle =>
      '使用 root 或 sudo 账号通过 SSH 登录一次，自动轮换本机专用的受限隧道密钥与面板令牌，现有账号与线路不受影响。';

  @override
  String get mintyxRepairAction => '重新配对';

  @override
  String get mintyxRepairSuccess => '服务器已重新配对';

  @override
  String get panelSettingsMaintenance => '服务器维护';

  @override
  String get panelSettingsMaintenanceTip =>
      '通过 root 或 sudo SSH 直接执行，不会保存管理员 SSH 凭据。';

  @override
  String get mintyxUpgradeTitle => '升级服务端组件';

  @override
  String get mintyxUpgradeSubtitle =>
      '通过 SSH 升级 Mintyx 面板、Xray 与 Caddy Naive 并平滑重启服务。';

  @override
  String get mintyxUpgradeUpdateGeo => '同时更新 GeoIP 与 GeoSite 数据';

  @override
  String get mintyxUpgradeAction => '开始升级';

  @override
  String get mintyxUpgradeDoneTitle => '服务端组件已更新';

  @override
  String get mintyxComponentCaddy => 'Caddy Naive';

  @override
  String get mintyxResetPasswordTitle => '重置管理员密码';

  @override
  String get mintyxResetPasswordSubtitle => '通过 SSH 为面板管理员账号生成新的随机密码。';

  @override
  String get mintyxResetDisableTotp => '同时关闭两步验证（2FA）';

  @override
  String get mintyxResetDisableTotpTip => '如果丢失了验证器设备，可开启此项关闭两步验证。';

  @override
  String get mintyxResetPasswordAction => '重置密码';

  @override
  String get mintyxResetPasswordDoneTitle => '管理员密码已重置';

  @override
  String get mintyxResetTotpDisabledDone => '两步验证已关闭。';

  @override
  String mintyxErrorInvalidInput(String reason) {
    return '部署参数无效：$reason';
  }

  @override
  String get mintyxErrorUnreachable => '无法通过 SSH 连接到服务器，请检查 IP 地址、端口和防火墙。';

  @override
  String get mintyxErrorAuthFailed => 'SSH 认证失败，请检查用户名以及密码或私钥。';

  @override
  String get mintyxErrorHostKeyChanged => '服务器 SSH 主机密钥已变更且未获确认。';

  @override
  String get mintyxErrorNeedsRoot => '该 SSH 用户无法通过 sudo 获取 root 权限。';

  @override
  String get mintyxErrorPassphraseRequired => '该 SSH 私钥已加密，请输入密钥口令。';

  @override
  String get mintyxErrorPassphraseWrong => 'SSH 私钥口令不正确。';

  @override
  String get mintyxErrorBadKey => '无法读取 SSH 私钥，请使用有效的 OpenSSH 或 PEM 私钥。';

  @override
  String mintyxErrorUnsupportedServer(String reason) {
    return '不支持该服务器（$reason）。Mintyx 需要使用 systemd 的 Linux（x86_64 或 arm64）。';
  }

  @override
  String get mintyxErrorNoPayload => '无法下载或找到适用于该 CPU 架构的 Mintyx 服务端程序。';

  @override
  String get mintyxErrorUploadCorrupt => '上传的程序未通过 SHA-256 校验，请重试。';

  @override
  String get mintyxErrorNoCoverSite => '面板未能找到可用于 REALITY 的可达伪装站点。';

  @override
  String get mintyxErrorPanelNotAnswering => 'Mintyx 服务已启动，但面板接口未及时响应。';

  @override
  String get mintyxErrorPanelTaken => '安装过程中面板已被其他 root 会话初始化，请检查服务器访问安全。';

  @override
  String mintyxErrorPanel(String reason) {
    return '面板错误：$reason';
  }

  @override
  String get mintyxErrorNotDeployed => '该服务器尚未安装 Mintyx。';

  @override
  String get mintyxErrorPanelTooOld => '服务器上的 Mintyx 版本较旧，暂不支持此操作，请先升级服务端组件。';

  @override
  String get mintyxErrorTooManyTokens => '面板 API 令牌数量已达上限，请先撤销未使用的令牌。';

  @override
  String get mintyxErrorPanelServesTls =>
      '面板启用了直接 TLS 监听，无法用于需要本地明文 HTTP 的 SSH 隧道模式。';

  @override
  String get mintyxErrorSshdForwardingDisabled =>
      '服务器 sshd 拒绝了本地端口转发，请在 sshd_config 中启用 AllowTcpForwarding。';

  @override
  String get mintyxErrorLinkVerifyFailed => '无法验证服务器上的受限 mintyx-link SSH 隧道。';

  @override
  String get mintyxErrorPairingFailed => '服务端配置已完成，但在本机保存配对信息时失败。';

  @override
  String get mintyxErrorTimeout => '等待服务器响应超时。';

  @override
  String get mintyxErrorCanceled => '操作已取消。';

  @override
  String get mintyxErrorUnknown => '部署失败。';

  @override
  String get fingerprint => '我的指纹';

  @override
  String fingerprintRisk(Object count) {
    return '$count 项会暴露你';
  }

  @override
  String fingerprintNotice(Object count) {
    return '$count 项要注意';
  }

  @override
  String get fingerprintGood => '都对得上';

  @override
  String get fingerprintOffline => '先连接，或选个角色';

  @override
  String get fingerprintMatch => '一键匹配';

  @override
  String fingerprintMatchMessage(Object changes) {
    return '这会改动整台电脑的设置：\n\n$changes\n\n语言要注销再登录，所有程序才会用上。';
  }

  @override
  String get fingerprintGroupExit => '出口';

  @override
  String get fingerprintGroupExposure => '泄露检查';

  @override
  String get fingerprintGroupSystem => '这台电脑';

  @override
  String get fingerprintGroupBrowser => '浏览器';

  @override
  String get fingerprintRunCheck => '检测';

  @override
  String get fingerprintCheckAgain => '重新检测';

  @override
  String get fingerprintChecking => '正在检测…';

  @override
  String get fingerprintExposureIntro =>
      '看看不走系统代理的程序会不会露出你自己的地址。会访问 ipify.org 和 ip-api.com，其中一部分请求不走代理。';

  @override
  String get fingerprintBrowserIntro =>
      '用默认浏览器打开一个本机页面，读取任何网站都能读到的信息。结果只留在这里。页面会向 ipify.org、ip-api.com 以及谷歌和 Cloudflare 的通话服务器查询你露出的地址。';

  @override
  String get fingerprintBrowserReopen => '再打开一次';

  @override
  String get fingerprintBrowserNoAnswer => '浏览器没有传回结果。';

  @override
  String get fingerprintAddress => '地址';

  @override
  String get fingerprintCountry => '国家或地区';

  @override
  String get fingerprintOperator => '运营商';

  @override
  String get fingerprintIpType => '地址类型';

  @override
  String get fingerprintReputation => '信誉';

  @override
  String get fingerprintReputationClean => '信誉良好';

  @override
  String get fingerprintReputationProxy => '被标记为代理';

  @override
  String get fingerprintReputationAbuse => '有滥用记录';

  @override
  String get fingerprintDirectV4 => '直连程序';

  @override
  String get fingerprintDirectV6 => 'IPv6';

  @override
  String get fingerprintResolver => '域名解析';

  @override
  String get fingerprintTimeZone => '时区';

  @override
  String get fingerprintRegion => '地区格式';

  @override
  String get fingerprintDefaultBrowser => '默认浏览器';

  @override
  String get fingerprintSystemVersion => '系统';

  @override
  String get fingerprintWebRtc => '网页通话';

  @override
  String get fingerprintUserAgent => '浏览器版本';

  @override
  String get fingerprintAutomation => '自动化控制';

  @override
  String get fingerprintGpu => '显卡';

  @override
  String get fingerprintScreen => '屏幕';

  @override
  String get fingerprintHardware => '核数和内存';

  @override
  String get fingerprintCanvas => '画布';

  @override
  String get fingerprintAudio => '音频';

  @override
  String get fingerprintFonts => '字体';

  @override
  String get fingerprintUnknown => '未知';

  @override
  String get fingerprintNotExposed => '没有泄露';

  @override
  String get fingerprintNotFound => '没有发现';

  @override
  String get fingerprintFound => '发现了';

  @override
  String fingerprintTimeZoneTip(Object zone) {
    return '相符的是$zone时间。';
  }

  @override
  String fingerprintLanguageTip(Object language) {
    return '相符的是$language。';
  }

  @override
  String get fingerprintRegionTip => '设置的是别的国家。';

  @override
  String get fingerprintHostingTip => '网站看得出这是机房的地址。';

  @override
  String get fingerprintReputationTip => '有些网站会对这种地址多要一道验证。';

  @override
  String get fingerprintDirectTip => '不走系统代理的程序会露出这个地址。开启保护后，它们也会走出口。';

  @override
  String get fingerprintResolverTip => '域名是在出口以外的国家解析的。';

  @override
  String get fingerprintBrowserAddressTip => '浏览器走的不是这个出口。';

  @override
  String get fingerprintWebRtcTip => '就算开着代理，任何网站也能读到这个地址。';

  @override
  String get fingerprintUserAgentTip => '报出的系统和这台电脑不一样。';

  @override
  String get fingerprintAutomationTip => '网站会认为浏览器是由程序控制的。';

  @override
  String get fingerprintGpuTip => '看起来像虚拟机。';

  @override
  String get fingerprintSuggested => '相符的';

  @override
  String get fingerprintCurrent => '现在用的';

  @override
  String get fingerprintOthers => '其他';

  @override
  String get fingerprintTimeZoneAdminPrompt => 'Myntra 需要管理员密码才能更改时区。';

  @override
  String get fingerprintTimeZoneAutomatic => '改好了，但系统开着自动设置时区，可能会改回去。';

  @override
  String fingerprintLanguageMessage(Object language) {
    return '整台电脑的语言和地区格式会改成$language。注销再登录后，所有程序才会用上。';
  }

  @override
  String get fingerprintChanged => '改好了';

  @override
  String get fingerprintUnchanged => '没有改动';

  @override
  String get fingerprintChangeFailed => '系统没有接受这个改动';

  @override
  String get fingerprintBrowserHandedOver => '请在刚打开的系统设置里选它';

  @override
  String get fingerprintPageTitle => 'Myntra 浏览器检测';

  @override
  String get fingerprintPageRunning => '几秒钟就好…';

  @override
  String get fingerprintPageDone => '检测完了，可以关掉这个页面，回到 Myntra。';

  @override
  String get fingerprintPageFailed => '结果没有传回 Myntra，请回去重新检测。';

  @override
  String get fingerprintMatched => '已匹配';

  @override
  String get fingerprintExitTip => '出口不在这个角色的地方，要换个节点。';

  @override
  String get fingerprintPickNode => '换节点';

  @override
  String get fingerprintPersonas => '选个角色';

  @override
  String get fingerprintPersonaFollow => '跟随出口';

  @override
  String get fingerprintPersonaUsEast => '美东老山姆';

  @override
  String get fingerprintPersonaUsWest => '美西硅谷男';

  @override
  String get fingerprintPersonaUsDesigner => 'LA设计师';

  @override
  String get fingerprintPersonaTokyo => '樱花妹';

  @override
  String get fingerprintPersonaSeoul => '首尔女大';

  @override
  String get fingerprintPersonaSingapore => '狮城金融男';

  @override
  String get fingerprintPersonaBeijing => '老北京扛麦郎';

  @override
  String get fingerprintSalesCountry => '销售地';

  @override
  String get fingerprintChineseModel => '国行';

  @override
  String get fingerprintChineseModelTip =>
      '这是在中国大陆销售的版本。网站读不到，但装在这台电脑上的软件都读得到。';

  @override
  String get fingerprintChineseBrowserTip => '这是国产浏览器。';

  @override
  String get fingerprintChinaTip => '会让人看出和中国有关。';

  @override
  String get fingerprintOutdatedTip => '版本太旧了，更新一下。';

  @override
  String get fingerprintAlteredTip => '不像正常电脑的样子，可能被插件或隐私设置改过。';

  @override
  String get fingerprintBrowserLanguageTip =>
      '一键匹配只改系统。浏览器没跟着变的话，要在浏览器自己的设置里改。';

  @override
  String get fingerprintChineseLanguageTip => '语言列表里有中文，一键匹配不会删掉它，要在系统设置里自己删。';
}
