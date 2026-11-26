import '../contracts/elevation_point.dart';
import '../contracts/profile_range.dart';
import 'nearest_sample_index.dart';

/// How many equal columns a scrub reads a profile's window through, the
/// `columns` `geo/profile-scrub-grid.json` declares.
///
/// On a chart three hundred pixels wide it is a little over one pixel a
/// column, finer than a pointer is read and than a curve of five hundred
/// samples can show. It is a count rather than a width, so a chart reads its
/// pointer without measuring itself, and a column is exactly what a key press
/// steps.
const int profileScrubColumns = 240;

/// The fraction of a column its centre stands at.
const double _columnCentre = 0.5;

/// The sample of [points] each column of a scrub over [window] resolves to,
/// column by column from the window's start (`geo.profile.scrub-grid`): the
/// one [nearestSampleIndex] finds nearest the distance at the column's centre,
/// [scrubDistance], and `null` for a series with no sample.
///
/// A chart reads a pointer and a key press through the same grid, and a
/// navigator drags through it.
List<int?> scrubGrid(List<ElevationPoint> points, ProfileRange window) => [
  for (var column = 0; column < profileScrubColumns; column++)
    nearestSampleIndex(points, scrubDistance(column, window)),
];

/// The distance [column] of a scrub over [window] stands for, in meters from
/// the itinerary's start: `window.from + (column + 0.5) / 240` of the window's
/// width, the window read as given (`geo.profile.scrub-grid`).
///
/// A window's edge a navigator drags is a place on the axis rather than a
/// sample, so it moves by this distance and never snaps to a sample.
double scrubDistance(int column, ProfileRange window) =>
    window.from +
    (column + _columnCentre) / profileScrubColumns * (window.to - window.from);
