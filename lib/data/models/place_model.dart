import 'dart:convert';

class PlaceModel {
  final int id;
  final String name;
  final String country;
  final String description;
  final String imageUrl;
  final String thumbnailUrl;
  final double latitude;
  final double longitude;
  final String category;
  final double rating;
  bool isFavorite;

  PlaceModel({
    required this.id,
    required this.name,
    required this.country,
    required this.description,
    required this.imageUrl,
    required this.thumbnailUrl,
    required this.latitude,
    required this.longitude,
    required this.category,
    required this.rating,
    this.isFavorite = false,
  });

  PlaceModel copyWith({
    int? id,
    String? name,
    String? country,
    String? description,
    String? imageUrl,
    String? thumbnailUrl,
    double? latitude,
    double? longitude,
    String? category,
    double? rating,
    bool? isFavorite,
  }) {
    return PlaceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      country: country ?? this.country,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      category: category ?? this.category,
      rating: rating ?? this.rating,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'country': country,
        'description': description,
        'imageUrl': imageUrl,
        'thumbnailUrl': thumbnailUrl,
        'latitude': latitude,
        'longitude': longitude,
        'category': category,
        'rating': rating,
        'isFavorite': isFavorite,
      };

  factory PlaceModel.fromJson(Map<String, dynamic> json) => PlaceModel(
        id: json['id'],
        name: json['name'],
        country: json['country'],
        description: json['description'],
        imageUrl: json['imageUrl'],
        thumbnailUrl: json['thumbnailUrl'],
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        category: json['category'],
        rating: (json['rating'] as num).toDouble(),
        isFavorite: json['isFavorite'] ?? false,
      );

  String toJsonString() => jsonEncode(toJson());

  factory PlaceModel.fromJsonString(String jsonStr) =>
      PlaceModel.fromJson(jsonDecode(jsonStr));

  // Maps a raw jsonplaceholder photo + index to a rich PlaceModel
  factory PlaceModel.fromApiPhoto(Map<String, dynamic> photo, int index) {
    final dest = _destinations[index % _destinations.length];
    return PlaceModel(
      id: photo['id'] as int,
      name: dest['name']!,
      country: dest['country']!,
      description: dest['description']!,
      imageUrl: 'https://picsum.photos/seed/${photo['id']}/600/400',
      thumbnailUrl: 'https://picsum.photos/seed/${photo['id']}/150/150',
      latitude: double.parse(dest['lat']!),
      longitude: double.parse(dest['lon']!),
      category: dest['category']!,
      rating: 3.5 + (index % 15) * 0.1,
    );
  }

  static const List<Map<String, String>> _destinations = [
    {
      'name': 'Lake Tekapo',
      'country': 'New Zealand',
      'description':
          'Stunning turquoise lake surrounded by snow-capped mountains. A must-visit destination for nature lovers and photographers.',
      'lat': '-43.8867',
      'lon': '170.5152',
      'category': 'Lake',
    },
    {
      'name': 'Santorini',
      'country': 'Greece',
      'description':
          'Famous for its dramatic views, stunning sunsets, white-washed buildings, and crystal clear waters of the Aegean Sea.',
      'lat': '36.3932',
      'lon': '25.4615',
      'category': 'Beach',
    },
    {
      'name': 'Kyoto Temple',
      'country': 'Japan',
      'description':
          'Ancient Buddhist and Shinto temples scattered throughout a city that captures the essence of old Japan with its geisha districts and traditional architecture.',
      'lat': '35.0116',
      'lon': '135.7681',
      'category': 'Culture',
    },
    {
      'name': 'Banff National Park',
      'country': 'Canada',
      'description':
          "Canada's oldest national park, known for its spectacular mountain scenery, turquoise glacial lakes, and abundant wildlife.",
      'lat': '51.4968',
      'lon': '-115.9281',
      'category': 'Mountain',
    },
    {
      'name': 'Lake Bled',
      'country': 'Slovenia',
      'description':
          'A glacial lake in the Julian Alps with a tiny island containing a church and a medieval castle on a cliff above the lake.',
      'lat': '46.3614',
      'lon': '14.0927',
      'category': 'Lake',
    },
    {
      'name': 'Lake Louise',
      'country': 'Canada',
      'description':
          'A glacially-fed lake known for its stunning turquoise color, surrounded by mountain peaks, glaciers, and dense forests.',
      'lat': '51.4254',
      'lon': '-116.1773',
      'category': 'Lake',
    },
    {
      'name': 'Amalfi Coast',
      'country': 'Italy',
      'description':
          'A stretch of coastline on the southern edge of the Sorrentine Peninsula in Italy, known for its clifftop villages and Mediterranean scenery.',
      'lat': '40.6340',
      'lon': '14.6027',
      'category': 'Beach',
    },
    {
      'name': 'Bali',
      'country': 'Indonesia',
      'description':
          'An Indonesian island known for its forested volcanic mountains, iconic rice paddies, beaches and coral reefs.',
      'lat': '-8.3405',
      'lon': '115.0920',
      'category': 'Beach',
    },
    {
      'name': 'Machu Picchu',
      'country': 'Peru',
      'description':
          'A 15th-century Inca citadel located in the Eastern Cordillera of southern Peru on a mountain ridge above the Sacred Valley.',
      'lat': '-13.1631',
      'lon': '-72.5450',
      'category': 'Heritage',
    },
    {
      'name': 'Swiss Alps',
      'country': 'Switzerland',
      'description':
          'The Swiss portion of the Alps mountain range, covering about 65% of the country, with iconic peaks and pristine skiing destinations.',
      'lat': '46.8182',
      'lon': '8.2275',
      'category': 'Mountain',
    },
    {
      'name': 'Maldives',
      'country': 'Maldives',
      'description':
          'A tropical nation in the Indian Ocean comprised of 26 ring-shaped atolls made up of over 1,000 coral islands, known for clear lagoons and reefs.',
      'lat': '3.2028',
      'lon': '73.2207',
      'category': 'Beach',
    },
    {
      'name': 'Patagonia',
      'country': 'Argentina',
      'description':
          'A sparsely populated region at the southern end of South America, shared by Argentina and Chile, known for dramatic landscapes.',
      'lat': '-50.9423',
      'lon': '-73.4068',
      'category': 'Mountain',
    },
    {
      'name': 'Angkor Wat',
      'country': 'Cambodia',
      'description':
          "The world's largest religious monument and a masterpiece of Khmer architecture, originally constructed as a Hindu temple in the 12th century.",
      'lat': '13.4125',
      'lon': '103.8667',
      'category': 'Heritage',
    },
    {
      'name': 'Cappadocia',
      'country': 'Turkey',
      'description':
          'A historical region in Central Anatolia known for its distinctive "fairy chimneys," ancient cave dwellings, and hot-air balloon rides.',
      'lat': '38.6431',
      'lon': '34.8289',
      'category': 'Culture',
    },
    {
      'name': 'Plitvice Lakes',
      'country': 'Croatia',
      'description':
          'A series of 16 terraced lakes connected by waterfalls and surrounded by forests, known for their distinctive turquoise colors.',
      'lat': '44.8654',
      'lon': '15.5820',
      'category': 'Lake',
    },
    {
      'name': 'Safari Serengeti',
      'country': 'Tanzania',
      'description':
          'Famous for its annual migration of over 1.5 million white-bearded wildebeest and 250,000 zebra during the months of June and July.',
      'lat': '-2.3333',
      'lon': '34.8333',
      'category': 'Wildlife',
    },
    {
      'name': 'Northern Lights',
      'country': 'Iceland',
      'description':
          'Experience the magical aurora borealis dancing across the sky in Iceland, best viewed from September to March.',
      'lat': '64.9631',
      'lon': '-19.0208',
      'category': 'Nature',
    },
    {
      'name': 'Great Barrier Reef',
      'country': 'Australia',
      'description':
          "The world's largest coral reef system, stretching over 2,300 km in the Coral Sea, off the coast of Queensland, Australia.",
      'lat': '-18.2871',
      'lon': '147.6992',
      'category': 'Beach',
    },
    {
      'name': 'Fjords of Norway',
      'country': 'Norway',
      'description':
          'Dramatic, glacier-carved inlets that cut deep into the mountains of western Norway, offering breathtaking scenery and outdoor adventures.',
      'lat': '61.0000',
      'lon': '6.5000',
      'category': 'Mountain',
    },
    {
      'name': 'Taj Mahal',
      'country': 'India',
      'description':
          'An ivory-white marble mausoleum on the right bank of the Yamuna river in Agra. A UNESCO World Heritage Site and one of the Seven Wonders of the World.',
      'lat': '27.1751',
      'lon': '78.0421',
      'category': 'Heritage',
    },
  ];

}
