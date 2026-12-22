/// Langues de l'interface. Le code correspond à l'enum `langue` de la base.
enum Langue {
  fr,
  wo;

  static Langue depuisCode(String? code) => code == 'wo' ? Langue.wo : Langue.fr;
}
