import 'dart:convert';

import '../contracts/framed.dart';

const List<int> _byteOrderMark = [0xef, 0xbb, 0xbf];
const int _lineFeed = 0x0a;
const int _carriageReturn = 0x0d;

/// The reader of the bytes of a `text/event-stream` body into records, by the Server-Sent Events
/// rules and not by what the API happens to write (`transport.events.framing`).
///
/// A line ends at a CRLF, an LF or a lone CR, a record ends at an empty line, and one byte-order
/// mark at the very start is dropped. A line is decoded as UTF-8 once it is whole, and a line
/// ending is never inside a character, so a character split between two reads arrives whole. A
/// comment, a line beginning with a colon, dispatches nothing, and a record still open when the
/// body ends is discarded. One framer reads one open of a stream, from its first byte.
final class EventFramer {
  /// A framer that has read nothing.
  EventFramer();

  final List<int> _line = [];
  bool _startRead = false;
  bool _afterCarriageReturn = false;
  final List<String> _data = [];
  String? _event;
  String? _id;

  /// Reads the next bytes of the body and returns the records they end, in order.
  List<Framed> feed(List<int> bytes) {
    final framed = <Framed>[];
    for (final byte in bytes) {
      if (!_startRead) {
        _line.add(byte);
        if (_isByteOrderMarkPrefix()) {
          if (_line.length == _byteOrderMark.length) {
            _line.clear();
            _startRead = true;
          }
          continue;
        }
        _startRead = true;
        final held = List.of(_line);
        _line.clear();
        for (final heldByte in held) {
          _take(heldByte, framed);
        }
        continue;
      }
      _take(byte, framed);
    }
    return framed;
  }

  bool _isByteOrderMarkPrefix() {
    if (_line.length > _byteOrderMark.length) return false;
    for (var i = 0; i < _line.length; i++) {
      if (_line[i] != _byteOrderMark[i]) return false;
    }
    return true;
  }

  void _take(int byte, List<Framed> framed) {
    if (_afterCarriageReturn) {
      _afterCarriageReturn = false;
      if (byte == _lineFeed) return;
    }
    if (byte == _lineFeed) {
      _endLine(framed);
    } else if (byte == _carriageReturn) {
      _endLine(framed);
      _afterCarriageReturn = true;
    } else {
      _line.add(byte);
    }
  }

  void _endLine(List<Framed> framed) {
    final text = utf8.decode(_line, allowMalformed: true);
    _line.clear();
    if (text.isEmpty) {
      _dispatch(framed);
      return;
    }
    if (text.startsWith(':')) return;
    final colon = text.indexOf(':');
    final String field;
    var value = '';
    if (colon >= 0) {
      field = text.substring(0, colon);
      value = text.substring(colon + 1);
      if (value.startsWith(' ')) value = value.substring(1);
    } else {
      field = text;
    }
    switch (field) {
      case 'data':
        _data.add(value);
      case 'event':
        _event = value;
      case 'id':
        if (!value.contains('\u0000')) _id = value;
      default:
        // `retry:` and any field the rules do not name: the reconnect schedule is the contract's,
        // never the server's.
        break;
    }
  }

  void _dispatch(List<Framed> framed) {
    final id = _id;
    if (_data.isNotEmpty) {
      framed.add(FramedRecord(data: _data.join('\n'), event: _event, id: id));
    } else if (id != null) {
      framed.add(FramedPosition(id));
    }
    _data.clear();
    _event = null;
    _id = null;
  }
}
