import 'package:flutter_test/flutter_test.dart';

import 'package:cuoti_wisdom_tree/features/structure/domain/anchor_match.dart';
import 'package:cuoti_wisdom_tree/features/structure/domain/knowledge_node.dart';

KnowledgeNode _node({
  required String id,
  String? anchorText,
  String? parentId,
}) {
  return KnowledgeNode(
    id: id,
    bookId: 'book-1',
    chapterId: 'chapter-1',
    parentId: parentId,
    level: 1,
    title: '节点 $id',
    anchorPath: '第一章/第一节',
    anchorText: anchorText,
    origin: KnowledgeOrigin.toc,
  );
}

void main() {
  group('锚点匹配三级策略', () {
    test('精确命中返回段落下标', () {
      final match = matchAnchor(
        paragraphs: ['第一段内容', '合同因欺诈而可撤销', '第三段内容'],
        anchorText: '合同因欺诈而可撤销',
      );

      expect(match.kind, AnchorMatchKind.exact);
      expect(match.paragraphIndex, 1);
      expect(match.needsReanchor, isFalse);
    });

    test('标点与空白差异不影响精确匹配', () {
      final match = matchAnchor(
        paragraphs: ['合同因欺诈，而可撤销。'],
        anchorText: '合同因欺诈而可撤销',
      );

      expect(match.kind, AnchorMatchKind.exact);
      expect(match.paragraphIndex, 0);
    });

    test('换版次后按前二十字模糊命中', () {
      final match = matchAnchor(
        paragraphs: ['本章讨论意思表示瑕疵的法律后果及其救济途径的规定'],
        anchorText: '本章讨论意思表示瑕疵的法律后果及其救济途径的规定（第二版修订）',
      );

      expect(match.kind, AnchorMatchKind.fuzzy);
      expect(match.paragraphIndex, 0);
    });

    test('完全找不到时退回章首并标记待重新锚定', () {
      final match = matchAnchor(
        paragraphs: ['完全不同的段落'],
        anchorText: '已经被删除的旧段落',
      );

      expect(match.kind, AnchorMatchKind.chapterFallback);
      expect(match.paragraphIndex, isNull);
      expect(match.needsReanchor, isTrue);
    });

    test('锚点为空或本章无段落时同样退回章首', () {
      expect(
        matchAnchor(paragraphs: ['段落'], anchorText: null).needsReanchor,
        isTrue,
      );
      expect(
        matchAnchor(paragraphs: const [], anchorText: '段落').needsReanchor,
        isTrue,
      );
    });
  });

  group('原文到错题', () {
    test('找出锚点落在该段落上的节点', () {
      final nodes = [
        _node(id: 'a', anchorText: '合同因欺诈而可撤销'),
        _node(id: 'b', anchorText: '完全无关的另一段'),
      ];

      final owners = nodesForParagraph(nodes, '合同因欺诈而可撤销。');

      expect(owners.map((node) => node.id), ['a']);
    });

    test('段落包含节点锚点前缀时也算命中', () {
      final nodes = [_node(id: 'a', anchorText: '意思表示瑕疵的救济')];

      final owners = nodesForParagraph(nodes, '意思表示瑕疵的救济包括撤销与变更两种方式');

      expect(owners.single.id, 'a');
    });

    test('无锚点的节点不会误挂到任意段落', () {
      final owners = nodesForParagraph([_node(id: 'a')], '任意段落');

      expect(owners, isEmpty);
    });
  });
}
