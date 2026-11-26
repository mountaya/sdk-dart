/// The names of members every JavaScript object has, which a key read from
/// JSON may state.
const Set<String> _prototypeMemberNames = {
  '__proto__',
  'constructor',
  'prototype',
};

/// Whether [key] names a member every JavaScript object has: `__proto__`,
/// `constructor` or `prototype`.
///
/// A fold of a consumer's words or of a paint's patch leaves such a key out, as
/// the first SDK's merge does, so a word or a rank band lands in every SDK
/// alike (`geo.i18n.bundle-resolution`, `geo.style.map-paint`).
bool isPrototypeMemberName(String key) => _prototypeMemberNames.contains(key);
