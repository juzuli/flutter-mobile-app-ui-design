class Plant {
  final String name;
  final String species;
  final int waterEveryDays;
  final int daysUntilWater;
  final bool isNew;

  const Plant({
    required this.name,
    required this.species,
    required this.waterEveryDays,
    required this.daysUntilWater,
    this.isNew = false,
  });
}

const samplePlants = [
  Plant(name: 'Monstera', species: 'Monstera deliciosa', waterEveryDays: 7, daysUntilWater: 0, isNew: true),
  Plant(name: 'Fiddle Leaf Fig', species: 'Ficus lyrata', waterEveryDays: 10, daysUntilWater: 2),
  Plant(name: 'Snake Plant', species: 'Dracaena trifasciata', waterEveryDays: 14, daysUntilWater: 9, isNew: true),
  Plant(name: 'Pothos', species: 'Epipremnum aureum', waterEveryDays: 7, daysUntilWater: 1),
  Plant(name: 'Calathea', species: 'Goeppertia orbifolia', waterEveryDays: 5, daysUntilWater: 0),
  Plant(name: 'ZZ Plant', species: 'Zamioculcas zamiifolia', waterEveryDays: 21, daysUntilWater: 15),
];

Future<List<Plant>> fetchPlants() async {
  await Future.delayed(const Duration(milliseconds: 300));
  return samplePlants;
}
