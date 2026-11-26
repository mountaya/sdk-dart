import 'dart:async';

import 'package:mountaya_client/mountaya_client.dart' show AbortSignal;

import '../contracts/content_slot.dart';

/// The requests made of a map's slots, which answers whether one still owns
/// its slot, so a load that lands late draws nothing and a call withdrawn
/// gives the slot back (`map.slots.latest-request`).
///
/// A slot's content arrives some time after it is asked for, a specification
/// read by id, and a later request or a clear may be made meanwhile, or the
/// call that asked withdrawn through its `AbortSignal`. Each request holds a
/// token no other shares, and a load draws only while its token is its
/// slot's latest. A request a later call that can be withdrawn takes the slot
/// from is superseded rather than lost: it waits for that call to draw, end
/// or give the slot back, and draws as its own load answers once given it
/// back. A request that takes its slot for good, and a clear, end every such
/// wait, each request finding as it resumes that it lost.
///
/// It draws nothing and names no renderer.
final class SlotRequests {
  /// Requests of no slot.
  SlotRequests();

  /// The latest request for each slot a request is out for, by its token.
  final Map<ContentSlot, int> _latest = {};

  /// The last token handed out; tokens only grow, so none is ever reused.
  int _count = 0;

  /// Every request waiting for the call that took its slot to settle.
  final List<_Superseded> _superseded = [];

  /// Whether the request of [token] is still the latest for [slot].
  bool owns(ContentSlot slot, int token) => _latest[slot] == token;

  /// Every slot a request is out for, its content drawn or not.
  List<ContentSlot> get requestedSlots => _latest.keys.toList();

  /// Records the request of a call that can be withdrawn, and answers its
  /// token: the request the slot held, where it held one, is superseded, and
  /// waits for this one to settle.
  int claim(ContentSlot slot) {
    _count += 1;
    if (_latest[slot] case final held?) {
      _superseded.add(_Superseded(slot, held, _count));
    }
    _latest[slot] = _count;
    return _count;
  }

  /// Records a request that takes its slot for good, and answers its token:
  /// every request still waiting to be given the slot back loses it.
  int take(ContentSlot slot) {
    _count += 1;
    _latest[slot] = _count;
    _end(_superseded.where((record) => record.slot == slot));
    return _count;
  }

  /// Ends the latest request for [slot], as the slot is cleared for good, and
  /// every wait to be given it back.
  void release(ContentSlot slot) {
    _latest.remove(slot);
    _end(_superseded.where((record) => record.slot == slot));
  }

  /// Ends the supersessions the call of [token] made, as it drew or ended:
  /// each request it took a slot from finds, as it resumes, whether it has the
  /// slot back.
  void settle(int token) {
    _end(_superseded.where((record) => record.by == token));
  }

  /// Withdraws the call of [token], made for [slot], before it drew: where it
  /// still owns the slot, the slot goes back to the request it took the slot
  /// from, where that request still waits, and is asked for by none otherwise.
  ///
  /// Its own wait to be given the slot back, where a later call superseded it,
  /// ends as well.
  void giveBack(ContentSlot slot, int token) {
    if (owns(slot, token)) {
      _Superseded? taken;
      for (final record in _superseded) {
        if (record.by == token && record.slot == slot) {
          taken = record;
          break;
        }
      }
      if (taken != null) {
        _latest[slot] = taken.token;
      } else {
        _latest.remove(slot);
      }
    }
    _end(_superseded.where((record) => record.token == token));
    settle(token);
  }

  /// Waits, while a call that took the slot from the request of [token] has not
  /// settled, for it to settle, again where another such call takes it
  /// meanwhile, and answers whether the request owns [slot] then.
  ///
  /// A wait whose [signal] aborts ends as the request is withdrawn, and throws
  /// the signal's reason.
  Future<bool> regains(ContentSlot slot, int token, AbortSignal? signal) async {
    while (true) {
      _Superseded? record;
      for (final held in _superseded) {
        if (held.token == token) {
          record = held;
          break;
        }
      }
      if (record == null) break;
      final waiter = Completer<void>();
      record.waiters.add(waiter);
      if (signal == null) {
        await waiter.future;
        continue;
      }
      final aborted = await Future.any([
        waiter.future.then((_) => false),
        signal.whenAborted.then((_) => true),
      ]);
      if (aborted) {
        _end(_superseded.where((held) => held.token == token));
        signal.throwIfAborted();
      }
    }
    signal?.throwIfAborted();
    return owns(slot, token);
  }

  /// Ends each of [records], completing every wait on it.
  void _end(Iterable<_Superseded> records) {
    final ended = records.toList();
    for (final record in ended) {
      _superseded.removeWhere(
        (held) => held.token == record.token && held.by == record.by,
      );
      for (final waiter in record.waiters) {
        if (!waiter.isCompleted) waiter.complete();
      }
    }
  }
}

/// A request a later call took its slot from, waiting for that call to
/// settle.
final class _Superseded {
  _Superseded(this.slot, this.token, this.by);

  /// The slot the request was made for.
  final ContentSlot slot;

  /// The request's own token.
  final int token;

  /// The token of the call that took the slot from it.
  final int by;

  /// Every wait on the request's supersession, completed as it ends.
  final List<Completer<void>> waiters = [];
}
