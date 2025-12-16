class PersonStore {
  PersonStore._();
  static final instance = PersonStore._();

  final List<String> people = [
    'Balaji',
    'Mother',
  ];

  void addPerson(String name) {
    if (!people.contains(name)) {
      people.add(name);
    }
  }
}
