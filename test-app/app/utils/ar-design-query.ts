import { createArDesignQuery } from '@lblod/say-ar-design-plugin/plugin/query/ar-design-data';
import {
  arDesignsResponse,
  measureDesignsResponses,
} from 'test-app/utils/ar-design-fixtures';

/**
 * `ArDesignQuery` for the unit tests, answering the plugin's requests from the
 * fixtures in `ar-design-fixtures.ts` so the mapper is exercised without a
 * backend. The demo app itself uses the global `fetch`
 * (`test-app/services/ar-design-query.ts`).
 */
function fetchFromFixtures(url: string) {
  const { pathname } = new URL(url, 'http://localhost');
  const measureDesignsMatch = pathname.match(
    /^\/ar-designs\/([^/]+)\/measure-designs$/,
  );
  if (measureDesignsMatch) {
    const body =
      measureDesignsResponses[decodeURIComponent(measureDesignsMatch[1] ?? '')];
    return body === undefined
      ? Promise.reject(new Error(`No fixture for ${url}`))
      : Promise.resolve({ json: () => Promise.resolve(body) });
  }
  // The fixtures hold every design, whatever the pagination asks for.
  return Promise.resolve({ json: () => Promise.resolve(arDesignsResponse) });
}

const designQueryFromFixtures = createArDesignQuery({
  fetch: fetchFromFixtures,
  countDocuments: () => 0,
  usage: { documentType: 'editor-document' },
});

export default designQueryFromFixtures;
