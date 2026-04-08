/// Data models for Bible structure
/// 
/// Hierarchy: Testament -> Book -> Chapter -> Verse

class BibleMetadata {
  final String title;
  final String subtitle;
  final String version;
  final String language;
  final int booksCount;
  final Map<String, TestamentInfo> testaments;

  BibleMetadata({
    required this.title,
    required this.subtitle,
    required this.version,
    required this.language,
    required this.booksCount,
    required this.testaments,
  });

  factory BibleMetadata.fromJson(Map<String, dynamic> json) {
    final testamentsJson = json['testaments'] as Map<String, dynamic>? ?? {};
    return BibleMetadata(
      title: json['title'] ?? 'Киелі Жазу',
      subtitle: json['subtitle'] ?? '',
      version: json['version'] ?? '1.0',
      language: json['language'] ?? 'kk',
      booksCount: json['books_count'] ?? 66,
      testaments: testamentsJson.map(
        (key, value) => MapEntry(key, TestamentInfo.fromJson(value)),
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    'title': title,
    'subtitle': subtitle,
    'version': version,
    'language': language,
    'books_count': booksCount,
    'testaments': testaments.map((k, v) => MapEntry(k, v.toJson())),
  };
}

class TestamentInfo {
  final String name;
  final String? englishName;
  final int booksCount;

  TestamentInfo({
    required this.name,
    this.englishName,
    required this.booksCount,
  });

  factory TestamentInfo.fromJson(Map<String, dynamic> json) {
    return TestamentInfo(
      name: json['name'] ?? '',
      englishName: json['english_name'],
      booksCount: json['books_count'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'english_name': englishName,
    'books_count': booksCount,
  };
}

class Book {
  final String id;
  final String name;
  final String kazakhName;
  final String testament;
  final int chapterCount;
  final List<Chapter> chapters;

  Book({
    required this.id,
    required this.name,
    required this.kazakhName,
    required this.testament,
    required this.chapterCount,
    required this.chapters,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final chaptersJson = json['chapters'] as List? ?? [];
    return Book(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      kazakhName: json['kazakh_name'] ?? '',
      testament: json['testament'] ?? 'taurat',
      chapterCount: json['chapter_count'] ?? 0,
      chapters: chaptersJson.map((c) => Chapter.fromJson(c)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kazakh_name': kazakhName,
    'testament': testament,
    'chapter_count': chapterCount,
    'chapters': chapters.map((c) => c.toJson()).toList(),
  };

  /// Get Kazakh abbreviation for the book
  String get abbreviation {
    const abbreviations = {
      'gen': 'ЖАР', 'exo': 'ШЫҒ', 'lev': 'ЛЕВ', 'num': 'САН', 'deu': 'ЗАҢ',
      'jos': 'ЖОС', 'jdg': 'СОТ', 'rut': 'РҰТ', '1sa': '1СМ', '2sa': '2СМ',
      '1ki': '1ПА', '2ki': '2ПА', '1ch': '1ШЖ', '2ch': '2ШЖ', 'ezr': 'ЕЗР',
      'neh': 'НЕХ', 'est': 'ЕСТ', 'job': 'АЙЫ', 'psa': 'ЗАБ', 'pro': 'НАҚ',
      'ecc': 'УАҒ', 'sng': 'СҮЙ', 'isa': 'ИША', 'jer': 'ЕРМ', 'lam': 'ЖОҚ',
      'ezk': 'ЕЗК', 'dan': 'ДАН', 'hos': 'ҺОШ', 'jol': 'ЖОЛ', 'amo': 'АМО',
      'oba': 'ОБА', 'jon': 'ЙҰН', 'mic': 'МИХ', 'nam': 'НАХ', 'hab': 'ХАБ',
      'zep': 'СОФ', 'hag': 'ХАГ', 'zec': 'ЗАХ', 'mal': 'МАЛ',
      'mat': 'МАТ', 'mrk': 'МАР', 'luk': 'ЛҰҚ', 'jhn': 'ЖОХ', 'act': 'ЕЛШ',
      'rom': 'РОМ', '1co': '1КР', '2co': '2КР', 'gal': 'ГАЛ', 'eph': 'ЕФС',
      'php': 'ФЛП', 'col': 'КОЛ', '1th': '1СЛ', '2th': '2СЛ', '1ti': '1ТМ',
      '2ti': '2ТМ', 'tit': 'ТИТ', 'phm': 'ФЛМ', 'heb': 'ЕБР', 'jas': 'ЖҚБ',
      '1pe': '1ПТ', '2pe': '2ПТ', '1jn': '1ЖХ', '2jn': '2ЖХ', '3jn': '3ЖХ',
      'jud': 'ЖҺД', 'rev': 'АЙН',
    };
    final abbr = abbreviations[id.toLowerCase()];
    if (abbr != null) return abbr;
    final len = kazakhName.length < 3 ? kazakhName.length : 3;
    return kazakhName.substring(0, len).toUpperCase();
  }

  bool get isOldTestament => testament == 'taurat';
  bool get isNewTestament => testament == 'injil';
}

class Chapter {
  final int number;
  final String summary;
  final List<Verse> verses;

  Chapter({
    required this.number,
    required this.summary,
    required this.verses,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    final versesJson = json['verses'] as List? ?? [];
    return Chapter(
      number: json['number'] ?? 0,
      summary: json['summary'] ?? '',
      verses: versesJson.map((v) => Verse.fromJson(v)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'number': number,
    'summary': summary,
    'verses': verses.map((v) => v.toJson()).toList(),
  };

  int get verseCount => verses.length;
}

class Verse {
  final int number;
  final String text;

  Verse({
    required this.number,
    required this.text,
  });

  factory Verse.fromJson(Map<String, dynamic> json) {
    return Verse(
      number: json['number'] ?? 0,
      text: json['text'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'number': number,
    'text': text,
  };
}

class VerseReference {
  final String bookId;
  final int chapter;
  final int verse;

  VerseReference({
    required this.bookId,
    required this.chapter,
    required this.verse,
  });

  factory VerseReference.fromString(String ref) {
    final parts = ref.split(':');
    return VerseReference(
      bookId: parts.isNotEmpty ? parts[0] : '',
      chapter: parts.length > 1 ? int.tryParse(parts[1]) ?? 1 : 1,
      verse: parts.length > 2 ? int.tryParse(parts[2]) ?? 1 : 1,
    );
  }

  @override
  String toString() => '$bookId:$chapter:$verse';

  VerseReference copyWith({String? bookId, int? chapter, int? verse}) {
    return VerseReference(
      bookId: bookId ?? this.bookId,
      chapter: chapter ?? this.chapter,
      verse: verse ?? this.verse,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerseReference &&
        other.bookId == bookId &&
        other.chapter == chapter &&
        other.verse == verse;
  }

  @override
  int get hashCode => Object.hash(bookId, chapter, verse);
}

class BibleData {
  final BibleMetadata metadata;
  final List<Book> books;

  BibleData({
    required this.metadata,
    required this.books,
  });

  factory BibleData.fromJson(Map<String, dynamic> json) {
    final booksJson = json['books'] as List? ?? [];
    return BibleData(
      metadata: BibleMetadata.fromJson(json['metadata'] ?? {}),
      books: booksJson.map((b) => Book.fromJson(b)).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
    'metadata': metadata.toJson(),
    'books': books.map((b) => b.toJson()).toList(),
  };

  List<Book> getBooksByTestament(String testament) {
    return books.where((b) => b.testament == testament).toList();
  }

  List<Book> get oldTestamentBooks => getBooksByTestament('taurat');
  List<Book> get newTestamentBooks => getBooksByTestament('injil');

  Book? getBookById(String id) {
    try {
      return books.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }

  Verse? getVerse(VerseReference ref) {
    final book = getBookById(ref.bookId);
    if (book == null) return null;
    try {
      final chapter = book.chapters.firstWhere((c) => c.number == ref.chapter);
      return chapter.verses.firstWhere((v) => v.number == ref.verse);
    } catch (_) {
      return null;
    }
  }
}
