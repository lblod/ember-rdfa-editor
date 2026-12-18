import { defineConfig } from 'vite';
import { extensions, classicEmberSupport, ember } from '@embroider/vite';
import { babel } from '@rollup/plugin-babel';
import yaml from '@modyfi/vite-plugin-yaml';

export default defineConfig({
  optimizeDeps: {
    exclude: [
      '@lblod/ember-rdfa-editor',
      '@lblod/say-roadsign-regulation-plugin',
      '@lblod/say-ar-design-plugin',
    ],
  },
  server: {
    proxy: {
      '/ar-designs': {
        target: 'http://vks.vks-ldes.localhost',
        changeOrigin: true,
        headers: {
          'mu-session-id': 'http://mu.semte.ch/tests/ar-design-plugin',
        },
      },
    },
    warmup: {
      clientFiles: [
        // Start bundling some code before any requests are actually made, since we will need this
        './app/routes/application.ts',
        './app/templates/application.gts',
      ],
    },
  },
  plugins: [
    yaml(),
    classicEmberSupport(),
    ember(),
    // extra plugins here
    babel({
      babelHelpers: 'runtime',
      extensions,
    }),
    {
      name: 'watch-node-modules',
      configureServer: (server) => {
        server.watcher.options = {
          ...server.watcher.options,
          ignored: [
            /node_modules\/(?!@lblod\/ember-rdfa-editor).*/,
            '**/.git/**',
          ],
        };
      },
    },
  ],
});
