enum ServerViewTab {
  console,
  stats,
  files,
  settings;

  String get label {
    return switch (this) {
      ServerViewTab.console => 'Console',
      ServerViewTab.stats => 'Stats',
      ServerViewTab.files => 'Files',
      ServerViewTab.settings => 'Settings',
    };
  }

  String get sectionTitle {
    return switch (this) {
      ServerViewTab.console => 'Console',
      ServerViewTab.stats => 'Stats',
      ServerViewTab.files => 'Files',
      ServerViewTab.settings => 'Settings',
    };
  }
}

enum ServerPowerSignal {
  start('start'),
  stop('stop'),
  restart('restart'),
  kill('kill');

  const ServerPowerSignal(this.value);

  final String value;
}
