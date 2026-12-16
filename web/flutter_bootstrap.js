{{flutter_js}}
{{flutter_build_config}}

_flutter.loader.load({
  config: {
    // Load Flutter's renderer from the app bundle instead of the external CDN.
    canvasKitBaseUrl: "canvaskit/",
  },
  serviceWorkerSettings: {
    serviceWorkerVersion: "{{flutter_service_worker_version}}",
  },
});
