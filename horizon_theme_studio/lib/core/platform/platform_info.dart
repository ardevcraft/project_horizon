import 'dart:io';

/// Desktop builds get drag-and-drop and save dialogs that return a path.
bool get isDesktop => Platform.isMacOS || Platform.isWindows || Platform.isLinux;
