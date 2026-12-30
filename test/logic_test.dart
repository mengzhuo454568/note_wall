import 'package:flutter_test/flutter_test.dart';
import 'package:note_wall/l10n/strings.dart';
import 'package:note_wall/models/ai_result.dart';
import 'package:note_wall/models/note.dart';
import 'package:note_wall/services/local_rules.dart';
import 'package:note_wall/services/prompt_factory.dart';
import 'package:note_wall/theme/app_theme.dart';

/// 不依赖平台的纯逻辑测试：本地规则降级、Prompt 模板、三语文案、模型容错。
void main() {
  test('本地摘要：取前两句，超长截到 60 字加省略号', () {
    expect(LocalRules.summary('第一句。第二句！第三句？'), '第一句。第二句');
    final long = LocalRules.summary('很长很长' * 80);
    expect(long.length, lessThanOrEqualTo(61));
    expect(long.endsWith('…'), isTrue);
    expect(LocalRules.summary('   '), '');
  });

  test('本地标签：从关键词里取、最多 4 个，取不到时用正文前 4 个字兜底', () {
    expect(LocalRules.tags('Flutter 和 Dart 的笔记'), 'Flutter,Dart');
    final many = LocalRules.tags('周四前交实验报告，Flutter 和 Dart 的作业要复习');
    expect(many.split(',').length, lessThanOrEqualTo(4));
    expect(LocalRules.tags('今天天气不错'), '今天天气');
    expect(LocalRules.tags('   '), '随记');
  });

  test('本地改写：口语词替换为书面语', () {
    expect(LocalRules.rewrite('这个搞不定，然后再说'), '这个进行不定，随后再说');
    expect(LocalRules.rewrite('超级好  挺不错'), '非常好 较为不错');
    expect(LocalRules.rewrite('   '), '');
  });

  test('本地待办：只抽取含待办提示词的句子，并带上勾选框', () {
    final out = LocalRules.todo('周五前交实验报告。今天天气不错。记得买牛奶');
    expect(out, contains('- [ ] 周五前交实验报告'));
    expect(out, isNot(contains('天气')));
    expect(out, contains('- [ ] 记得买牛奶'));
    expect(out.split('\n').length, 2);
  });

  test('翻译 Prompt：system 用翻译约束，user 带上目标语言和标题正文', () {
    final vi = PromptFactory.build(AiAction.translate, '周报', '今天写完实验',
        targetLang: 'vi');
    expect(vi.first['role'], 'system');
    expect(vi.first['content'], contains('翻译助手'));
    expect(vi.last['content'], contains('越南语'));
    expect(vi.last['content'], contains('周报'));
    expect(vi.last['content'], contains('今天写完实验'));

    final en = PromptFactory.build(AiAction.translate, '周报', '今天写完实验',
        targetLang: 'en');
    expect(en.last['content'], contains('English'));

    final plain = PromptFactory.build(AiAction.summary, '周报', '今天写完实验');
    expect(plain.last['content'], contains('60'));
  });

  test('摘要 Prompt：要求不超过 60 字并带便签内容', () {
    final msgs = PromptFactory.build(AiAction.summary, '标题A', '正文B');
    expect(msgs.length, 2);
    expect(msgs.last['role'], 'user');
    expect(msgs.last['content'], contains('不超过 60 字'));
    expect(msgs.last['content'], contains('标题A'));
    expect(msgs.last['content'], contains('正文B'));
  });

  test('三语文案：三套都在，越南语/英文与中文不同', () {
    const zh = S('zh');
    const en = S('en');
    const vi = S('vi');
    expect(zh.appName, '便签墙');
    expect(en.appName, 'NoteWall');
    expect(vi.appName, 'Tường ghi chú');
    expect(vi.next, isNot(zh.next));
    expect(en.start, 'Get started');
    expect(vi.start, 'Bắt đầu');
    expect(S('xx').appName, zh.appName); // 未知语言回退中文
  });

  test('便签颜色：越界回退第一色，深色与浅色不同', () {
    expect(AppColors.noteColor(99, false), AppColors.noteLight.first);
    expect(AppColors.noteColor(-1, true), AppColors.noteDark.first);
    expect(AppColors.noteColor(0, false), isNot(AppColors.noteColor(0, true)));
  });

  test('Note.fromMap 缺字段时给默认值，圆点布尔值可往返', () {
    final n = Note.fromMap({'title': '只有标题', 'pinned': 1});
    expect(n.content, '');
    expect(n.lang, 'zh');
    expect(n.color, 0);
    expect(n.pinned, isTrue);
    expect(n.createdAt, greaterThan(0));
    final m = n.toMap();
    expect(m['pinned'], 1);
    expect(Note.fromMap(m).toMap(), m);
  });

  test('NoteTranslation 读写一致', () {
    const t = NoteTranslation(
      noteId: 7,
      lang: 'vi',
      title: 'Tiêu đề',
      content: 'Nội dung',
      updatedAt: 1767225600000,
    );
    final back = NoteTranslation.fromMap(t.toMap());
    expect(back.noteId, 7);
    expect(back.lang, 'vi');
    expect(back.title, t.title);
    expect(back.content, t.content);
    expect(back.updatedAt, t.updatedAt);
  });

  test('AiResult：成功判定与来源标注', () {
    final local = AiResult.localResult('摘要');
    expect(local.ok, isTrue);
    expect(local.sourceLabel('本地规则'), '本地规则');

    final model = AiResult.modelResult('摘要', 'gpt-4o-mini');
    expect(model.sourceLabel('本地规则'), 'gpt-4o-mini');

    final fail = AiResult.failure('errTimeout');
    expect(fail.ok, isFalse);
    expect(fail.errorKey, 'errTimeout');
  });
}
