import '../../features/structure/domain/chapter.dart';

abstract interface class BookParser {
  Future<ParsedBook> parse(String filePath);
}
