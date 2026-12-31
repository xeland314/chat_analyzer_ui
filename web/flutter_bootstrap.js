{{flutter_js}}
{{flutter_build_config}}

// No serviceWorkerSettings: Flutter's service worker only removes itself now,
// and waiting for it delayed the start of the app by 4 seconds.
_flutter.loader.load();
