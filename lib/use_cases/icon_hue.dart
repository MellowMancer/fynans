/// The launcher has one icon per [iconHueStep] degrees of hue.
const int iconHueStep = 15;

/// The launcher icon hue for a custom [hue]: the nearest step, in 0..345.
int iconHueFor(double hue) =>
    ((hue / iconHueStep).round() * iconHueStep) % 360;
