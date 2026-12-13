/// Abstract seam for the launcher icon, which follows the accent.
abstract class AppIconSwitcher {
  /// Makes the icon named [icon] the launcher icon: a preset's name
  /// ("mango"), "wallpaper", or "hue" and a hue step ("hue240"). The switch
  /// may wait until the app goes to the background.
  Future<void> use(String icon);
}
