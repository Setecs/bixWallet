/// Reads card fields from the text lines recognized on a photo of a payment card
/// (front or back). Personal cards have no business line; business cards carry
/// the company name, usually under the owner's name.
class ScannedCard {
  String? cardNumber;
  String? expiryMonth;
  String? expiryYear;
  String? cvv;
  String? owner;
  String? company;
}

class CardTextParser {
  static const List<String> _labelWords = [
    'VISA', 'MASTERCARD', 'MASTER', 'AMERICAN', 'EXPRESS', 'AMEX', 'DISCOVER',
    'MAESTRO', 'CIRRUS', 'PLUS', 'INTERLINK', 'BANK', 'BANCO', 'CREDIT', 'DEBIT',
    'CARD', 'VALID', 'THRU', 'FROM', 'GOOD', 'EXPIRES', 'EXP', 'MEMBER', 'SINCE',
    'AUTHORIZED', 'SIGNATURE', 'SIGN', 'NOT', 'UNLESS', 'SIGNED', 'CUSTOMER',
    'SERVICE', 'CALL', 'PHONE', 'TEL', 'WWW', 'HTTP', 'HTTPS', 'COM', 'ISSUED',
    'ISSUER', 'PROPERTY', 'RETURN', 'FOUND', 'LOST', 'STOLEN', 'USE', 'SUBJECT',
    'AGREEMENT', 'TERMS', 'CONDITIONS', 'PLATINUM', 'GOLD', 'SILVER', 'WORLD',
    'ELITE', 'SIGNATURE', 'INFINITE', 'REWARDS', 'CASH', 'BACK', 'PREFERRED',
    'SAPPHIRE', 'FREEDOM', 'PLATINUM', 'CVV', 'CVC', 'CID', 'SECURITY', 'CODE',
    'CONTACTLESS', 'INTERNATIONAL', 'NATIONAL', 'ASSOCIATION', 'FEDERAL',
    'BUSINESS', 'CORPORATE', 'COMMERCIAL', 'PURCHASING', 'ATM', 'PIN', 'CHIP',
    'TOLL', 'FREE', 'COLLECT', 'OUTSIDE', 'USA', 'U.S.', 'NA', 'N.A.',
  ];

  static const List<String> _businessWords = [
    'LLC', 'L.L.C.', 'INC', 'INC.', 'CORP', 'CORP.', 'CORPORATION', 'CO', 'CO.',
    'LTD', 'LTD.', 'LP', 'LLP', 'PLLC', 'PC', 'P.C.', 'GMBH', 'AG', 'AB', 'SA',
    'S.A.', 'BV', 'NV', 'PLC', 'GROUP', 'COMPANY', 'SYSTEM', 'SYSTEMS',
    'SOLUTIONS', 'SERVICES', 'ENTERPRISES', 'ENTERPRISE', 'HOLDINGS',
    'TECHNOLOGIES', 'TECHNOLOGY', 'ASSOCIATES', 'PARTNERS', 'FOUNDATION',
    'CONSULTING', 'INDUSTRIES', 'TRADING', 'VENTURES', 'STUDIO',
    'AGENCY', 'MEDIA', 'LABS', 'CLINIC', 'FARMS', 'FARM', '&',
  ];

  /// [lines]: recognized text lines in reading order.
  /// [userName]: logged-in user's name ("First Last"), used to find the owner line.
  static ScannedCard parse(List<String> lines, {String? userName}) {
    final ScannedCard card = ScannedCard();
    final List<String> clean =
        lines.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

    card.cardNumber = _findCardNumber(clean);
    _findExpiry(clean, card);
    card.cvv = _findCvv(clean, card.cardNumber);
    _findNames(clean, card, userName);
    return card;
  }

  // --- Card number: 13-16 digits (form limit 16), Luhn checksum ---
  static String? _findCardNumber(List<String> lines) {
    final List<String> sources = [...lines];
    for (int i = 0; i + 1 < lines.length; i++) {
      sources.add('${lines[i]} ${lines[i + 1]}');
    }
    String? best;
    final RegExp groups = RegExp(r'(?:[0-9OoIlSB][ \-]?){13,19}');
    for (final String source in sources) {
      for (final Match m in groups.allMatches(source)) {
        final String raw = m.group(0)!;
        if (!RegExp(r'\d').hasMatch(raw)) continue;
        final String digits = _toDigits(raw);
        for (final String candidate in _numberCandidates(digits)) {
          if (best == null || candidate.length > best.length) best = candidate;
        }
      }
    }
    return best;
  }

  static List<String> _numberCandidates(String digits) {
    final List<String> found = [];
    for (int len = 16; len >= 13; len--) {
      if (len <= digits.length) {
        final String s = digits.substring(0, len);
        if (_luhn(s) && _knownPrefix(s)) found.add(s);
      }
      if (found.isNotEmpty) return found;
    }
    return found;
  }

  static bool _knownPrefix(String s) {
    switch (s.length) {
      case 16:
        return RegExp(r'^(4|5[1-5]|2[2-7]|6|3[5])').hasMatch(s);
      case 15:
        return RegExp(r'^3[47]').hasMatch(s);
      case 14:
        return RegExp(r'^3[0689]').hasMatch(s);
      case 13:
        return RegExp(r'^4').hasMatch(s);
      default:
        return false;
    }
  }

  static String _toDigits(String raw) {
    return raw
        .replaceAll(RegExp(r'[Oo]'), '0')
        .replaceAll(RegExp(r'[Il]'), '1')
        .replaceAll('S', '5')
        .replaceAll('B', '8')
        .replaceAll(RegExp(r'[^0-9]'), '');
  }

  static bool _luhn(String digits) {
    int sum = 0;
    bool doubleIt = false;
    for (int i = digits.length - 1; i >= 0; i--) {
      int d = digits.codeUnitAt(i) - 48;
      if (doubleIt) {
        d *= 2;
        if (d > 9) d -= 9;
      }
      sum += d;
      doubleIt = !doubleIt;
    }
    return sum % 10 == 0;
  }

  // --- Expiration: MM/YY or MM/YYYY; the latest date wins (skips VALID FROM / MEMBER SINCE) ---
  static void _findExpiry(List<String> lines, ScannedCard card) {
    final RegExp date =
        RegExp(r'(?<!\d)(0[1-9]|1[0-2])\s?[/\-\\]\s?(20\d{2}|\d{2})(?!\d)');
    final RegExp letterO = RegExp(r'(?<=[\d/])[Oo]|[Oo](?=[\d/])');
    int bestValue = -1;
    for (final String original in lines) {
      String line = original;
      for (int pass = 0; pass < 3; pass++) {
        line = line.replaceAll(letterO, '0');
      }
      for (final Match m in date.allMatches(line)) {
        final String mm = m.group(1)!;
        String yy = m.group(2)!;
        if (yy.length == 4) yy = yy.substring(2);
        final int value = int.parse(yy) * 100 + int.parse(mm);
        if (value > bestValue) {
          bestValue = value;
          card.expiryMonth = mm;
          card.expiryYear = yy;
        }
      }
    }
  }

  // --- CVV: 3 digits after a CVV label, or after the last 4 digits on the signature strip ---
  static String? _findCvv(List<String> lines, String? cardNumber) {
    final RegExp labelled =
        RegExp(r'(?:CVV2?|CVC2?|CID|SECURITY\s*CODE)\D{0,6}(\d{3})(?!\d)', caseSensitive: false);
    for (final String line in lines) {
      final Match? m = labelled.firstMatch(line);
      if (m != null) return m.group(1);
    }
    if (cardNumber != null) {
      final String last4 = cardNumber.substring(cardNumber.length - 4);
      final RegExp afterLast4 = RegExp('$last4\\D{1,4}(\\d{3})(?!\\d)');
      for (final String line in lines) {
        final Match? m = afterLast4.firstMatch(line);
        if (m != null) return m.group(1);
      }
    }
    final RegExp alone = RegExp(r'^\d{3}$');
    for (final String line in lines) {
      if (alone.hasMatch(line)) return line;
    }
    final RegExp token = RegExp(r'(?<![\d/\-])\d{3}(?![\d/\-])');
    String? last;
    for (final String line in lines) {
      if (line.replaceAll(RegExp(r'\D'), '').length >= 7) continue;
      for (final Match m in token.allMatches(line)) {
        last = m.group(0);
      }
    }
    return last;
  }

  // --- Owner and Company ---
  static void _findNames(List<String> lines, ScannedCard card, String? userName) {
    final List<int> nameLines = [];
    for (int i = 0; i < lines.length; i++) {
      if (_isNameLike(lines[i])) nameLines.add(i);
    }
    if (nameLines.isEmpty) return;

    int? ownerIndex;
    final List<String> userWords = (userName ?? '')
        .toUpperCase()
        .split(RegExp(r'[\s,]+'))
        .where((w) => w.length > 1)
        .toList();
    if (userWords.isNotEmpty) {
      for (final int i in nameLines) {
        final String upper = lines[i].toUpperCase();
        if (userWords.every((w) => upper.contains(w))) {
          ownerIndex = i;
          break;
        }
      }
    }
    final int numberLine =
        lines.indexWhere((l) => l.replaceAll(RegExp(r'\D'), '').length >= 12);
    bool personLike(int i) => !_hasBusinessWord(lines[i]) && _wordCount(lines[i]) >= 2;
    ownerIndex ??= nameLines.firstWhere((i) => i > numberLine && personLike(i),
        orElse: () => nameLines.firstWhere(personLike, orElse: () => -1));
    if (ownerIndex == -1) ownerIndex = null;
    if (ownerIndex != null) card.owner = _titleCase(lines[ownerIndex]);

    for (final int i in nameLines) {
      if (i != ownerIndex && _hasBusinessWord(lines[i])) {
        card.company = lines[i];
        return;
      }
    }
    if (ownerIndex != null && nameLines.contains(ownerIndex + 1)) {
      card.company = lines[ownerIndex + 1];
    }
  }

  static String _titleCase(String text) {
    String word(String w) =>
        w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase();
    return text
        .trim()
        .split(RegExp(r'\s+'))
        .map((w) => w.split('-').map(word).join('-'))
        .join(' ');
  }

  static int _wordCount(String line) =>
      line.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;

  static bool _hasBusinessWord(String line) {
    final List<String> words =
        line.toUpperCase().split(RegExp(r'[\s,]+')).where((w) => w.isNotEmpty).toList();
    return words.any(_businessWords.contains);
  }

  static bool _isNameLike(String line) {
    if (line.length < 4 || line.length > 40) return false;
    if (RegExp(r'\d').hasMatch(line)) return false;
    if (!RegExp(r"^[A-Za-z][A-Za-z .,'&\-]*$").hasMatch(line)) return false;
    final List<String> words =
        line.toUpperCase().split(RegExp(r'[\s,]+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty || words.length > 6) return false;
    if (words.any(_labelWords.contains) && !words.any(_businessWords.contains)) {
      return false;
    }
    final int letters = line.replaceAll(RegExp(r'[^A-Za-z]'), '').length;
    return letters >= 4;
  }
}
