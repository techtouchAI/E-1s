/// An element the teacher inserts into a printed plan sheet: a picked
/// picture or one of the predefined drawing shapes.
///
/// Inserts are stored with the sheet settings (as file paths and geometry,
/// never as bytes, so the settings stay small in `SharedPreferences`), drawn
/// on the composed A4 sheet, and printed in the PDF and Word exports, so
/// every renderer shows the same element in the same place.
library;

/// What the insert renders from.
enum SheetInsertKind {
  /// A picture picked from the device, stored as a file path.
  image,

  /// A vector shape drawn natively on the sheet canvas.
  shape,
}

/// The predefined shape palette offered by the insert toolbox.
///
/// [label] is the Arabic name shown in the interface (the application is
/// Arabic) while [englishLabel] is what the sheet itself prints in the Word
/// list of elements — the sheet content stays English.
enum SheetShape {
  line('خط', 'Line'),
  rectangle('مستطيل', 'Rectangle'),
  ellipse('قطع ناقص', 'Ellipse'),
  triangle('مثلث', 'Triangle'),
  arrowRight('سهم إلى اليمين', 'Arrow right'),
  arrowLeft('سهم إلى اليسار', 'Arrow left'),
  arrowUp('سهم إلى الأعلى', 'Arrow up'),
  arrowDown('سهم إلى الأسفل', 'Arrow down'),
  flowProcess('مخطط: عملية', 'Flowchart: process'),
  flowDecision('مخطط: قرار', 'Flowchart: decision'),
  flowDocument('مخطط: مستند', 'Flowchart: document'),
  flowData('مخطط: بيانات', 'Flowchart: data'),
  aidBook('وسيلة: كتاب', 'Aid: book'),
  aidBoard('وسيلة: سبورة', 'Aid: board'),
  aidScreen('وسيلة: شاشة', 'Aid: screen');

  const SheetShape(this.label, this.englishLabel);

  /// Arabic name shown on the toolbox menu and in the elements list.
  final String label;

  /// English name printed on the sheet (Word list of elements).
  final String englishLabel;
}

/// One inserted element: its kind, geometry in PDF points, and either the
/// shape to draw or the picture file to show.
///
/// While [x] and [y] are null the element flows at the end of the composed
/// content of every page it is laid on; once the teacher drags it on the A4
/// canvas it records absolute page coordinates (plus the [page] it was
/// dropped on) and is drawn there instead, above the finished page.
class SheetInsert {
  const SheetInsert({
    required this.id,
    required this.kind,
    this.shape = SheetShape.rectangle,
    this.imagePath = '',
    this.widthPt = 160,
    this.heightPt = 60,
    this.x,
    this.y,
    this.page = 0,
  });

  factory SheetInsert.fromJson(Map<String, dynamic> json) {
    final kind = SheetInsertKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () => SheetInsertKind.shape,
    );
    final shapeName = json['shape'] as String?;
    return SheetInsert(
      id: (json['id'] as String?) ?? '',
      kind: kind,
      shape: SheetShape.values.firstWhere(
        (s) => s.name == shapeName,
        orElse: () => SheetShape.rectangle,
      ),
      imagePath: (json['imagePath'] as String?) ?? '',
      widthPt: (json['widthPt'] as num?)?.toDouble() ?? 160,
      heightPt: (json['heightPt'] as num?)?.toDouble() ?? 60,
      x: (json['x'] as num?)?.toDouble(),
      y: (json['y'] as num?)?.toDouble(),
      page: (json['page'] as num?)?.round() ?? 0,
    );
  }

  /// Smallest and largest width the teacher may set, in PDF points.
  static const double minWidthPt = 40;
  static const double maxWidthPt = 500;

  final String id;
  final SheetInsertKind kind;

  /// The shape to draw; always non-null (defaults to a rectangle) so a
  /// malformed saved value still renders something sensible.
  final SheetShape shape;

  /// File path of the picked picture for [SheetInsertKind.image].
  final String imagePath;

  /// Target width in PDF points.
  final double widthPt;

  /// Target height in PDF points.
  final double heightPt;

  /// Left edge of the element in page points, or null while it still flows
  /// after the composed content.
  final double? x;

  /// Top edge of the element in page points, or null while it still flows
  /// after the composed content.
  final double? y;

  /// Zero-based page index the absolutely-positioned element is drawn on.
  final int page;

  /// Whether the teacher has placed the element at absolute coordinates.
  bool get isPositioned => x != null && y != null;

  bool get isValid =>
      id.isNotEmpty &&
      widthPt > 0 &&
      heightPt > 0 &&
      (kind == SheetInsertKind.shape || imagePath.isNotEmpty);

  /// Arabic name for the interface: «صورة» or the shape's Arabic name.
  String get label => kind == SheetInsertKind.image ? 'صورة' : shape.label;

  /// English name printed on the sheet itself.
  String get englishLabel =>
      kind == SheetInsertKind.image ? 'Picture' : shape.englishLabel;

  SheetInsert copyWith({
    String? id,
    SheetInsertKind? kind,
    SheetShape? shape,
    String? imagePath,
    double? widthPt,
    double? heightPt,
    double? x,
    double? y,
    int? page,
  }) =>
      SheetInsert(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        shape: shape ?? this.shape,
        imagePath: imagePath ?? this.imagePath,
        widthPt: widthPt ?? this.widthPt,
        heightPt: heightPt ?? this.heightPt,
        x: x ?? this.x,
        y: y ?? this.y,
        page: page ?? this.page,
      );

  /// Resizes the element to [width] points, keeping its aspect ratio.
  SheetInsert resizedTo(double width) {
    final w = width.clamp(minWidthPt, maxWidthPt).toDouble();
    final height = widthPt <= 0 ? heightPt : heightPt * (w / widthPt);
    return copyWith(widthPt: w, heightPt: height);
  }

  /// Places the element at absolute page coordinates (the geometry the
  /// viewer reports after a drag or a resize on the sheet).
  SheetInsert placedOn(int pageIndex, double left, double top, double width, double height) =>
      copyWith(
        page: pageIndex < 0 ? 0 : pageIndex,
        x: left,
        y: top,
        widthPt: width,
        heightPt: height,
      );

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'kind': kind.name,
        'shape': shape.name,
        'imagePath': imagePath,
        'widthPt': widthPt,
        'heightPt': heightPt,
        'x': x,
        'y': y,
        'page': page,
      };

  @override
  bool operator ==(Object other) =>
      other is SheetInsert &&
      other.id == id &&
      other.kind == kind &&
      other.shape == shape &&
      other.imagePath == imagePath &&
      other.widthPt == widthPt &&
      other.heightPt == heightPt &&
      other.x == x &&
      other.y == y &&
      other.page == page;

  @override
  int get hashCode =>
      Object.hash(id, kind, shape, imagePath, widthPt, heightPt, x, y, page);
}

/// Border drawn along the page margins of a plan sheet.
enum SheetFrameStyle {
  /// No frame (the plain sheet).
  none('بلا إطار'),

  /// One continuous hairline.
  solid('خط مفرد'),

  /// A thin outer line with a thicker inner line.
  doubleLine('خط مزدوج'),

  /// Dashed hairline.
  dashed('خط متقطّع');

  const SheetFrameStyle(this.label);

  /// Arabic name shown on the frame chips.
  final String label;

  /// Clearance between the content box and the frame, in points.
  static const double contentInset = 10;

  /// Dash/gap lengths of the [dashed] style, in points.
  static const double dashOn = 6;
  static const double dashOff = 4;

  /// `w:pgBorders` value for the Word export; null when no frame.
  String? get docxBorderValue => switch (this) {
        SheetFrameStyle.none => null,
        SheetFrameStyle.solid => 'single',
        SheetFrameStyle.dashed => 'dashed',
        SheetFrameStyle.doubleLine => 'double',
      };
}

/// Page-margin size offered for the plan sheets.
///
/// [auto] keeps the sheet renderer's current width (28 pt); the other presets
/// are fixed point sizes applied identically to the preview, the PDF and the
/// Word export.
enum SheetMarginPreset {
  auto('تلقائي'),
  normal('عادي'),
  tight('ضيّق'),
  moderate('متوسط');

  const SheetMarginPreset(this.label);

  /// Arabic name shown on the margin chips.
  final String label;

  /// The margin in PDF points for this preset, keeping [current] when the
  /// preset is [auto].
  double resolve({required double current}) => switch (this) {
        SheetMarginPreset.auto => current,
        SheetMarginPreset.normal => 44,
        SheetMarginPreset.tight => 18,
        SheetMarginPreset.moderate => 36,
      };
}
