/// 三语文案（中文 / English / Tiếng Việt）。
/// 用简单的 key-value 表实现，切换语言后整棵树重建，无需重启。
class S {
  final String code;

  const S(this.code);

  static const Map<String, Map<String, String>> _all = {
    'zh': {
      'appName': '便签墙',
      'onboard1Title': '把想法，贴成一墙',
      'onboard1Desc': '随手记下碎片、待办和灵感，变成一张便签。',
      'onboard2Title': '离线也能写',
      'onboard2Desc': '所有便签保存在本地，断网、没配置密钥都不影响记录。',
      'onboard3Title': 'AI 帮你收拾',
      'onboard3Desc': '摘要、打标签、改写、提取待办，没网也能用本地规则。',
      'skip': '跳过',
      'start': '开始使用',
      'next': '下一步',
      'homeSubtitle': '{n} 条便签 · {t} 个标签 · 已保存到本地',
      'searchHint': '搜索便签',
      'emptyTitle': '墙还是空的',
      'emptyDesc': '写下第一条想法，它会贴在这里',
      'emptyCta': '写第一条',
      'filterAll': '全部',
      'editorNew': '新建便签',
      'editorEdit': '编辑便签',
      'titleHint': '再写一点……',
      'contentHint': '记下此刻的想法……',
      'tagsTitle': '标签',
      'addTag': '添加',
      'addTagHint': '输入标签，回车确认',
      'colorTitle': '便签颜色',
      'pinTitle': '置顶',
      'pinSubtitle': '置顶后永远排在墙的最前',
      'savedState': '{n} 字 · {time} 已自动保存',
      'save': '保存',
      'aiAssistant': 'AI 助手',
      'detailTitle': '便签详情',
      'createdLabel': '创建',
      'updatedLabel': '最近修改',
      'wordsLabel': '字数',
      'aiSummaryTitle': 'AI 摘要',
      'copy': '复制',
      'copied': '已复制到剪贴板',
      'delete': '删除',
      'deleteConfirmTitle': '删除这条便签？',
      'deleteConfirmDesc': '删除后无法恢复。',
      'translate': '翻译',
      'translatePick': '选择目标语言',
      'originalTab': '原文',
      'translating': '正在翻译…',
      'translated': '已保存译文',
      'searchTitle': '搜索',
      'cancel': '取消',
      'recentTitle': '最近 7 天',
      'noResults': '没有找到相关便签',
      'resultCount': '{n} 条结果',
      'settingsTitle': '设置',
      'groupModel': '模型与密钥',
      'apiBaseLabel': '接口地址',
      'apiKeyLabel': 'API Key',
      'modelLabel': '模型 ID',
      'testConnection': '测试连接',
      'testing': '测试中…',
      'testOk': '连接成功，耗时 {ms} ms',
      'testFail': '连接失败：{msg}',
      'apiKeySaved': '已保存',
      'groupAppearance': '外观',
      'themeLight': '浅色',
      'themeDark': '深色',
      'themeSystem': '跟随系统',
      'groupData': '数据',
      'exportAll': '导出全部便签',
      'importFile': '从文件导入',
      'clearAll': '清空全部便签',
      'clearConfirmTitle': '清空全部便签？',
      'clearConfirmDesc': '所有便签将被删除，且无法恢复。',
      'groupLanguage': '语言',
      'languageLabel': '界面语言',
      'aboutText': 'NoteWall · 本地优先的便签应用 · 课程期末作业',
      'done': '完成',
      'aiTitle': 'AI 助手',
      'aiSubtitle': '选一个动作，结果不会自动保存',
      'actionSummary': '生成摘要',
      'actionSummaryDesc': '压缩成一句话',
      'actionTags': '自动打标签',
      'actionTagsDesc': '推荐 3–5 个标签',
      'actionRewrite': '改写更书面',
      'actionRewriteDesc': '保留原意，语气更正式',
      'actionTodo': '提取待办',
      'actionTodoDesc': '把正文变成清单',
      'generating': '生成中…',
      'localNotice': '还没配置 API Key，已用本地规则生成',
      'applyToNote': '应用到便签',
      'applied': '已应用',
      'aiEmpty': '没有生成任何内容，换个动作试试',
      'needKeyTranslate': '翻译需要联网并配置模型，请先到设置里填写 API Key',
      'errInvalidKey': '密钥无效或已过期，请到设置里更换',
      'errNetwork': '网络不通，请检查网络后重试',
      'errQuota': '调用太频繁或额度不足，稍后再试',
      'errEmpty': '模型没有返回可用结果，可以再试一次',
      'errTimeout': '请求超时，请稍后重试',
      'errUnknown': '出现未知错误，请稍后重试',
      'imported': '已导入 {n} 条便签',
      'exported': '已导出到：{path}',
      'cleared': '已清空全部便签',
      'noteSaved': '已保存',
      'pinOn': '已置顶',
      'pinOff': '已取消置顶',
    },
    'en': {
      'appName': 'NoteWall',
      'onboard1Title': 'Pin your thoughts\non one wall',
      'onboard1Desc':
          'Capture fragments, todos and ideas as colorful sticky notes.',
      'onboard2Title': 'Write offline',
      'onboard2Desc':
          'Every note is stored on your device. No network, no key, no problem.',
      'onboard3Title': 'AI tidies up',
      'onboard3Desc':
          'Summaries, tags, rewriting and todos — with local rules when offline.',
      'skip': 'Skip',
      'start': 'Get started',
      'next': 'Next',
      'homeSubtitle': '{n} notes · {t} tags · saved locally',
      'searchHint': 'Search notes',
      'emptyTitle': 'Your wall is empty',
      'emptyDesc': 'Write your first idea and it will appear here',
      'emptyCta': 'Write my first note',
      'filterAll': 'All',
      'editorNew': 'New note',
      'editorEdit': 'Edit note',
      'titleHint': 'Write a little more…',
      'contentHint': 'Write down what you are thinking…',
      'tagsTitle': 'Tags',
      'addTag': 'Add',
      'addTagHint': 'Type a tag and press enter',
      'colorTitle': 'Note color',
      'pinTitle': 'Pin to top',
      'pinSubtitle': 'Pinned notes always stay at the front',
      'savedState': '{n} chars · autosaved at {time}',
      'save': 'Save',
      'aiAssistant': 'AI Assistant',
      'detailTitle': 'Note details',
      'createdLabel': 'Created',
      'updatedLabel': 'Updated',
      'wordsLabel': 'Characters',
      'aiSummaryTitle': 'AI summary',
      'copy': 'Copy',
      'copied': 'Copied to clipboard',
      'delete': 'Delete',
      'deleteConfirmTitle': 'Delete this note?',
      'deleteConfirmDesc': 'This action cannot be undone.',
      'translate': 'Translate',
      'translatePick': 'Choose target language',
      'originalTab': 'Original',
      'translating': 'Translating…',
      'translated': 'Translation saved',
      'searchTitle': 'Search',
      'cancel': 'Cancel',
      'recentTitle': 'Last 7 days',
      'noResults': 'No matching notes',
      'resultCount': '{n} results',
      'settingsTitle': 'Settings',
      'groupModel': 'Model & key',
      'apiBaseLabel': 'Base URL',
      'apiKeyLabel': 'API Key',
      'modelLabel': 'Model ID',
      'testConnection': 'Test connection',
      'testing': 'Testing…',
      'testOk': 'Connected in {ms} ms',
      'testFail': 'Connection failed: {msg}',
      'apiKeySaved': 'Saved',
      'groupAppearance': 'Appearance',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'themeSystem': 'System',
      'groupData': 'Data',
      'exportAll': 'Export all notes',
      'importFile': 'Import from file',
      'clearAll': 'Clear all notes',
      'clearConfirmTitle': 'Clear all notes?',
      'clearConfirmDesc': 'Every note will be deleted permanently.',
      'groupLanguage': 'Language',
      'languageLabel': 'App language',
      'aboutText': 'NoteWall · local-first sticky notes · course project',
      'done': 'Done',
      'aiTitle': 'AI Assistant',
      'aiSubtitle': 'Pick an action; nothing is saved automatically',
      'actionSummary': 'Summarize',
      'actionSummaryDesc': 'Compress into one sentence',
      'actionTags': 'Auto tag',
      'actionTagsDesc': 'Suggest 3–5 tags',
      'actionRewrite': 'Rewrite formally',
      'actionRewriteDesc': 'Same meaning, more formal tone',
      'actionTodo': 'Extract todos',
      'actionTodoDesc': 'Turn the text into a checklist',
      'generating': 'Generating…',
      'localNotice': 'No API key yet — generated with local rules',
      'applyToNote': 'Apply to note',
      'applied': 'Applied',
      'aiEmpty': 'Nothing generated, try another action',
      'needKeyTranslate':
          'Translation needs network and a model. Please set your API key first.',
      'errInvalidKey': 'Invalid or expired key. Please update it in Settings.',
      'errNetwork': 'Network unavailable. Check your connection and retry.',
      'errQuota': 'Too many requests or quota exhausted. Try later.',
      'errEmpty': 'The model returned no usable result. Try again.',
      'errTimeout': 'Request timed out. Please try again.',
      'errUnknown': 'Something went wrong. Please try again.',
      'imported': 'Imported {n} notes',
      'exported': 'Exported to: {path}',
      'cleared': 'All notes cleared',
      'noteSaved': 'Saved',
      'pinOn': 'Pinned',
      'pinOff': 'Unpinned',
    },
    'vi': {
      'appName': 'Tường ghi chú',
      'onboard1Title': 'Dán ý tưởng\nlên một bức tường',
      'onboard1Desc':
          'Ghi lại những mảnh ghép, việc cần làm và ý tưởng thành ghi chú màu.',
      'onboard2Title': 'Ghi khi không có mạng',
      'onboard2Desc':
          'Mọi ghi chú được lưu trên máy. Không mạng, không khóa API vẫn ghi được.',
      'onboard3Title': 'AI sắp xếp giúp bạn',
      'onboard3Desc':
          'Tóm tắt, gắn thẻ, viết lại và trích việc — vẫn dùng quy tắc cục bộ khi offline.',
      'skip': 'Bỏ qua',
      'start': 'Bắt đầu',
      'next': 'Tiếp tục',
      'homeSubtitle': '{n} ghi chú · {t} thẻ · đã lưu cục bộ',
      'searchHint': 'Tìm ghi chú',
      'emptyTitle': 'Bức tường còn trống',
      'emptyDesc': 'Viết ý tưởng đầu tiên, nó sẽ xuất hiện ở đây',
      'emptyCta': 'Viết ghi chú đầu tiên',
      'filterAll': 'Tất cả',
      'editorNew': 'Ghi chú mới',
      'editorEdit': 'Sửa ghi chú',
      'titleHint': 'Viết thêm một chút…',
      'contentHint': 'Ghi lại điều bạn đang nghĩ…',
      'tagsTitle': 'Thẻ',
      'addTag': 'Thêm',
      'addTagHint': 'Nhập thẻ rồi nhấn enter',
      'colorTitle': 'Màu ghi chú',
      'pinTitle': 'Ghim lên đầu',
      'pinSubtitle': 'Ghi chú ghim luôn đứng đầu tường',
      'savedState': '{n} ký tự · tự động lưu lúc {time}',
      'save': 'Lưu',
      'aiAssistant': 'Trợ lý AI',
      'detailTitle': 'Chi tiết ghi chú',
      'createdLabel': 'Tạo lúc',
      'updatedLabel': 'Sửa lần cuối',
      'wordsLabel': 'Số ký tự',
      'aiSummaryTitle': 'Tóm tắt AI',
      'copy': 'Sao chép',
      'copied': 'Đã sao chép',
      'delete': 'Xóa',
      'deleteConfirmTitle': 'Xóa ghi chú này?',
      'deleteConfirmDesc': 'Không thể hoàn tác sau khi xóa.',
      'translate': 'Dịch',
      'translatePick': 'Chọn ngôn ngữ đích',
      'originalTab': 'Nguyên văn',
      'translating': 'Đang dịch…',
      'translated': 'Đã lưu bản dịch',
      'searchTitle': 'Tìm kiếm',
      'cancel': 'Hủy',
      'recentTitle': '7 ngày gần đây',
      'noResults': 'Không tìm thấy ghi chú phù hợp',
      'resultCount': '{n} kết quả',
      'settingsTitle': 'Cài đặt',
      'groupModel': 'Mô hình & khóa',
      'apiBaseLabel': 'Địa chỉ API',
      'apiKeyLabel': 'API Key',
      'modelLabel': 'Model ID',
      'testConnection': 'Kiểm tra kết nối',
      'testing': 'Đang kiểm tra…',
      'testOk': 'Kết nối thành công sau {ms} ms',
      'testFail': 'Kết nối thất bại: {msg}',
      'apiKeySaved': 'Đã lưu',
      'groupAppearance': 'Giao diện',
      'themeLight': 'Sáng',
      'themeDark': 'Tối',
      'themeSystem': 'Theo hệ thống',
      'groupData': 'Dữ liệu',
      'exportAll': 'Xuất tất cả ghi chú',
      'importFile': 'Nhập từ tệp',
      'clearAll': 'Xóa toàn bộ ghi chú',
      'clearConfirmTitle': 'Xóa toàn bộ ghi chú?',
      'clearConfirmDesc': 'Tất cả ghi chú sẽ bị xóa vĩnh viễn.',
      'groupLanguage': 'Ngôn ngữ',
      'languageLabel': 'Ngôn ngữ giao diện',
      'aboutText': 'NoteWall · ghi chú ưu tiên cục bộ · đồ án môn học',
      'done': 'Xong',
      'aiTitle': 'Trợ lý AI',
      'aiSubtitle': 'Chọn một thao tác, kết quả không tự lưu',
      'actionSummary': 'Tạo tóm tắt',
      'actionSummaryDesc': 'Rút gọn thành một câu',
      'actionTags': 'Gắn thẻ tự động',
      'actionTagsDesc': 'Gợi ý 3–5 thẻ',
      'actionRewrite': 'Viết lại trang trọng',
      'actionRewriteDesc': 'Giữ ý, giọng văn trang trọng hơn',
      'actionTodo': 'Trích việc cần làm',
      'actionTodoDesc': 'Biến nội dung thành danh sách',
      'generating': 'Đang tạo…',
      'localNotice': 'Chưa có API Key — đã dùng quy tắc cục bộ',
      'applyToNote': 'Áp dụng vào ghi chú',
      'applied': 'Đã áp dụng',
      'aiEmpty': 'Không có nội dung, thử thao tác khác',
      'needKeyTranslate':
          'Dịch cần mạng và mô hình. Hãy nhập API Key trong Cài đặt trước.',
      'errInvalidKey': 'Khóa không hợp lệ hoặc đã hết hạn. Vui lòng đổi trong Cài đặt.',
      'errNetwork': 'Không có mạng. Kiểm tra kết nối rồi thử lại.',
      'errQuota': 'Gọi quá nhiều hoặc hết hạn mức. Thử lại sau.',
      'errEmpty': 'Mô hình không trả về kết quả. Thử lại nhé.',
      'errTimeout': 'Yêu cầu quá thời gian. Thử lại sau.',
      'errUnknown': 'Đã xảy ra lỗi. Thử lại sau.',
      'imported': 'Đã nhập {n} ghi chú',
      'exported': 'Đã xuất tới: {path}',
      'cleared': 'Đã xóa toàn bộ ghi chú',
      'noteSaved': 'Đã lưu',
      'pinOn': 'Đã ghim',
      'pinOff': 'Đã bỏ ghim',
    },
  };

  String _t(String key) {
    final map = _all[code] ?? _all['zh']!;
    return map[key] ?? _all['zh']![key] ?? key;
  }

  String get appName => _t('appName');
  String get onboard1Title => _t('onboard1Title');
  String get onboard1Desc => _t('onboard1Desc');
  String get onboard2Title => _t('onboard2Title');
  String get onboard2Desc => _t('onboard2Desc');
  String get onboard3Title => _t('onboard3Title');
  String get onboard3Desc => _t('onboard3Desc');
  String get skip => _t('skip');
  String get start => _t('start');
  String get next => _t('next');
  String homeSubtitle(int notes, int tags) => _t('homeSubtitle')
      .replaceAll('{n}', '$notes')
      .replaceAll('{t}', '$tags');
  String get searchHint => _t('searchHint');
  String get emptyTitle => _t('emptyTitle');
  String get emptyDesc => _t('emptyDesc');
  String get emptyCta => _t('emptyCta');
  String get filterAll => _t('filterAll');
  String get editorNew => _t('editorNew');
  String get editorEdit => _t('editorEdit');
  String get titleHint => _t('titleHint');
  String get contentHint => _t('contentHint');
  String get tagsTitle => _t('tagsTitle');
  String get addTag => _t('addTag');
  String get addTagHint => _t('addTagHint');
  String get colorTitle => _t('colorTitle');
  String get pinTitle => _t('pinTitle');
  String get pinSubtitle => _t('pinSubtitle');
  String savedState(int count, String time) =>
      _t('savedState').replaceAll('{n}', '$count').replaceAll('{time}', time);
  String get save => _t('save');
  String get aiAssistant => _t('aiAssistant');
  String get detailTitle => _t('detailTitle');
  String get createdLabel => _t('createdLabel');
  String get updatedLabel => _t('updatedLabel');
  String get wordsLabel => _t('wordsLabel');
  String get aiSummaryTitle => _t('aiSummaryTitle');
  String get copy => _t('copy');
  String get copied => _t('copied');
  String get delete => _t('delete');
  String get deleteConfirmTitle => _t('deleteConfirmTitle');
  String get deleteConfirmDesc => _t('deleteConfirmDesc');
  String get translate => _t('translate');
  String get translatePick => _t('translatePick');
  String get originalTab => _t('originalTab');
  String get translating => _t('translating');
  String get translated => _t('translated');
  String get searchTitle => _t('searchTitle');
  String get cancel => _t('cancel');
  String get recentTitle => _t('recentTitle');
  String get noResults => _t('noResults');
  String resultCount(int n) => _t('resultCount').replaceAll('{n}', '$n');
  String get settingsTitle => _t('settingsTitle');
  String get groupModel => _t('groupModel');
  String get apiBaseLabel => _t('apiBaseLabel');
  String get apiKeyLabel => _t('apiKeyLabel');
  String get modelLabel => _t('modelLabel');
  String get testConnection => _t('testConnection');
  String get testing => _t('testing');
  String testOk(int ms) => _t('testOk').replaceAll('{ms}', '$ms');
  String testFail(String msg) => _t('testFail').replaceAll('{msg}', msg);
  String get apiKeySaved => _t('apiKeySaved');
  String get groupAppearance => _t('groupAppearance');
  String get themeLight => _t('themeLight');
  String get themeDark => _t('themeDark');
  String get themeSystem => _t('themeSystem');
  String get groupData => _t('groupData');
  String get exportAll => _t('exportAll');
  String get importFile => _t('importFile');
  String get clearAll => _t('clearAll');
  String get clearConfirmTitle => _t('clearConfirmTitle');
  String get clearConfirmDesc => _t('clearConfirmDesc');
  String get groupLanguage => _t('groupLanguage');
  String get languageLabel => _t('languageLabel');
  String get aboutText => _t('aboutText');
  String get done => _t('done');
  String get aiTitle => _t('aiTitle');
  String get aiSubtitle => _t('aiSubtitle');
  String get actionSummary => _t('actionSummary');
  String get actionSummaryDesc => _t('actionSummaryDesc');
  String get actionTags => _t('actionTags');
  String get actionTagsDesc => _t('actionTagsDesc');
  String get actionRewrite => _t('actionRewrite');
  String get actionRewriteDesc => _t('actionRewriteDesc');
  String get actionTodo => _t('actionTodo');
  String get actionTodoDesc => _t('actionTodoDesc');
  String get generating => _t('generating');
  String get localNotice => _t('localNotice');
  String get applyToNote => _t('applyToNote');
  String get applied => _t('applied');
  String get aiEmpty => _t('aiEmpty');
  String get needKeyTranslate => _t('needKeyTranslate');
  String error(String key) {
    switch (key) {
      case 'errInvalidKey':
        return _t('errInvalidKey');
      case 'errNetwork':
        return _t('errNetwork');
      case 'errQuota':
        return _t('errQuota');
      case 'errEmpty':
        return _t('errEmpty');
      case 'errTimeout':
        return _t('errTimeout');
      case 'needKeyTranslate':
        return _t('needKeyTranslate');
      default:
        return _t('errUnknown');
    }
  }

  String imported(int n) => _t('imported').replaceAll('{n}', '$n');
  String exported(String path) => _t('exported').replaceAll('{path}', path);
  String get cleared => _t('cleared');
  String get noteSaved => _t('noteSaved');
  String get pinOn => _t('pinOn');
  String get pinOff => _t('pinOff');
}
