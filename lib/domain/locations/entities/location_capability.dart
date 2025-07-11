enum LocationCapability {
  slide('Slide'),
  swing('Swing'),
  sandbox('Sandbox');

  const LocationCapability(this.displayName);

  final String displayName;
}

enum LocationSize {
  small('Small'),
  medium('Medium'),
  large('Large');

  const LocationSize(this.displayName);

  final String displayName;
} 