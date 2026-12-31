/// A message as it appears in the exported file.
typedef ScannedMessage = ({String author, String content, DateTime dateTime});

/// Reads WhatsApp exports in a single pass, without regular expressions.
///
/// A line is either a header (`date - author: text`) or the continuation of the message
/// above, so a message is a contiguous slice of the file. `formal/ChatAnalyzer/Parser.lean`
/// proves that this loses nothing and gives back the original messages, as long as no
/// continuation line looks like a header; that case is ambiguous for any parser.
///
/// Supports Android (`1/5/24, 20:00 - Ana: ...`) and iOS (`[1/5/24, 20:00:10] Ana: ...`),
/// 12 and 24 hour clocks, and day/month, month/day or year-first dates.
class ChatScanner {
  final String _text;
  final _entries = <_Entry>[];

  // Values of the last header read by [_readHeader].
  int _a = 0, _b = 0, _year = 0, _seconds = 0;
  bool _yearFirst = false;

  ChatScanner(this._text);

  static List<ScannedMessage> scan(String text) => ChatScanner(text)._scan();

  /// Whether [text] has at least one message. Stops at the first one.
  static bool hasMessages(String text) {
    final scanner = ChatScanner(text).._readEntries(stopAtFirst: true);
    return scanner._entries.any((e) => e.author != null);
  }

  List<ScannedMessage> _scan() {
    _readEntries();
    final monthFirst = _isMonthFirst();
    return [
      for (final e in _entries)
        if (e.author case final author?)
          (
            author: author,
            content: _clean(e.start, e.end),
            dateTime: _dateTime(e, monthFirst),
          ),
    ];
  }

  void _readEntries({bool stopAtFirst = false}) {
    final length = _text.length;
    var lineStart = 0;
    while (lineStart < length) {
      var lineEnd = _text.indexOf('\n', lineStart);
      if (lineEnd < 0) lineEnd = length;

      final body = _readHeader(lineStart, lineEnd);
      if (body >= 0) {
        final colon = _authorEnd(body, lineEnd);
        String? author = colon < 0 ? null : _text.substring(body, colon).trim();
        if (author != null && (author.isEmpty || _isNotice(author))) {
          author = null;
        }
        _entries.add(
          _Entry(
            a: _a,
            b: _b,
            year: _year,
            seconds: _seconds,
            yearFirst: _yearFirst,
            author: author,
            start: colon + 1,
            end: lineEnd,
          ),
        );
        if (stopAtFirst && author != null) return;
      } else if (_entries.isNotEmpty) {
        _entries.last.end = lineEnd;
      }
      lineStart = lineEnd + 1;
    }
  }

  /// Position of the ':' that ends the author, or -1 in notices such as "Ana left".
  int _authorEnd(int start, int end) {
    for (var i = start; i < end; i++) {
      if (_text.codeUnitAt(i) != 0x3A) continue;
      if (i + 1 == end || _isBlank(_text.codeUnitAt(i + 1))) return i;
    }
    return -1;
  }

  static final _noticeVerb = RegExp(
    r' (cambió|cambiaste|creó|creaste|changed|created) ',
  );

  /// `Ana changed the subject to "Trip: June"` has a colon but it is not a message.
  static bool _isNotice(String author) =>
      (author.contains('"') || author.contains('“')) &&
      _noticeVerb.hasMatch(author);

  String _clean(int start, int end) {
    while (start < end && _isMark(_text.codeUnitAt(start))) {
      start++;
    }
    final content = _text.substring(start, end).trim();
    return content.contains('\r') ? content.replaceAll('\r\n', '\n') : content;
  }

  /// Blanks and the invisible marks WhatsApp adds (text direction, BOM).
  static bool _isMark(int c) =>
      _isBlank(c) || c == 0x200E || c == 0x200F || c == 0xFEFF;

  static bool _isBlank(int c) =>
      c == 0x20 || c == 0xA0 || c == 0x202F || c == 0x0D || c == 0x09;

  /// Reads the date and time between [i] and [end]. Returns where the author starts, or
  /// -1 if the line is not a header.
  int _readHeader(int i, int end) {
    int at(int p) => p < end ? _text.codeUnitAt(p) : 0;
    int skipBlanks(int p) {
      while (p < end && _isBlank(_text.codeUnitAt(p))) {
        p++;
      }
      return p;
    }

    // Reads a number of at most [max] digits into [number]; returns its end or -1.
    var number = 0;
    int read(int p, int max) {
      final start = p;
      number = 0;
      for (; p < end; p++) {
        final digit = _text.codeUnitAt(p) - 0x30;
        if (digit < 0 || digit > 9) break;
        if (p - start == max) return -1;
        number = number * 10 + digit;
      }
      return p == start ? -1 : p;
    }

    while (i < end && _isMark(_text.codeUnitAt(i))) {
      i++;
    }
    final bracket = at(i) == 0x5B; // [
    if (bracket) i++;

    // Date
    final first = i;
    if ((i = read(i, 4)) < 0) return -1;
    final yearFirst = i - first == 4;
    if (!yearFirst && i - first > 2) return -1;
    final x = number;
    final separator = at(i);
    if (separator != 0x2F && separator != 0x2E && separator != 0x2D) return -1;
    if ((i = read(i + 1, 2)) < 0) return -1;
    final y = number;
    if (at(i) != separator) return -1;
    final third = i + 1;
    if ((i = read(third, yearFirst ? 2 : 4)) < 0) return -1;
    final z = number;
    if (!yearFirst && i - third != 2 && i - third != 4) return -1;

    // Time
    if (at(i) == 0x2C) i++; // ,
    final gap = i;
    if ((i = skipBlanks(i)) == gap) return -1;
    if ((i = read(i, 2)) < 0) return -1;
    var hour = number;
    final timeSeparator = at(i);
    if (timeSeparator != 0x3A && timeSeparator != 0x2E) return -1;
    final minutes = i + 1;
    if ((i = read(minutes, 2)) < 0 || i - minutes != 2) return -1;
    final minute = number;
    var second = 0;
    if (at(i) == timeSeparator) {
      if ((i = read(i + 1, 2)) < 0) return -1;
      second = number;
    }
    i = skipBlanks(i);

    // a. m. / p. m. / AM / PM
    final half = at(i) | 0x20;
    if (half == 0x61 || half == 0x70) {
      i++;
      if (at(i) == 0x2E) i++;
      i = skipBlanks(i);
      if (at(i) | 0x20 != 0x6D) return -1;
      i++;
      if (at(i) == 0x2E) i++;
      if (hour < 1 || hour > 12) return -1;
      hour = hour % 12 + (half == 0x70 ? 12 : 0);
      i = skipBlanks(i);
    }
    if (hour > 23 || minute > 59 || second > 59) return -1;

    if (at(i) != (bracket ? 0x5D : 0x2D)) return -1; // ] or -
    final afterMark = i + 1;
    i = skipBlanks(afterMark);
    if (i == afterMark) return -1;
    while (i < end && _isMark(_text.codeUnitAt(i))) {
      i++;
    }

    _yearFirst = yearFirst;
    _year = yearFirst ? x : (z < 100 ? 2000 + z : z);
    _a = yearFirst ? z : x;
    _b = y;
    _seconds = hour * 3600 + minute * 60 + second;
    final valid =
        _isDate(_year, _b, _a) || (!yearFirst && _isDate(_year, _a, _b));
    return valid ? i : -1;
  }

  // Local dates are by far the slowest part of the scan. Messages of the same hour share
  // the calculation.
  int _hourKey = -1;
  late DateTime _hour;

  DateTime _dateTime(_Entry e, bool monthFirst) {
    final (day, month) = e.dayMonth(monthFirst);
    final hour = e.seconds ~/ 3600;
    final key = ((e.year * 12 + month) * 31 + day) * 24 + hour;
    if (key != _hourKey) {
      _hourKey = key;
      _hour = DateTime(e.year, month, day, hour);
    }
    final rest = e.seconds % 3600;
    return rest == 0 ? _hour : _hour.add(Duration(seconds: rest));
  }

  static bool _isDate(int year, int month, int day) =>
      month >= 1 &&
      month <= 12 &&
      day >= 1 &&
      (day <= 28 || day <= DateTime.utc(year, month + 1, 0).day);

  /// Exports use the phone's format, which the file does not state. A number above 12
  /// settles it; otherwise, the order that keeps the messages in sequence wins. If both
  /// fit, day/month is assumed.
  bool _isMonthFirst() {
    var dayFirst = 0, monthFirst = 0;
    for (final e in _entries) {
      if (e.yearFirst) continue;
      if (e.a > 12) dayFirst++;
      if (e.b > 12) monthFirst++;
    }
    if (dayFirst != monthFirst) return monthFirst > dayFirst;

    int jumpsBack({required bool monthFirst}) {
      var jumps = 0;
      for (var i = 1; i < _entries.length; i++) {
        final previous = _entries[i - 1].sortKey(monthFirst: monthFirst);
        if (_entries[i].sortKey(monthFirst: monthFirst) < previous) jumps++;
      }
      return jumps;
    }

    return jumpsBack(monthFirst: true) < jumpsBack(monthFirst: false);
  }
}

class _Entry {
  /// Day and month in day/month order; the other way round in month/day.
  final int a, b;
  final int year, seconds;
  final bool yearFirst;

  /// Null in notices, which only close the previous message.
  final String? author;
  final int start;
  int end;

  _Entry({
    required this.a,
    required this.b,
    required this.year,
    required this.seconds,
    required this.yearFirst,
    required this.author,
    required this.start,
    required this.end,
  });

  (int day, int month) dayMonth(bool monthFirst) {
    final swap =
        !yearFirst &&
        (monthFirst
            ? ChatScanner._isDate(year, a, b)
            : !ChatScanner._isDate(year, b, a));
    return swap ? (b, a) : (a, b);
  }

  int sortKey({required bool monthFirst}) {
    final (day, month) = dayMonth(monthFirst);
    return ((year * 12 + month) * 31 + day) * 86400 + seconds;
  }
}
