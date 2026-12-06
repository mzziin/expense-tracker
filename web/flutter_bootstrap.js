{{flutter_js}}
{{flutter_build_config}}

async function start() {
  // Debug builds use a development server and should stay outside the cache.
  const production = _flutter.buildConfig.builds.some(
    (build) => build.compileTarget === 'dart2js' && build.mainJsPath === 'main.dart.js'
  );
  if (production && 'serviceWorker' in navigator) {
    try {
      await navigator.serviceWorker.register('offline.js');
    } catch (error) {
      console.warn('Offline installation is unavailable.', error);
    }
  }
  await _flutter.loader.load({
    config: {canvasKitBaseUrl: 'canvaskit/', canvasKitVariant: 'full'},
  });
}
start();
