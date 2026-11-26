import 'package:mountaya_geo/mountaya_geo.dart'
    show
        FollowedRoute,
        GuidancePlan,
        NavigationState,
        NavigationStatus,
        duePrompt,
        guidancePlanOf;

import '../../seams/contracts/navigation_voice.dart';

/// The guidance of one navigation: the route it guides, laid out by Geo's `guidancePlanOf`, and
/// the prompts of that route already said, each said once through [voice].
///
/// It decides nothing a navigation decides. The device engine tells it of each route the machine
/// follows, [follow], and asks it at each state the machine commits which prompt is due, [guide],
/// a prompt said once per route and only while the traveller is on it; a new route, a stop and a
/// close hush the voice. It reads no clock: a prompt is due by where the traveller stands.
final class GuidanceEngine {
  /// Guidance that says each prompt through [voice].
  GuidanceEngine({required this.voice});

  /// The voice each prompt is said through.
  final NavigationVoice voice;

  FollowedRoute? _route;
  GuidancePlan? _plan;

  /// Every prompt of the route guided that was said, by its id.
  final Set<int> _said = {};

  /// The route guided, the one the navigation followed when last told, or `null` where it follows
  /// none.
  FollowedRoute? get route => _route;

  /// The plan of [route], or `null` where it follows none or one with no vertex that names a
  /// place.
  GuidancePlan? get plan => _plan;

  /// Keeps to [route], the route the navigation follows, and answers whether it is another than
  /// the one guided: then the voice is hushed, the route laid out afresh, and nothing of it said.
  ///
  /// A route is the one guided where it holds what that one holds, as Geo compares a route.
  bool follow(FollowedRoute? route) {
    if (route == _route) return false;
    _route = route;
    _plan = route == null ? null : guidancePlanOf(route);
    _said.clear();
    voice.hush();
    return true;
  }

  /// Says the prompt due in [state], where the navigation is `navigating` on the route guided and
  /// that prompt was not said before.
  void guide(NavigationState state) {
    final plan = _plan;
    if (plan == null || state.status != NavigationStatus.navigating) return;
    if (state.route != _route) return;
    final due = duePrompt(plan, state.progress);
    if (due != null && _said.add(due.id)) voice.say(due.instruction);
  }

  /// Forgets the route guided and what was said along it, and hushes the voice, as a navigation
  /// stops or closes.
  void halt() {
    _route = null;
    _plan = null;
    _said.clear();
    voice.hush();
  }
}
