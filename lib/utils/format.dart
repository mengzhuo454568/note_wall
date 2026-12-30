/// 简单的时间格式化工具（不依赖 intl 初始化，避免 locale 问题）。
String _p2(int v) => v.toString().padLeft(2, '0');

String hhmm(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${_p2(d.hour)}:${_p2(d.minute)}';
}

/// 卡片上的简短时间：当天显示 HH:mm，否则显示 MM-dd。
String cardTime(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  final now = DateTime.now();
  if (d.year == now.year && d.month == now.month && d.day == now.day) {
    return hhmm(ms);
  }
  return '${_p2(d.month)}-${_p2(d.day)}';
}

/// 详情页完整时间：yyyy-MM-dd HH:mm。
String fullTime(int ms) {
  final d = DateTime.fromMillisecondsSinceEpoch(ms);
  return '${d.year}-${_p2(d.month)}-${_p2(d.day)} ${_p2(d.hour)}:${_p2(d.minute)}';
}
