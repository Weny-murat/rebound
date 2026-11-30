# Retired desktop components

The product entry point is now the web workshop in `lib/main.dart` and `web/`.
These Windows runner files, folder-transfer components and former desktop UI tests
are preserved for reference instead of being deleted. They are excluded from the
active analyzer/test workflow and are not a separately maintained runnable client.
Use Git history for the complete previous desktop application.

No production web code imports these files. The web app never installs files into
a WoW directory. Users explicitly download the addon and paste an import string.
