import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

/// Các khóa bắt buộc ở cấp trên cùng của một bản ghi manifest,
/// theo schema gốc `content_pipeline/manifest.schema.json`
/// (contract S1-01 §5.3).
const List<String> _requiredKeys = [
  'image_id',
  'theme',
  'level',
  'title',
  'creator',
  'creation_year',
  'source',
  'rights',
  'image',
  'text',
  'reviewed_by',
  'reviewed_on',
];

/// How the jigsaw board frames a picture (contract
/// CROP-1 §2.6). Only the two values of the 91-picture
/// stage exist here: `"original_ratio"` is reserved for
/// the 34-picture PR and must be rejected until the
/// runtime can draw it; the loader rejects it (and any
/// other value or type) with a [FormatException].
enum JigsawFraming { full, focalCrop }

/// Một hình đã nạp từ manifest. Bất biến (contract S1-01, SA-4).
class PuzzleAsset {
  final String id;
  final String theme;
  final int level;
  final String title;
  final String textEn;

  /// Câu ghép chữ đã biên tập (`text.en_word`, contract
  /// S2-01 SA-WP-2): null khi bản ghi không có field —
  /// asset đó không hỗ trợ word mode.
  final String? textEnWord;

  /// Các đáp án thay thế đầy đủ (`text.en_alt`, contract
  /// S2-01 SA-WP-3): danh sách không sửa được, rỗng khi
  /// bản ghi không có field. Luật cùng multiset khóa do
  /// AnswerValidator (engine E4) giữ, không kiểm ở đây.
  final List<String> textEnAlt;

  /// Cờ masterpiece (contract S3-04a, SA-MP-1): field
  /// tùy chọn `masterpiece` ở cấp bản ghi; vắng thì
  /// false. Validator giữ luật cờ ↔ vị trí 24; ở đây
  /// chỉ đọc giá trị.
  final bool masterpiece;
  final String playPath;
  final String thumbPath;
  final String creator;
  final String institution;

  /// Focal point for cover crops (contract UI-5 §2.8):
  /// the record's optional `focal: [x, y]`, each axis
  /// in [-1, 1], mapped to `Alignment(x, y)`. Absent
  /// record field → centre (0, 0); a present value
  /// outside [-1, 1] is clamped to the edge at load
  /// (the validator rejects it in the manifest
  /// itself — the clamp is the second line of
  /// defence, §2.8.2).
  final double focalX;
  final double focalY;

  /// Contract CROP-1 §2.6 (see [JigsawFraming]):
  /// absent manifest field means [JigsawFraming.full];
  /// the presence of `focal` is never the crop flag.
  final JigsawFraming jigsawFraming;

  /// The creation year as display text (contract
  /// UI-5 §2.2/§2.8): an integer `creation_year`
  /// becomes its decimal string, a string stays
  /// verbatim, anything else is empty.
  final String creationYearText;

  const PuzzleAsset({
    required this.id,
    required this.theme,
    required this.level,
    required this.title,
    required this.textEn,
    this.textEnWord,
    this.textEnAlt = const [],
    this.masterpiece = false,
    required this.playPath,
    required this.thumbPath,
    required this.creator,
    required this.institution,
    this.focalX = 0,
    this.focalY = 0,
    this.jigsawFraming = JigsawFraming.full,
    this.creationYearText = '',
  });
}

/// The creator's name as Home's author lines
/// print it (contract ALBUM-1 §2.5): the part in
/// parentheses is dropped — the former name
/// ("Fitz Henry Lane (formerly Fitz Hugh Lane)"),
/// the epithet ("Henri Rousseau (le Douanier)"),
/// the regnal number ("Nicolaes Visscher (I)").
/// The manifest keeps the full cataloguing name
/// in [PuzzleAsset.creator]; this helper shortens
/// it for the lines ALBUM-1 owns (Home's panel
/// and its rotation line). It is not every
/// display form in the app: the play screen's
/// credit is #205's keeping and prints the name
/// as it stands (verdict 8198147952). A name
/// without parentheses stands unchanged, and
/// the space the parentheses leave behind is
/// closed up.
String displayCreatorName(String raw) {
  final stripped = raw.replaceAll(RegExp(r'\s*\([^)]*\)'), '');
  return stripped.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Đọc `content/manifest.json`, kiểm cấu trúc theo contract
/// S1-01 (SA-3) và trả danh sách [PuzzleAsset] theo đúng thứ
/// tự mảng. Luật bản quyền của validator Python không lặp lại
/// ở đây; lỗi cấu trúc đầu tiên gặp phải ném [FormatException]
/// toàn cục.
class AssetLoader {
  /// Đường dẫn manifest mặc định (tương đối so với asset root
  /// của app, khớp cây §1: content/manifest.json).
  static const String manifestPath = 'content/manifest.json';

  final Future<String> Function(String) _loadString;

  /// [loadString] tùy chọn: hàm đọc chuỗi theo đường dẫn, mặc
  /// định là `rootBundle.loadString`. Test tiêm hàm giả.
  AssetLoader({Future<String> Function(String)? loadString})
    : _loadString = loadString ?? rootBundle.loadString;

  /// Đọc manifest tại [manifestPath], kiểm cấu trúc, trả danh
  /// sách theo đúng thứ tự mảng. Ném [FormatException] ở bản
  /// ghi hỏng đầu tiên.
  Future<List<PuzzleAsset>> load() async {
    final body = await _loadString(manifestPath);
    final decoded = jsonDecode(body);
    if (decoded is! List) {
      throw const FormatException('manifest top level must be a JSON array');
    }
    return [for (final record in decoded) _parseRecord(record)];
  }

  PuzzleAsset _parseRecord(Object? raw) {
    if (raw is! Map<String, dynamic>) {
      throw const FormatException('manifest record must be a JSON object');
    }
    for (final key in _requiredKeys) {
      if (!raw.containsKey(key)) {
        throw FormatException('manifest record is missing "$key"');
      }
    }
    final id = _stringField(raw, 'image_id');
    final theme = _stringField(raw, 'theme');
    final title = _stringField(raw, 'title');
    _stringField(raw, 'reviewed_by');
    _stringField(raw, 'reviewed_on');
    final level = _intField(raw, 'level');
    final creationYearText = _creationYearField(raw);
    final focal = _focalField(raw);
    final (focalX, focalY) = focal;
    final creator = _objectField(raw, 'creator');
    final source = _objectField(raw, 'source');
    _objectField(raw, 'rights');
    _objectField(raw, 'image');
    final text = _objectField(raw, 'text');

    if (id.isEmpty) {
      throw const FormatException(
        'manifest field "image_id" must not be empty',
      );
    }
    if (theme.isEmpty) {
      throw const FormatException('manifest field "theme" must not be empty');
    }
    if (title.isEmpty) {
      throw const FormatException('manifest field "title" must not be empty');
    }
    final textEn = _stringField(text, 'en');
    if (textEn.isEmpty) {
      throw const FormatException('manifest field "text.en" must not be empty');
    }
    // SA-WP-2: text.en_word tùy chọn — có mặt thì phải là
    // chuỗi không rỗng; vắng thì textEnWord là null.
    String? textEnWord;
    if (text.containsKey('en_word')) {
      final value = _stringField(text, 'en_word');
      if (value.isEmpty) {
        throw const FormatException(
          'manifest field "text.en_word" must not be empty',
        );
      }
      textEnWord = value;
    }
    // SA-WP-3: text.en_alt tùy chọn — có mặt thì phải là
    // mảng chuỗi không rỗng phần tử; vắng thì rỗng.
    var textEnAlt = const <String>[];
    if (text.containsKey('en_alt')) {
      final rawAlt = text['en_alt'];
      if (rawAlt is! List) {
        throw const FormatException(
          'manifest field "text.en_alt" must be an array',
        );
      }
      final parsed = <String>[];
      for (final element in rawAlt) {
        if (element is! String || element.isEmpty) {
          throw const FormatException(
            'manifest field "text.en_alt" must contain only non-empty strings',
          );
        }
        parsed.add(element);
      }
      textEnAlt = List<String>.unmodifiable(parsed);
    }
    // SA-MP-1: masterpiece tùy chọn — có mặt thì phải
    // là bool; vắng thì false (fail-closed như SA-WP-2).
    var masterpiece = false;
    if (raw.containsKey('masterpiece')) {
      final value = raw['masterpiece'];
      if (value is! bool) {
        throw const FormatException(
          'manifest field "masterpiece" must be a boolean',
        );
      }
      masterpiece = value;
    }
    var jigsawFraming = JigsawFraming.full;
    if (raw.containsKey('jigsaw_framing')) {
      final value = raw['jigsaw_framing'];
      if (value == 'full') {
        jigsawFraming = JigsawFraming.full;
      } else if (value == 'focal_crop') {
        jigsawFraming = JigsawFraming.focalCrop;
      } else {
        throw const FormatException(
          'manifest field "jigsaw_framing" must be "full" or "focal_crop"',
        );
      }
    }
    final creatorName = _stringField(creator, 'name');
    final institution = _stringField(source, 'institution');

    return PuzzleAsset(
      id: id,
      theme: theme,
      level: level,
      title: title,
      textEn: textEn,
      textEnWord: textEnWord,
      textEnAlt: textEnAlt,
      masterpiece: masterpiece,
      playPath: 'packs/$theme/$level/$id/play.webp',
      thumbPath: 'packs/$theme/$level/$id/thumb.webp',
      creator: creatorName,
      institution: institution,
      focalX: focalX,
      focalY: focalY,
      jigsawFraming: jigsawFraming,
      creationYearText: creationYearText,
    );
  }

  /// The optional `focal: [x, y]` field (contract
  /// UI-5 §2.8.2, the `masterpiece` pattern): absent
  /// → the centre default (0, 0); present it must be
  /// a list of exactly two numbers — any other shape
  /// throws [FormatException]. Values outside
  /// [-1, 1] are clamped to the edge.
  (double, double) _focalField(Map<String, dynamic> record) {
    if (!record.containsKey('focal')) return (0, 0);
    final value = record['focal'];
    if (value is! List || value.length != 2) {
      throw const FormatException(
        'manifest field "focal" must be an array of two numbers',
      );
    }
    final parsed = <double>[];
    for (final element in value) {
      if (element is! num) {
        throw const FormatException(
          'manifest field "focal" must contain only numbers',
        );
      }
      parsed.add(element.toDouble().clamp(-1.0, 1.0).toDouble());
    }
    return (parsed[0], parsed[1]);
  }

  String _stringField(Map<String, dynamic> record, String key) {
    final value = record[key];
    if (value is! String) {
      throw FormatException('manifest field "$key" must be a string');
    }
    return value;
  }

  int _intField(Map<String, dynamic> record, String key) {
    final value = record[key];
    if (value is! int) {
      throw FormatException('manifest field "$key" must be an integer');
    }
    return value;
  }

  /// Riêng khóa `creation_year` (contract WORDS-2 §0.2(A)):
  /// chấp nhận int như cũ HOẶC chuỗi thế kỷ khác rỗng — The
  /// Met ghi "18th–19th century" cho a1p10 thay vì một năm.
  /// Mọi trường int khác vẫn ép int qua [_intField].
  /// Contract UI-5 §2.8.2: the validated value is also
  /// the Desk's plate-line text — an int becomes its
  /// decimal string, a string stays verbatim.
  String _creationYearField(Map<String, dynamic> record) {
    final value = record['creation_year'];
    if (value is int) return '$value';
    if (value is String && value.isNotEmpty) return value;
    throw const FormatException(
      'manifest field "creation_year" must be an integer or a '
      'non-empty string',
    );
  }

  Map<String, dynamic> _objectField(Map<String, dynamic> record, String key) {
    final value = record[key];
    if (value is! Map<String, dynamic>) {
      throw FormatException('manifest field "$key" must be an object');
    }
    return value;
  }
}
