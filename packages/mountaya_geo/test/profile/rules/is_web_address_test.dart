import 'package:mountaya_geo/src/profile/rules/is_web_address.dart';
import 'package:test/test.dart';

/// `geo.profile.web-address` decides its cases by the shape and the characters; these hold the
/// host's numbers as `CONTRACT-GAPS.md` answers them, each expectation the one `sdk-swift`'s
/// `isWebAddress` gives for the same text.
void main() {
  test('a name ending in another script\'s decimal digits is refused', () {
    for (final address in [
      'https://refuge.\u0661\u0662\u0663',
      'https://refuge.\uff11\uff12\uff13',
      'https://refuge.example.\u0663',
      'https://refuge.\u0966\u0967/path',
      'https://refuge.1\u0661',
      'https://refuge.0x\uff21',
    ]) {
      expect(isWebAddress(address), isFalse, reason: address);
    }
  });

  test('a host that is a number in any script\'s digits is an IPv4 address', () {
    for (final address in [
      'https://\u0663',
      'https://\u0966\u0967',
      'https://\uff11\uff12\uff17.\uff10.\uff10.\uff11',
      'https://1.2.3.\u0664',
    ]) {
      expect(isWebAddress(address), isTrue, reason: address);
    }
    // Twenty digits are past every limit an address holds, and still a number.
    expect(
      isWebAddress(
        'https://\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669\u0660'
        '\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669\u0660',
      ),
      isFalse,
    );
  });

  test('a digit past the radix reads no number, so the name is no number', () {
    expect(isWebAddress('https://refuge.0\u0669'), isTrue);
  });

  test('a port and a dotted IPv4 address read ASCII digits alone', () {
    expect(isWebAddress('https://refuge.example:\u0663'), isFalse);
    expect(isWebAddress('https://[::\u0661.2.3.4]'), isFalse);
    expect(isWebAddress('https://8.8.8.8'), isTrue);
    expect(isWebAddress('https://refuge.42'), isFalse);
  });

  test('a digit outside the basic plane is no digit of a number', () {
    expect(isWebAddress('https://refuge.\u{10D40}'), isTrue);
  });

  test('a name ending in letters is a name', () {
    expect(isWebAddress('https://refuge.example'), isTrue);
  });

  // What the API's parser refuses in a host, past the fixture's cases: each is refused as a
  // WHATWG URL parser refuses it, as `CONTRACT-GAPS.md` answers it, each expectation the one
  // `sdk-swift`'s `isWebAddress` gives for the same text.
  test('a port past 65,535, or holding anything but digits, is refused', () {
    expect(isWebAddress('https://refuge.example:65536/'), isFalse);
    expect(isWebAddress('https://refuge.example:99999/'), isFalse);
    expect(isWebAddress('https://refuge.example:8a/'), isFalse);
    expect(isWebAddress('https://refuge.example:65535/'), isTrue);
    expect(isWebAddress('https://refuge.example:0080/'), isTrue);
    expect(isWebAddress('https://refuge.example:/'), isTrue);
  });

  test('a malformed IPv6 literal is refused', () {
    for (final address in [
      'https://[2001:db8::1/',
      'https://[2001:db8:::1]/',
      'https://[1:2:3:4:5:6:7:8:9]/',
      'https://[::1]x/',
    ]) {
      expect(isWebAddress(address), isFalse, reason: address);
    }
    expect(isWebAddress('https://[::ffff:192.0.2.1]/'), isTrue);
  });

  test('a name ending in a number that is no IPv4 address is refused', () {
    for (final address in [
      'https://999.1.1.1/',
      'https://1.2.3.4.5/',
      'https://1.2.3.256/',
      'https://refuge.123/',
      'https://4294967296/',
      'https://08.1.1.1/',
    ]) {
      expect(isWebAddress(address), isFalse, reason: address);
    }
    for (final address in [
      'https://0x7f.1/',
      'https://017700000001/',
      'https://4294967295/',
    ]) {
      expect(isWebAddress(address), isTrue, reason: address);
    }
  });

  test('a character a host may not hold is refused', () {
    for (final address in [
      'https://ref<uge.example/',
      'https://ref|uge.example/',
      'https://ref^uge.example/',
    ]) {
      expect(isWebAddress(address), isFalse, reason: address);
    }
  });

  test('an escape in a host that spells no UTF-8 is refused', () {
    expect(isWebAddress('https://%C3%C3.example/'), isFalse);
    expect(isWebAddress('https://caf%C3%A9.example/'), isTrue);
  });

  test(
    'a host that is empty before its port or after its credentials is refused',
    () {
      expect(isWebAddress('https://:8443/'), isFalse);
      expect(isWebAddress('https://user@/'), isFalse);
    },
  );
}
