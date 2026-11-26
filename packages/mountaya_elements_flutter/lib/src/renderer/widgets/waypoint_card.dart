import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:mountaya_geo/mountaya_geo.dart';

import '../../seams/engines/device_link_opener.dart';
import '../engines/prepare_format_date_time_once.dart';
import '../rules/data_color.dart';
import '../rules/token_color.dart';
import 'glyph.dart';
import 'mountaya_scope.dart';
import 'tap_target.dart';

/// A card about one place of an itinerary: its mark and its name, the line under it, and what it
/// records, its services by name, when it can be used, how to reach it, its own fields, its links
/// and its photos, each section drawn only where it states a line, as Geo's `waypointCard`
/// gathers them.
///
/// ```dart
/// WaypointCard(
///   place: place,
///   formatCutoffAt: cutoffWriter(await deviceTimeZone()),
/// )
/// ```
///
/// `cutoffWriter` is the app's own, as the README writes it: it writes a
/// cut-off through `formatDateTime` in the device's time zone, and hands none
/// where that zone cannot be written, so no cut-off is drawn rather than one in
/// another zone.
///
/// The line under the name is the author's description, else the summary the place's record
/// assembles. A cut-off, and a `date` field, are written only by [formatCutoffAt], the time zone
/// being the app's. A phone, an email, a website, a booking page, a link field and a media link are
/// each a link only where Geo gives it an address, a website or a booking page only at a web
/// address, so no script is ever tapped: a tap on one opens its address in the app the device opens
/// it in, the browser, the phone or the mail app, as both native SDKs' cards do, or hands it to
/// [onLinkTap] in place of opening it where the app hands a handler. A hardware keyboard opens a
/// link too, Tab moving the focus onto it and Enter or Space opening it. A photo is drawn by
/// [photoBuilder] where the app hands one, and otherwise loaded from its address only where that
/// is a web address. A place that records nothing says so.
///
/// Its words are the scope's `waypointCard`, `profile` and `amenities` sections, each replaced by
/// [strings] where it names the word's path, its glyphs the scope's marker set, its figures written
/// in [units], the scope's locale in metric unless the app hands others, and its colours the
/// scope's tokens.
final class WaypointCard extends StatelessWidget {
  /// The card of [place].
  const WaypointCard({
    super.key,
    required this.place,
    this.units,
    this.formatCutoffAt,
    this.photoBuilder,
    this.onLinkTap,
    this.strings,
  });

  /// The place the card states.
  final ItineraryPlace place;

  /// The units every figure is written in, the scope's locale in metric where `null`.
  final UnitPreferences? units;

  /// Writes a cut-off's moment, and a `date` field's, the app's time zone being its own.
  final String Function(DateTime cutoffAt)? formatCutoffAt;

  /// Called to draw one of the place's photos in place of the card's own loading of its address.
  final Widget Function(BuildContext context, WaypointDetailsPhoto photo)?
  photoBuilder;

  /// Called with the address of a link tapped, which the app then opens itself; where `null`, the
  /// card opens it in the app the device opens it in.
  final ValueChanged<String>? onLinkTap;

  /// Words replacing the scope's, keyed by their path, `waypointCard.empty`.
  final Map<String, String>? strings;

  @override
  Widget build(BuildContext context) {
    // A cut-off and a `date` field are written by the app, through Geo's `formatDateTime` as
    // often as not: its zones are decoded once the first frame is drawn, off the UI isolate.
    prepareFormatDateTimeOnce();
    final scope = MountayaScope.of(context);
    final tokens = MountayaScope.tokensOf(context);
    final scheme = MountayaScope.schemeOf(context);
    String word(String path) => strings?[path] ?? scope.word(path);
    final facts = waypointCard(
      place.details,
      scope,
      units ?? UnitPreferences(language: scope.locale),
      formatCutoffAt: formatCutoffAt,
    );
    final foreground = tokenColor(tokens.panelFg, scheme);
    final dimmed = tokenColor(tokens.dimmed, scheme);
    final accent = tokenColor(tokens.accent, scheme);
    final base = DefaultTextStyle.of(
      context,
    ).style.copyWith(color: foreground, fontSize: 14);
    final small = base.copyWith(fontSize: 12);
    final glyph = placeGlyph(place.glyph, scope.markerGlyphs);

    final heading = small.copyWith(fontWeight: FontWeight.w600, color: dimmed);
    _FactLine factLine(WaypointCardFactsLine line) => _FactLine(
      line: line,
      labelStyle: small,
      valueStyle: base,
      accent: accent,
      onLinkTap: onLinkTap,
    );

    return DefaultTextStyle(
      style: base,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tokenColor(tokens.panelBg, scheme),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: tokenColor(tokens.panelBorder, scheme)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color:
                          dataColor(place.color) ??
                          tokenColor(tokens.waypointCardMarkColor, scheme),
                      shape: BoxShape.circle,
                    ),
                    child: glyph == null
                        ? null
                        : Glyph(
                            name: glyph,
                            set: scope.markerGlyphs,
                            size: 18,
                            color: tokenColor(
                              tokens.waypointCardMarkFg,
                              scheme,
                            ),
                          ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          place.name ?? word('profile.unlabelledWaypoint'),
                          style: base.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (facts.headline case final headline?)
                        Text(headline, style: small.copyWith(color: dimmed)),
                    ],
                  ),
                ),
              ],
            ),
            if (facts.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      word('waypointCard.empty'),
                      style: base.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      word('waypointCard.emptyHint'),
                      style: small.copyWith(color: dimmed),
                    ),
                  ],
                ),
              ),
            if (facts.services.isNotEmpty)
              _CardSection(
                title: word('waypointCard.amenities'),
                style: heading,
                children: [
                  for (final service in facts.services)
                    MergeSemantics(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            if (scope.markerGlyphs.markup.containsKey(
                              amenityGlyph(service.amenity),
                            )) ...[
                              Glyph(
                                name: amenityGlyph(service.amenity),
                                set: scope.markerGlyphs,
                                size: 14,
                                color: foreground,
                              ),
                              const SizedBox(width: 6),
                            ],
                            Flexible(
                              child: Text(
                                strings?['amenities.${service.amenity.value}'] ??
                                    service.name,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            if (facts.timing.isNotEmpty)
              _CardSection(
                title: word('waypointCard.timing'),
                style: heading,
                children: [for (final line in facts.timing) factLine(line)],
              ),
            if (facts.contact.isNotEmpty)
              _CardSection(
                title: word('waypointCard.contact'),
                style: heading,
                children: [for (final line in facts.contact) factLine(line)],
              ),
            if (facts.fields.isNotEmpty)
              _CardSection(
                title: word('waypointCard.properties'),
                style: heading,
                children: [
                  for (final field in facts.fields)
                    factLine(
                      WaypointCardFactsLine(
                        label: field.label,
                        value: field.value,
                        href: field.href,
                        isExternal: field.href != null,
                      ),
                    ),
                ],
              ),
            if (facts.links.isNotEmpty || facts.photos.isNotEmpty)
              _CardSection(
                title: word('waypointCard.media'),
                style: heading,
                children: [
                  for (final photo in facts.photos)
                    if (photoBuilder != null || isWebAddress(photo.url))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: _Photo(
                          photo: photo,
                          placeName: place.name,
                          photoBuilder: photoBuilder,
                          placeholder: tokenColor(tokens.panelBorder, scheme),
                        ),
                      ),
                  for (final link in facts.links)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: _LinkedText(
                        text: link.label,
                        href: link.href,
                        style: base,
                        accent: accent,
                        onLinkTap: onLinkTap,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// A section of a waypoint card: its [title], read as a heading, over its [children].
final class _CardSection extends StatelessWidget {
  const _CardSection({
    required this.title,
    required this.style,
    required this.children,
  });

  /// The section's title, in the scope's words or the app's.
  final String title;

  /// The style the title is written in.
  final TextStyle style;

  /// What the section states.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(title, style: style)),
        const SizedBox(height: 4),
        ...children,
      ],
    ),
  );
}

/// One line of a waypoint card's facts: its label, dimmed, then its value, linked where it
/// carries an address.
final class _FactLine extends StatelessWidget {
  const _FactLine({
    required this.line,
    required this.labelStyle,
    required this.valueStyle,
    required this.accent,
    required this.onLinkTap,
  });

  /// The fact stated.
  final WaypointCardFactsLine line;

  /// The style the label is written in.
  final TextStyle labelStyle;

  /// The style the value is written in.
  final TextStyle valueStyle;

  /// The colour a link is drawn in.
  final Color accent;

  /// Called with the address of a link tapped, or `null` for the device to open it.
  final ValueChanged<String>? onLinkTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 2),
    child: MergeSemantics(
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.end,
        children: [
          Opacity(opacity: 0.7, child: Text(line.label, style: labelStyle)),
          _LinkedText(
            text: line.value,
            href: line.href,
            style: valueStyle,
            accent: accent,
            onLinkTap: onLinkTap,
          ),
        ],
      ),
    ),
  );
}

/// A waypoint card's [text], a link to [href] where it carries one: opened by the app's
/// [onLinkTap] where it hands one, and in the app the device opens it in otherwise.
final class _LinkedText extends StatelessWidget {
  const _LinkedText({
    required this.text,
    required this.href,
    required this.style,
    required this.accent,
    required this.onLinkTap,
  });

  /// The text written.
  final String text;

  /// The address the text links to, or `null` for plain text.
  final String? href;

  /// The style the text is written in.
  final TextStyle style;

  /// The colour a link is drawn in.
  final Color accent;

  /// Called with the address of a link tapped, or `null` for the device to open it.
  final ValueChanged<String>? onLinkTap;

  @override
  Widget build(BuildContext context) {
    final href = this.href;
    if (href == null) return Text(text, style: style);
    final open =
        onLinkTap ??
        (String address) => unawaited(DeviceLinkOpener().open(address));
    return Semantics(
      link: true,
      child: TapTarget(
        onTap: () => open(href),
        borderRadius: BorderRadius.circular(2),
        child: Text(
          text,
          style: style.copyWith(
            color: accent,
            decoration: TextDecoration.underline,
            decorationColor: accent,
          ),
        ),
      ),
    );
  }
}

/// One of a place's photos: the app's drawing of it, or the card's own, loaded from its web
/// address.
final class _Photo extends StatelessWidget {
  const _Photo({
    required this.photo,
    required this.placeName,
    required this.photoBuilder,
    required this.placeholder,
  });

  /// The photo drawn.
  final WaypointDetailsPhoto photo;

  /// The place's name, which labels a photo with no caption.
  final String? placeName;

  /// Called to draw the photo in place of the card's own loading, where the app hands one.
  final Widget Function(BuildContext context, WaypointDetailsPhoto photo)?
  photoBuilder;

  /// The colour shown while the photo loads, and where it fails to.
  final Color placeholder;

  @override
  Widget build(BuildContext context) {
    if (photoBuilder case final build?) return build(context, photo);
    final ground = ColoredBox(color: placeholder);
    return Semantics(
      image: true,
      label: photo.caption ?? placeName ?? '',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 80, maxHeight: 160),
          child: Image.network(
            photo.url,
            fit: BoxFit.contain,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stackTrace) => ground,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : ground,
          ),
        ),
      ),
    );
  }
}
