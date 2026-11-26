import 'package:flutter_test/flutter_test.dart';
import 'package:mountaya_elements_flutter/src/seams/contracts/request_answer.dart';

void main() {
  test(
    'a request failed where it reached no answer, or one of 400 or more',
    () {
      const url = 'https://tiles.example.test/1/2/3.pbf';
      expect(const RequestAnswer(url, null).isFailure, isTrue);
      expect(const RequestAnswer(url, 401).isFailure, isTrue);
      expect(const RequestAnswer(url, 404).isFailure, isTrue);
      expect(const RequestAnswer(url, 503).isFailure, isTrue);
      expect(const RequestAnswer(url, 200).isFailure, isFalse);
      expect(const RequestAnswer(url, 204).isFailure, isFalse);
      expect(const RequestAnswer(url, 304).isFailure, isFalse);
      expect(const RequestAnswer(url, 401), const RequestAnswer(url, 401));
      expect(
        const RequestAnswer(url, 401),
        isNot(const RequestAnswer(url, 403)),
      );
      expect(
        const RequestAnswer(url, 401, isSuperseded: true),
        isNot(const RequestAnswer(url, 401)),
      );
    },
  );
}
