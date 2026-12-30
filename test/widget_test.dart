import 'package:flutter_test/flutter_test.dart';
import 'package:note_wall/models/note.dart';

void main() {
  test('标签按逗号拆分并去空白', () {
    final n = Note(title: 't', content: 'c', tags: ' 学习 , Flutter ,,');
    expect(n.tagList, ['学习', 'Flutter']);
  });

  test('Note 的 map 往返保持一致', () {
    final n = Note(
      title: '标题',
      content: '正文内容',
      color: 3,
      tags: 'a,b',
      pinned: true,
    ).copyWith(id: 7);
    final back = Note.fromMap(n.toMap());
    expect(back.id, 7);
    expect(back.pinned, isTrue);
    expect(back.color, 3);
    expect(back.tagList, ['a', 'b']);
    expect(back.wordCount, 4);
  });

  test('空标题时预览回退到正文', () {
    final n = Note(title: '  ', content: '只有正文');
    expect(n.preview, '只有正文');
  });
}
