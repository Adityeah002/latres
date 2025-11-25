import 'dart:convert';

class Amiibo {
  final String amiiboSeries;
  final String character;
  final String gameSeries;
  final String head;
  final String image;
  final String name;
  final String tail;
  final String type;
  final ReleaseDates release;
  
  Amiibo({
    required this.amiiboSeries,
    required this.character,
    required this.gameSeries,
    required this.head,
    required this.image,
    required this.name,
    required this.tail,
    required this.type,
    required this.release,
  });

  factory Amiibo.fromJson(Map<String, dynamic> json) {
    return Amiibo(
      amiiboSeries: json['amiiboSeries'] ?? '',
      character: json['character'] ?? '',
      gameSeries: json['gameSeries'] ?? '',
      head: json['head'] ?? '',
      image: json['image'] ?? '',
      name: json['name'] ?? '',
      tail: json['tail'] ?? '',
      type: json['type'] ?? '',
      release: ReleaseDates.fromJson(json['release'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amiiboSeries': amiiboSeries,
      'character': character,
      'gameSeries': gameSeries,
      'head': head,
      'image': image,
      'name': name,
      'tail': tail,
      'type': type,
      'release': release.toJson(),
    };
  }
}

class ReleaseDates {
  final String? au;
  final String? eu;
  final String? jp;
  final String? na;

  ReleaseDates({this.au, this.eu, this.jp, this.na});

  factory ReleaseDates.fromJson(Map<String, dynamic> json) {
    return ReleaseDates(
      au: json['au'],
      eu: json['eu'],
      jp: json['jp'],
      na: json['na'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'au': au,
      'eu': eu,
      'jp': jp,
      'na': na,
    };
  }
}