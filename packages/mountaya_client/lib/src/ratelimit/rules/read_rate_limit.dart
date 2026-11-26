import 'dart:convert';

import '../../retry/rules/longest_wait.dart';
import '../contracts/rate_limit_policy.dart';
import '../contracts/rate_limit_state.dart';

/// Returns one policy per String member of [policy], in its order, each with the remaining figure
/// and reset of the first member of [remaining] of the same name, or `null` where no policy is left
/// (`transport.ratelimit.parse`).
///
/// A member that is not a String, or whose `q` is not a whole number of zero or more, is left out,
/// and so is a member of [remaining] naming no policy, since its quota is unknown. A parameter this
/// reader does not know is ignored, and a figure that is not a whole number of zero or more is one
/// not stated. Every figure is read in 64 bits, but a window or a reset longer than a `Duration`
/// holds, 9,223,372,036,855 seconds or more, reads as [longestWait], never as a wrapped one. A field that does not parse as a Structured Field List is ignored whole, as RFC 9651
/// has a recipient do: no policy where it is [policy], and no figure where it is [remaining].
RateLimitState? readRateLimit(String? policy, String? remaining) {
  if (policy == null) return null;
  final members = _Reader(utf8.encode(policy)).list();
  if (members == null) return null;
  final figures = remaining == null
      ? const <_Member>[]
      : _Reader(utf8.encode(remaining)).list() ?? const <_Member>[];
  final policies = <RateLimitPolicy>[];
  for (final member in members) {
    if (member.inner) continue;
    final item = member.item;
    if (item is! _Text) continue;
    final quota = _wholeNumber(member.parameters, 'q');
    if (quota == null) continue;
    List<_Parameter>? state;
    for (final figure in figures) {
      final named = figure.item;
      if (!figure.inner && named is _Text && named.value == item.value) {
        state = figure.parameters;
        break;
      }
    }
    final window = _wholeNumber(member.parameters, 'w');
    final reset = state == null ? null : _wholeNumber(state, 't');
    policies.add(
      RateLimitPolicy(
        name: item.value,
        quota: quota,
        window: window == null ? null : waitOfSeconds(window),
        remaining: state == null ? null : _wholeNumber(state, 'r'),
        reset: reset == null ? null : waitOfSeconds(reset),
      ),
    );
  }
  return policies.isEmpty ? null : RateLimitState(policies);
}

int? _wholeNumber(List<_Parameter> parameters, String key) {
  for (final parameter in parameters) {
    if (parameter.key != key) continue;
    final value = parameter.value;
    return value is _Integer && value.value >= 0 ? value.value : null;
  }
  return null;
}

/// A bare item of a Structured Field, as far as the reader needs to tell one from another.
sealed class _Item {
  const _Item();
}

final class _Integer extends _Item {
  const _Integer(this.value);
  final int value;
}

final class _Decimal extends _Item {
  const _Decimal();
}

final class _Text extends _Item {
  const _Text(this.value);
  final String value;
}

final class _Token extends _Item {
  const _Token();
}

final class _Bytes extends _Item {
  const _Bytes();
}

final class _Flag extends _Item {
  const _Flag();
}

final class _Date extends _Item {
  const _Date();
}

final class _DisplayText extends _Item {
  const _DisplayText();
}

final class _Parameter {
  const _Parameter(this.key, this.value);
  final String key;
  final _Item value;
}

/// One member of a list: an item, or an inner list, which the reader keeps no items of.
final class _Member {
  const _Member(this.item, this.parameters, {this.inner = false});
  final _Item? item;
  final List<_Parameter> parameters;
  final bool inner;
}

const int _space = 0x20;
const int _tab = 0x09;
const int _comma = 0x2c;
const int _semicolon = 0x3b;
const int _equals = 0x3d;
const int _quote = 0x22;
const int _backslash = 0x5c;
const int _colon = 0x3a;
const int _question = 0x3f;
const int _at = 0x40;
const int _percent = 0x25;
const int _hyphen = 0x2d;
const int _period = 0x2e;
const int _asterisk = 0x2a;
const int _underscore = 0x5f;
const int _slash = 0x2f;
const int _plus = 0x2b;
const int _openParenthesis = 0x28;
const int _closeParenthesis = 0x29;

bool _isDigit(int byte) => byte >= 0x30 && byte <= 0x39;

bool _isLowercase(int byte) => byte >= 0x61 && byte <= 0x7a;

bool _isLetter(int byte) =>
    _isLowercase(byte) || (byte >= 0x41 && byte <= 0x5a);

/// RFC 9110's `tchar`.
bool _isTokenCharacter(int byte) =>
    _isLetter(byte) ||
    _isDigit(byte) ||
    "!#\$%&'*+-.^_`|~".codeUnits.contains(byte);

/// A reader of a Structured Field List, as RFC 9651 section 4.2 has a recipient parse one, walking
/// the field's bytes once; a field that does not parse is answered `null` whole.
final class _Reader {
  _Reader(this._bytes);

  final List<int> _bytes;
  int _position = 0;

  int? get _current => _position < _bytes.length ? _bytes[_position] : null;

  bool get _isAtEnd => _position >= _bytes.length;

  List<_Member>? list() {
    _skip((byte) => byte == _space);
    final members = <_Member>[];
    while (!_isAtEnd) {
      final member = _member();
      if (member == null) return null;
      members.add(member);
      _skip((byte) => byte == _space || byte == _tab);
      if (_isAtEnd) return members;
      if (_current != _comma) return null;
      _position += 1;
      _skip((byte) => byte == _space || byte == _tab);
      if (_isAtEnd) return null;
    }
    return members;
  }

  _Member? _member() {
    if (_current == _openParenthesis) {
      if (!_innerList()) return null;
      final parameters = _parameters();
      if (parameters == null) return null;
      return _Member(null, parameters, inner: true);
    }
    final item = _bareItem();
    if (item == null) return null;
    final parameters = _parameters();
    if (parameters == null) return null;
    return _Member(item, parameters);
  }

  bool _innerList() {
    _position += 1;
    while (!_isAtEnd) {
      _skip((byte) => byte == _space);
      if (_current == _closeParenthesis) {
        _position += 1;
        return true;
      }
      if (_bareItem() == null) return false;
      if (_parameters() == null) return false;
      if (_current != _space && _current != _closeParenthesis) return false;
    }
    return false;
  }

  List<_Parameter>? _parameters() {
    final parameters = <_Parameter>[];
    while (_current == _semicolon) {
      _position += 1;
      _skip((byte) => byte == _space);
      final key = _key();
      if (key == null) return null;
      _Item value = const _Flag();
      if (_current == _equals) {
        _position += 1;
        final read = _bareItem();
        if (read == null) return null;
        value = read;
      }
      parameters
        ..removeWhere((parameter) => parameter.key == key)
        ..add(_Parameter(key, value));
    }
    return parameters;
  }

  String? _key() {
    final first = _current;
    if (first == null) return null;
    if (!_isLowercase(first) && first != _asterisk) return null;
    final start = _position;
    _skip(
      (byte) =>
          _isLowercase(byte) ||
          _isDigit(byte) ||
          byte == _underscore ||
          byte == _hyphen ||
          byte == _period ||
          byte == _asterisk,
    );
    return String.fromCharCodes(_bytes, start, _position);
  }

  _Item? _bareItem() {
    final first = _current;
    if (first == null) return null;
    if (first == _hyphen || _isDigit(first)) return _number();
    if (first == _quote) {
      final text = _string();
      return text == null ? null : _Text(text);
    }
    if (_isLetter(first) || first == _asterisk) {
      _token();
      return const _Token();
    }
    if (first == _colon) return _byteSequence() ? const _Bytes() : null;
    if (first == _question) return _boolean() ? const _Flag() : null;
    if (first == _at) {
      _position += 1;
      return _number() is _Integer ? const _Date() : null;
    }
    if (first == _percent) {
      return _displayString() ? const _DisplayText() : null;
    }
    return null;
  }

  _Item? _number() {
    var negative = false;
    if (_current == _hyphen) {
      negative = true;
      _position += 1;
    }
    final first = _current;
    if (first == null || !_isDigit(first)) return null;
    final integerDigits = StringBuffer();
    final fractionDigits = StringBuffer();
    var isDecimal = false;
    while (true) {
      final byte = _current;
      if (byte == null) break;
      if (_isDigit(byte)) {
        (isDecimal ? fractionDigits : integerDigits).writeCharCode(byte);
        _position += 1;
      } else if (byte == _period && !isDecimal) {
        if (integerDigits.length > 12) return null;
        isDecimal = true;
        _position += 1;
      } else {
        break;
      }
      if (!isDecimal && integerDigits.length > 15) return null;
      if (isDecimal && fractionDigits.length > 3) return null;
    }
    if (isDecimal) {
      if (fractionDigits.isEmpty) return null;
      return const _Decimal();
    }
    final value = int.tryParse(integerDigits.toString());
    if (value == null) return null;
    return _Integer(negative ? -value : value);
  }

  String? _string() {
    _position += 1;
    final characters = <int>[];
    while (true) {
      final byte = _current;
      if (byte == null) return null;
      _position += 1;
      if (byte == _backslash) {
        final escaped = _current;
        if (escaped != _quote && escaped != _backslash) return null;
        characters.add(escaped ?? 0);
        _position += 1;
      } else if (byte == _quote) {
        return String.fromCharCodes(characters);
      } else if (byte < 0x20 || byte > 0x7e) {
        return null;
      } else {
        characters.add(byte);
      }
    }
  }

  void _token() {
    _position += 1;
    _skip(
      (byte) => _isTokenCharacter(byte) || byte == _colon || byte == _slash,
    );
  }

  bool _byteSequence() {
    _position += 1;
    _skip(
      (byte) =>
          _isLetter(byte) ||
          _isDigit(byte) ||
          byte == _plus ||
          byte == _slash ||
          byte == _equals,
    );
    if (_current != _colon) return false;
    _position += 1;
    return true;
  }

  bool _boolean() {
    _position += 1;
    final byte = _current;
    if (byte == 0x31 || byte == 0x30) {
      _position += 1;
      return true;
    }
    return false;
  }

  bool _displayString() {
    _position += 1;
    if (_current != _quote) return false;
    _position += 1;
    final decoded = <int>[];
    while (true) {
      final byte = _current;
      if (byte == null) return false;
      _position += 1;
      if (byte == _percent) {
        if (_position + 1 >= _bytes.length) return false;
        final high = _lowercaseHex(_bytes[_position]);
        final low = _lowercaseHex(_bytes[_position + 1]);
        if (high == null || low == null) return false;
        decoded.add((high << 4) | low);
        _position += 2;
      } else if (byte == _quote) {
        try {
          utf8.decode(decoded);
          return true;
        } on FormatException {
          return false;
        }
      } else if (byte < 0x20 || byte > 0x7e) {
        return false;
      } else {
        decoded.add(byte);
      }
    }
  }

  int? _lowercaseHex(int byte) {
    if (_isDigit(byte)) return byte - 0x30;
    if (byte >= 0x61 && byte <= 0x66) return byte - 0x61 + 10;
    return null;
  }

  void _skip(bool Function(int byte) matches) {
    while (true) {
      final byte = _current;
      if (byte == null || !matches(byte)) return;
      _position += 1;
    }
  }
}
