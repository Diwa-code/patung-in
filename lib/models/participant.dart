class Participant {
  const Participant(
    this.name, {
    this.host = false,
    this.description = 'Anggota',
  });

  final String name;
  final bool host;
  final String description;
}
