import { module, test } from 'qunit';
import { createArDesignQuery } from '@lblod/say-ar-design-plugin/plugin/query/ar-design-data';
import {
  arDesignsResponse,
  measureDesignsResponses,
} from 'test-app/utils/ar-design-fixtures';
import designQueryFromFixtures from 'test-app/utils/ar-design-query';

module('Unit | utils | ar-design-query', function () {
  test('maps the design service responses onto the importer shapes', async function (assert) {
    const result = await designQueryFromFixtures({ pageNumber: 0, pageSize: 20 });

    assert.strictEqual(result.designs.length, 3);
    const parking = result.designs.find((d) => d.id === 'ao-e9a-parking')!;
    assert.ok(parking);
    assert.strictEqual(parking.name, 'Parkeren toegestaan met onderbord');
    assert.strictEqual(parking.date.toISOString(), '2024-03-14T09:30:00.000Z');
    assert.strictEqual(parking.measureDesigns.length, 1);

    const measure = parking.measureDesigns[0];
    assert.strictEqual(measure.measureConcept.label, 'E9a-GVIId');
    assert.strictEqual(
      measure.measureConcept.templateString.includes('${locatie}'),
      true,
    );

    // Position is not an attribute of the signal: it comes from the measure
    // concept's signal concept list items.
    const [e9a, gviid] = measure.trafficSignals;
    assert.strictEqual(e9a.trafficSignalConcept.code, 'E9a');
    assert.strictEqual(e9a.position, 0);
    assert.strictEqual(gviid.trafficSignalConcept.code, 'GVIId');
    assert.strictEqual(gviid.position, 1);

    // Nested resources are resolved from `included`.
    assert.deepEqual(
      e9a.trafficSignalConcept.categories.map((category) => category.label),
      ['StilstaanParkeerBord'],
    );
    assert.deepEqual(
      gviid.trafficSignalConcept.instructions.map((i) => i.value),
      [
        'het parkeren is voorbehouden tijdens volgende periode: ${tijdsvenster}',
      ],
    );
    assert.deepEqual(gviid.trafficSignalConcept.mainSigns, [
      'http://data.vlaanderen.be/id/concept/Verkeersbordconcept/e9a',
    ]);
    assert.strictEqual(
      measure.variableInstances[0].variable.label,
      'tijdsvenster',
    );
  });

  test('maps variable instances with values', async function (assert) {
    const result = await designQueryFromFixtures({ pageNumber: 0, pageSize: 20 });
    const speed = result.designs.find((d) => d.id === 'ao-c43-speed');
    const instance = speed!.measureDesigns[0].variableInstances[0];
    assert.strictEqual(instance.valueLabel, '50');
    assert.strictEqual(instance.variable.type, 'codelist');
    assert.strictEqual(
      instance.variable.codelist,
      'http://lblod.data.gift/concept-schemes/6621be2e-98c6-4b7c-bc99-bb8b4cca879f',
    );
  });

  test('fetches the requests and resolves usage counts', async function (assert) {
    const requested: string[] = [];
    const designQuery = createArDesignQuery({
      fetch: (url) => {
        requested.push(url);
        const match = url.match(/^\/ar-designs\/([^/]+)\/measure-designs$/);
        const body = match
          ? measureDesignsResponses[match[1] ?? '']
          : arDesignsResponse;
        return Promise.resolve({ json: () => Promise.resolve(body) });
      },
      countDocuments: (_query, type) => (type === 'editor-document' ? 3 : 0),
      usage: {
        documentType: 'editor-document',
        fields: 'uri',
        filter: (design) => ({ 'includes-ar-designs': design.uri }),
      },
    });

    const result = await designQuery({
      pageNumber: 2,
      pageSize: 10,
      sort: 'name',
      nameFilter: 'parkeren',
    });

    assert.strictEqual(
      requested[0],
      '/ar-designs?page%5Bnumber%5D=2&page%5Bsize%5D=10&sort=%3Ano-case%3Aname&filter%5Bname%5D=parkeren',
      'builds the design list request with the service query params',
    );
    assert.ok(
      requested.includes('/ar-designs/ao-c43-speed/measure-designs'),
      'requests the measure designs of each design',
    );
    assert.deepEqual(
      await Promise.all(Object.values(result.inDocs)),
      [3, 3, 3],
    );
  });
});
