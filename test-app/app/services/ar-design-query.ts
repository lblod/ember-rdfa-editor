import Service from '@ember/service';
import config from 'test-app/config/environment';
import { createArDesignQuery } from '@lblod/say-ar-design-plugin/plugin/query/ar-design-data';
import type { ArDesignQuery } from '@lblod/say-ar-design-plugin/plugin/types';

/**
 * Runs the AR design queries of the `lblod-plugins` demo against the VKS
 * design service, through the global `fetch` (and the Vite proxy that adds the
 * session header in development).
 *
 * The usage column needs the host's document store, which the demo does not
 * have, so every design reports zero documents.
 */
export default class ArDesignQueryService extends Service {
  readonly query: ArDesignQuery = createArDesignQuery({
    countDocuments: () => 0,
    baseUrl: config.arDesignBaseUrl,
    usage: { documentType: 'editor-document' },
  });
}
