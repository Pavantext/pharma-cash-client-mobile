import 'dart:math';

// Temporary passwords an owner can read out at the counter: two medicinal
// plants and four digits, e.g. "Tulsi-4827-Neem". Same list as the web app.
// Employees must replace it on first sign-in, and the server locks the
// account after 5 wrong tries.

const List<String> herbs = <String>[
  'Tulsi',
  'Neem',
  'Amla',
  'Haldi',
  'Adrak',
  'Pudina',
  'Ajwain',
  'Jeera',
  'Methi',
  'Brahmi',
  'Giloy',
  'Ashoka',
  'Arjuna',
  'Shatavari',
  'Guggul',
  'Triphala',
  'Elaichi',
  'Laung',
  'Kesar',
  'Dalchini',
  'Saunf',
  'Kalonji',
  'Moringa',
  'Aloe',
  'Bael',
  'Jamun',
  'Karela',
  'Lemon',
  'Mulethi',
  'Vacha',
  'Nagkesar',
  'Kokum',
];

String generateTempPassword({Random? random}) {
  final Random rng = random ?? Random.secure();
  final String first = herbs[rng.nextInt(herbs.length)];
  String second = herbs[rng.nextInt(herbs.length)];
  while (second == first) {
    second = herbs[rng.nextInt(herbs.length)];
  }
  final String digits = rng.nextInt(10000).toString().padLeft(4, '0');
  return '$first-$digits-$second';
}
