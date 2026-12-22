import 'package:fl_clash/views/profiles/panel/attacks_regions.dart';

const _regionalIndicatorA = 0x1F1E6;

final _flag = RegExp(r'(\p{RI})(\p{RI})', unicode: true);

/// Cities and short names, which the region table lacks.
const _aliases = <String, List<String>>{
  'HK': ['香港', '深港', '沪港', '京港', '广港', 'Hong Kong', 'HongKong'],
  'TW': ['台湾', '台灣', '台北', '新北', '彰化', '台中', '高雄', 'Taiwan', 'Taipei'],
  'MO': ['澳门', '澳門', 'Macau', 'Macao'],
  'JP': [
    '东京', '東京', '大阪', '埼玉', '沪日', '广日', '深日', '京日', //
    'Tokyo', 'Osaka', 'Saitama',
  ],
  'KR': ['首尔', '首爾', '春川', '韩国', '韓國', '沪韩', 'Seoul', 'Chuncheon', 'Korea'],
  'SG': ['狮城', '獅城', '广新', '深新', '沪新', 'Singapore'],
  'US': [
    '洛杉矶', '洛杉磯', '圣何塞', '圣荷西', '硅谷', '西雅图', '旧金山', '芝加哥', //
    '纽约', '达拉斯', '凤凰城', '迈阿密', '亚特兰大', '拉斯维加斯', '波特兰', '弗里蒙特',
    '费利蒙', '阿什本', '美國', '沪美', '广美', '深美', '京美', 'Los Angeles', 'San Jose',
    'Silicon Valley', 'Seattle', 'San Francisco', 'Chicago', 'New York',
    'New Jersey', 'New Mexico', 'Dallas', 'Phoenix', 'Miami', 'Atlanta',
    'Las Vegas', 'Portland', 'Fremont', 'Ashburn', 'USA', 'America',
  ],
  'CA': ['多伦多', '温哥华', '蒙特利尔', 'Toronto', 'Vancouver', 'Montreal'],
  'GB': ['伦敦', '倫敦', '曼彻斯特', '英國', 'London', 'Manchester', 'England'],
  'DE': ['法兰克福', '柏林', '慕尼黑', '纽伦堡', '德國', 'Frankfurt', 'Berlin', 'Munich'],
  'FR': ['巴黎', '法國', 'Paris'],
  'NL': ['阿姆斯特丹', '荷蘭', 'Amsterdam', 'Holland'],
  'RU': ['莫斯科', '圣彼得堡', '伯力', '新西伯利亚', 'Moscow', 'Khabarovsk'],
  'AU': ['悉尼', '墨尔本', 'Sydney', 'Melbourne'],
  'IN': ['孟买', '班加罗尔', 'Mumbai', 'Bangalore'],
  'AE': ['迪拜', '阿联酋', 'Dubai'],
  'TR': ['伊斯坦布尔', 'Istanbul', 'Turkey'],
  'TH': ['曼谷', 'Bangkok'],
  'VN': ['胡志明', '河内', 'Hanoi', 'Ho Chi Minh'],
  'MY': ['吉隆坡', '马来西亚', 'Kuala Lumpur'],
  'PH': ['马尼拉', 'Manila'],
  'ID': ['雅加达', 'Jakarta'],
  'BR': ['圣保罗', 'Sao Paulo'],
  'CH': ['苏黎世', 'Zurich'],
  'SE': ['斯德哥尔摩', 'Stockholm'],
  'IT': ['米兰', 'Milan'],
  'ES': ['马德里', 'Madrid'],
  'FI': ['赫尔辛基', 'Helsinki'],
  'PL': ['华沙', 'Warsaw'],
};

/// Codes too short to match in lower case or inside a word.
const _codes = <String, String>{
  'HK': 'HK', 'HKG': 'HK', 'TW': 'TW', 'TPE': 'TW', 'JP': 'JP', 'JPN': 'JP', //
  'NRT': 'JP', 'KIX': 'JP', 'KR': 'KR', 'ICN': 'KR', 'SG': 'SG', 'SGP': 'SG',
  'US': 'US', 'LA': 'US', 'LAX': 'US', 'SJC': 'US', 'SFO': 'US', 'SEA': 'US',
  'NYC': 'US', 'UK': 'GB', 'GB': 'GB', 'DE': 'DE', 'FRA': 'DE', 'FR': 'FR',
  'NL': 'NL', 'AMS': 'NL', 'CA': 'CA', 'AU': 'AU', 'RU': 'RU', 'TR': 'TR',
};

final Map<String, String> _names = {
  for (final code in attackRegionCodes)
    // "中国香港" is Hong Kong, and a relay from China leaves elsewhere.
    if (code != 'CN')
      for (final locale in const ['zh', 'en'])
        if (attackRegionName(code, locale) case final name?)
          name.toLowerCase(): code,
  for (final MapEntry(key: code, value: names) in _aliases.entries)
    for (final name in names) name.toLowerCase(): code,
};

/// The longest name first, so 尼日利亚 is not read as 尼日.
final _namePattern = () {
  final names = _names.keys.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  final latin = RegExp(r'^[a-z]');
  final alternatives = names.map(
    (name) => latin.hasMatch(name)
        ? '(?<![a-z])${RegExp.escape(name)}(?![a-z])'
        : RegExp.escape(name),
  );
  return RegExp(alternatives.join('|'), caseSensitive: false);
}();

final _codePattern = RegExp(
  '(?<![A-Za-z&])(?:${_codes.keys.join('|')})(?![A-Za-z&])',
);

/// The country a node's name gives away: its flag, else a place it spells out,
/// else a code; null where it names none.
String? countryInName(String name) {
  if (_flag.firstMatch(name) case final flag?) {
    return String.fromCharCodes([
      for (final letter in [flag[1]!, flag[2]!])
        letter.runes.single - _regionalIndicatorA + 0x41,
    ]);
  }
  if (_namePattern.firstMatch(name) case final place?) {
    return _names[place[0]!.toLowerCase()];
  }
  return _codes[_codePattern.firstMatch(name)?[0]];
}
