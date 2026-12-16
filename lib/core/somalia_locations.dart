class SomaliaLocations {
  static const String allSomalia = 'All Somalia';

  static const Map<String, List<String>> regions = {
    'Awdal': ['Borama', 'Zeila', 'Lughaya', 'Baki'],
    'Woqooyi Galbeed': ['Hargeisa', 'Berbera', 'Gebiley'],
    'Togdheer': ['Burao', 'Oodweyne', 'Buhodle', 'Sheikh'],
    'Sanaag': ['Erigavo', 'Las Khorey', 'Ceel Afweyn', 'Badhan'],
    'Sool': ['Las Anod', 'Taleh', 'Aynaba', 'Hudun'],
    'Bari': ['Bosaso', 'Qandala', 'Caluula', 'Iskushuban', 'Bandarbeyla'],
    'Nugaal': ['Garowe', 'Eyl', 'Dangorayo'],
    'Mudug': ['Galkayo', 'Galdogob', 'Harardhere', 'Hobyo', 'Jariban'],
    'Galgaduud': ['Dhuusamarreeb', 'Abudwaq', 'Adado', 'Ceel Buur', 'Galcad'],
    'Hiiraan': ['Beledweyne', 'Buloburde', 'Jalalaqsi', 'Matabaan'],
    'Shabeellaha Dhexe': ['Jowhar', 'Mahaday', 'Adan Yabaal', 'Balcad'],
    'Banaadir': ['Mogadishu'],
    'Shabeellaha Hoose': [
      'Marka',
      'Baraawe',
      'Afgooye',
      'Kurtunwarey',
      'Qoryooley',
    ],
    'Bay': ['Baidoa', 'Burhakaba', 'Dinsor', 'Bardale'],
    'Bakool': ['Xudur', 'Tayeeglow', 'Rab Dhuure', 'Waajid'],
    'Gedo': ['Garbahaarrey', 'Luuq', 'Beled Hawo', 'Doolow', 'El Wak'],
    'Jubbada Dhexe': ['Bu\'aale', 'Jilib', 'Saakow'],
    'Jubbada Hoose': ['Kismayo', 'Afmadow', 'Badhaadhe', 'Jamaame', 'Dhobley'],
  };

  static List<String> get regionNames => regions.keys.toList();

  static List<String> citiesFor(String? region) {
    if (region == null || region == allSomalia) return const [];
    return regions[region] ?? const [];
  }
}
