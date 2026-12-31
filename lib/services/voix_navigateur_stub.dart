/// Android, Windows… : la voix passe par le paquet `flutter_tts`.
class VoixNavigateur {
  static bool get disponible => false;
  static void parler(String texte, double vitesse, void Function() fini, void Function(String) erreur) {}
  static void arreter() {}
}
