enum ProfileType {
  jovem,
  responsavel;

  static ProfileType fromName(String value) {
    return ProfileType.values.firstWhere(
      (item) => item.name == value,
      orElse: () => ProfileType.jovem,
    );
  }
}
