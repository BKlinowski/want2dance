import 'package:flutter/material.dart';

enum DanceCategory {
  st('Standard'),
  la('Łacina');

  const DanceCategory(this.displayName);

  final String displayName;

  List<DanceStyle> get styles =>
      DanceStyle.values.where((s) => s.danceCategory == this).toList();

  List<Color> get gradientColors => switch (this) {
    DanceCategory.st => const [
      Color.fromARGB(200, 12, 112, 242),
      Color.fromARGB(200, 50, 12, 242),
    ],
    DanceCategory.la => const [
      Color.fromARGB(200, 244, 159, 0),
      Color.fromARGB(200, 244, 98, 0),
    ],
  };

  Color get accentColor => switch (this) {
    DanceCategory.st => const Color.fromARGB(255, 56, 150, 242),
    DanceCategory.la => const Color.fromARGB(255, 244, 159, 0),
  };

  String get iconAsset => switch (this) {
    DanceCategory.st => 'assets/icons/standard_icon.png',
    DanceCategory.la => 'assets/icons/latino_icon.png',
  };

  static DanceCategory? tryParse(String? raw) {
    if (raw == null) return null;
    for (final value in DanceCategory.values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}

enum DanceStyle {
  waltzv('Walc wiedeński', DanceCategory.st),
  waltze('Walc angielski', DanceCategory.st),
  tango('Tango', DanceCategory.st),
  quickstep('Quickstep', DanceCategory.st),
  foxtrot('Foxtrot', DanceCategory.st),

  chaCha('Cha-cha', DanceCategory.la),
  samba('Samba', DanceCategory.la),
  jive('Jive', DanceCategory.la),
  rumba('Rumba', DanceCategory.la),
  pasoDoble('Paso doble', DanceCategory.la);

  const DanceStyle(this.displayName, this.danceCategory);

  final String displayName;
  final DanceCategory danceCategory;

  static DanceStyle? tryParse(String? raw) {
    if (raw == null) return null;
    for (final value in DanceStyle.values) {
      if (value.name == raw) return value;
    }
    return null;
  }
}
