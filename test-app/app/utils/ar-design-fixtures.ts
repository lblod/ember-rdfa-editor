/**
 * Static JSON:API responses of the VKS design service, mirroring the shapes
 * documented in `vks-design-service` (`lib/controllers/ar-designs.ts` and
 * `lib/schemas/measure-design.ts`), reduced to a few resources.
 *
 * Served by `ar-design-query.ts`, so the dummy app and its unit tests exercise
 * the plugin's store-backed query without a backend.
 */

const AR_DESIGN_NAME =
  'https://data.vlaanderen.be/ns/mobiliteit#aanvullendreglementontwerp';

export const arDesignsResponse = {
  data: [
    {
      type: 'ar-designs',
      id: 'ao-e9a-parking',
      attributes: {
        uri: `${AR_DESIGN_NAME}/ao-e9a-parking`,
        name: 'Parkeren toegestaan met onderbord',
        date: '2024-03-14T09:30:00.000Z',
      },
      relationships: {
        'measure-designs': {
          links: { related: '/ar-designs/ao-e9a-parking/measure-designs' },
        },
      },
    },
    {
      type: 'ar-designs',
      id: 'ao-c43-speed',
      attributes: {
        uri: `${AR_DESIGN_NAME}/ao-c43-speed`,
        name: 'Snelheidsbeperking 50',
        date: '2024-01-08T16:00:00.000Z',
      },
      relationships: {
        'measure-designs': {
          links: { related: '/ar-designs/ao-c43-speed/measure-designs' },
        },
      },
    },
    {
      type: 'ar-designs',
      id: 'ao-traffic-lights',
      attributes: {
        uri: `${AR_DESIGN_NAME}/ao-traffic-lights`,
        name: 'Verkeerslichten aan kruispunt',
        date: '2023-11-22T11:15:00.000Z',
      },
      relationships: {
        'measure-designs': {
          links: { related: '/ar-designs/ao-traffic-lights/measure-designs' },
        },
      },
    },
  ],
  meta: { count: 3 },
  links: {
    first: '/ar-designs?page[number]=0&page[size]=20',
    prev: null,
    next: null,
    last: '/ar-designs?page[number]=0&page[size]=20',
  },
};

const e9aConcept = {
  type: 'traffic-signal-concepts',
  id: 'e9a',
  attributes: {
    uri: 'http://data.vlaanderen.be/id/concept/Verkeersbordconcept/e9a',
    code: 'E9a',
    meaning: 'Parkeren toegestaan.',
    'regulatory-notation': 'E9a',
    image:
      'https://dev.roadsigns.lblod.info/files/5c98fafe-4f1e-421a-bf77-0e8570ff3ab2/download',
    type: 'https://data.vlaanderen.be/ns/mobiliteit#Verkeersbordconcept',
    'main-signs': [],
  },
  relationships: {
    categories: { data: [{ type: 'road-sign-category', id: 'stilstaan' }] },
    instructions: { data: [{ type: 'instruction', id: 'e9a-1' }] },
  },
};

const gviidConcept = {
  type: 'traffic-signal-concepts',
  id: 'gviid',
  attributes: {
    uri: 'http://data.vlaanderen.be/id/concept/Verkeersbordconcept/gviid',
    code: 'GVIId',
    meaning: 'Beperkt de maatregel tot bepaalde categorieën van voertuigen.',
    image:
      'https://dev.roadsigns.lblod.info/files/fa6b6163-5ad6-4e50-87e9-bbbdebbbedb5/download',
    type: 'https://data.vlaanderen.be/ns/mobiliteit#Verkeersbordconcept',
    'main-signs': [
      'http://data.vlaanderen.be/id/concept/Verkeersbordconcept/e9a',
    ],
  },
  relationships: {
    categories: { data: [{ type: 'road-sign-category', id: 'onderbord' }] },
    instructions: { data: [{ type: 'instruction', id: 'gviid-1' }] },
  },
};

const parkingMeasureDesignsResponse = {
  data: [
    {
      type: 'measure-designs',
      id: 'md-e9a-gviid',
      attributes: {
        uri: 'https://data.vlaanderen.be/ns/mobiliteit#maatregelontwerp/md-e9a-gviid',
      },
      relationships: {
        'measure-concept': {
          data: { type: 'measure-concepts', id: 'mc-e9a-gviid' },
        },
        'traffic-signals': {
          data: [
            { type: 'traffic-signals', id: 'ts-e9a' },
            { type: 'traffic-signals', id: 'ts-gviid' },
          ],
        },
        'unused-signal-concepts': { data: [] },
        'un-included-signal-concepts': { data: [] },
        'variable-instances': {
          data: [{ type: 'variable-instances', id: 'vi-timeslot' }],
        },
      },
    },
  ],
  included: [
    {
      type: 'measure-concepts',
      id: 'mc-e9a-gviid',
      attributes: {
        uri: 'http://data.lblod.info/traffic-measure-concepts/mc-e9a-gviid',
        label: 'E9a-GVIId',
        'template-string':
          '${locatie} het parkeren is toegestaan; de plaats is voorbehouden tijdens volgende periode: ${tijdsvenster}',
        'raw-template-string': '${locatie} ${E9a}; ${GVIId}.',
      },
      relationships: {
        variables: { data: [{ type: 'variables', id: 'timeslot' }] },
        'signal-concept-list-items': {
          data: [
            { type: 'traffic-signal-list-items', id: 'lsli-e9a' },
            { type: 'traffic-signal-list-items', id: 'lsli-gviid' },
          ],
        },
      },
    },
    {
      type: 'traffic-signal-list-items',
      id: 'lsli-e9a',
      attributes: {
        uri: 'http://data.lblod.info/traffic-signal-list-items/lsli-e9a',
        position: 0,
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'e9a' },
        },
      },
    },
    {
      type: 'traffic-signal-list-items',
      id: 'lsli-gviid',
      attributes: {
        uri: 'http://data.lblod.info/traffic-signal-list-items/lsli-gviid',
        position: 1,
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'gviid' },
        },
      },
    },
    {
      type: 'traffic-signals',
      id: 'ts-e9a',
      attributes: {
        uri: 'https://data.vlaanderen.be/ns/mobiliteit#ontwerpverkeersteken/ts-e9a',
        'design-status':
          'https://data.vlaanderen.be/id/concept/Verkeerstekenontwerpstatus/467e89ae-0cfc-4a91-b29f-82c3cfc2bc6a',
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'e9a' },
        },
      },
    },
    {
      type: 'traffic-signals',
      id: 'ts-gviid',
      attributes: {
        uri: 'https://data.vlaanderen.be/ns/mobiliteit#ontwerpverkeersteken/ts-gviid',
        'design-status':
          'https://data.vlaanderen.be/id/concept/Verkeerstekenontwerpstatus/467e89ae-0cfc-4a91-b29f-82c3cfc2bc6a',
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'gviid' },
        },
      },
    },
    e9aConcept,
    gviidConcept,
    {
      type: 'road-sign-category',
      id: 'stilstaan',
      attributes: {
        uri: 'http://data.vlaanderen.be/id/concept/Verkeersbordcategorie/29ea3335e357e414d07229242607b352941c0c21e78760600cc0f5270f18c38b',
        label: 'StilstaanParkeerBord',
      },
    },
    {
      type: 'road-sign-category',
      id: 'onderbord',
      attributes: {
        uri: 'http://data.vlaanderen.be/id/concept/Verkeersbordcategorie/991b04b477b77bc7cf1414fb5d255cc4435dd9c1681e8de66f770710c1c83ad0',
        label: 'Onderbord',
      },
    },
    {
      type: 'instruction',
      id: 'e9a-1',
      attributes: {
        uri: 'http://data.lblod.info/templates/e9a-1',
        value: 'het parkeren is toegestaan',
        preview: 'het parkeren is toegestaan',
      },
    },
    {
      type: 'instruction',
      id: 'gviid-1',
      attributes: {
        uri: 'http://data.lblod.info/templates/gviid-1',
        value:
          'het parkeren is voorbehouden tijdens volgende periode: ${tijdsvenster}',
        preview:
          'het parkeren is voorbehouden tijdens volgende periode: ${tijdsvenster}',
      },
    },
    {
      type: 'variable-instances',
      id: 'vi-timeslot',
      attributes: {
        uri: 'http://data.lblod.info/variable-instances/vi-timeslot',
      },
      relationships: {
        variable: { data: { type: 'variables', id: 'timeslot' } },
      },
    },
    {
      type: 'variables',
      id: 'timeslot',
      attributes: {
        uri: 'http://data.lblod.info/mappings/tijdsvenster',
        label: 'tijdsvenster',
        type: 'text',
        source: 'https://dev.roadsigns.lblod.info/sparql',
      },
    },
  ],
};

const speedMeasureDesignsResponse = {
  data: [
    {
      type: 'measure-designs',
      id: 'md-c43',
      attributes: {
        uri: 'https://data.vlaanderen.be/ns/mobiliteit#maatregelontwerp/md-c43',
      },
      relationships: {
        'measure-concept': {
          data: { type: 'measure-concepts', id: 'mc-c43' },
        },
        'traffic-signals': {
          data: [{ type: 'traffic-signals', id: 'ts-c43' }],
        },
        'unused-signal-concepts': { data: [] },
        'un-included-signal-concepts': { data: [] },
        'variable-instances': {
          data: [{ type: 'variable-instances', id: 'vi-speed' }],
        },
      },
    },
  ],
  included: [
    {
      type: 'measure-concepts',
      id: 'mc-c43',
      attributes: {
        uri: 'http://data.lblod.info/traffic-measure-concepts/mc-c43',
        label: 'C43',
        'template-string':
          '${locatie} het is verboden voor bestuurders sneller te rijden dan ${snelheidsbeperking} km per uur',
        'raw-template-string': '${locatie} ${C43}.',
      },
      relationships: {
        variables: { data: [{ type: 'variables', id: 'speed' }] },
        'signal-concept-list-items': {
          data: [{ type: 'traffic-signal-list-items', id: 'lsli-c43' }],
        },
      },
    },
    {
      type: 'traffic-signal-list-items',
      id: 'lsli-c43',
      attributes: {
        uri: 'http://data.lblod.info/traffic-signal-list-items/lsli-c43',
        position: 0,
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'c43' },
        },
      },
    },
    {
      type: 'traffic-signals',
      id: 'ts-c43',
      attributes: {
        uri: 'https://data.vlaanderen.be/ns/mobiliteit#ontwerpverkeersteken/ts-c43',
        'design-status':
          'https://data.vlaanderen.be/id/concept/Verkeerstekenontwerpstatus/467e89ae-0cfc-4a91-b29f-82c3cfc2bc6a',
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'c43' },
        },
      },
    },
    {
      type: 'traffic-signal-concepts',
      id: 'c43',
      attributes: {
        uri: 'http://data.vlaanderen.be/id/concept/Verkeersbordconcept/c43',
        code: 'C43',
        meaning:
          'Vanaf het verkeersbord tot en met het volgend kruispunt, verbod te rijden met een grotere snelheid dan deze die is aangeduid.',
        image:
          'https://dev.roadsigns.lblod.info/files/11b805f0-e03e-4e5b-8076-fd53ee2a585a/download',
        type: 'https://data.vlaanderen.be/ns/mobiliteit#Verkeersbordconcept',
        'main-signs': [],
      },
      relationships: {
        categories: { data: [{ type: 'road-sign-category', id: 'verbod' }] },
        instructions: { data: [{ type: 'instruction', id: 'c43-1' }] },
      },
    },
    {
      type: 'road-sign-category',
      id: 'verbod',
      attributes: {
        uri: 'http://data.vlaanderen.be/id/concept/Verkeersbordcategorie/955a9adc73d076a2a424754cd540b73da8d15fb002ab6c9f115d080edddb57e8',
        label: 'Verbodsbord',
      },
    },
    {
      type: 'instruction',
      id: 'c43-1',
      attributes: {
        uri: 'http://data.lblod.info/templates/c43-1',
        value:
          'het is verboden voor bestuurders sneller te rijden dan ${snelheidsbeperking} km per uur',
        preview:
          'het is verboden voor bestuurders sneller te rijden dan ${snelheidsbeperking} km per uur',
      },
    },
    {
      type: 'variable-instances',
      id: 'vi-speed',
      attributes: {
        uri: 'http://data.lblod.info/variable-instances/vi-speed',
        value: 'http://lblod.data.gift/concepts/50',
        'value-label': '50',
      },
      relationships: {
        variable: { data: { type: 'variables', id: 'speed' } },
      },
    },
    {
      type: 'variables',
      id: 'speed',
      attributes: {
        uri: 'http://data.lblod.info/mappings/snelheidsbeperking',
        label: 'snelheidsbeperking',
        type: 'codelist',
        source: 'https://dev.roadsigns.lblod.info/sparql',
        codelist:
          'http://lblod.data.gift/concept-schemes/6621be2e-98c6-4b7c-bc99-bb8b4cca879f',
      },
    },
  ],
};

const trafficLightsMeasureDesignsResponse = {
  data: [
    {
      type: 'measure-designs',
      id: 'md-vl61',
      attributes: {
        uri: 'https://data.vlaanderen.be/ns/mobiliteit#maatregelontwerp/md-vl61',
      },
      relationships: {
        'measure-concept': {
          data: { type: 'measure-concepts', id: 'mc-vl61' },
        },
        'traffic-signals': {
          data: [{ type: 'traffic-signals', id: 'ts-vl61' }],
        },
        'unused-signal-concepts': { data: [] },
        'un-included-signal-concepts': { data: [] },
        'variable-instances': { data: [] },
      },
    },
  ],
  included: [
    {
      type: 'measure-concepts',
      id: 'mc-vl61',
      attributes: {
        uri: 'http://data.lblod.info/traffic-measure-concepts/mc-vl61',
        label: 'VL61.1',
        'template-string':
          '${locatie} de bestuurders moeten de lichten van de driekleurige verkeerslichten naleven',
        'raw-template-string': '${locatie} ${VL61.1}.',
      },
      relationships: {
        variables: { data: [] },
        'signal-concept-list-items': {
          data: [{ type: 'traffic-signal-list-items', id: 'lsli-vl61' }],
        },
      },
    },
    {
      type: 'traffic-signal-list-items',
      id: 'lsli-vl61',
      attributes: {
        uri: 'http://data.lblod.info/traffic-signal-list-items/lsli-vl61',
        position: 0,
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'vl61' },
        },
      },
    },
    {
      type: 'traffic-signals',
      id: 'ts-vl61',
      attributes: {
        uri: 'https://data.vlaanderen.be/ns/mobiliteit#ontwerpverkeersteken/ts-vl61',
      },
      relationships: {
        'traffic-signal-concept': {
          data: { type: 'traffic-signal-concepts', id: 'vl61' },
        },
      },
    },
    {
      type: 'traffic-signal-concepts',
      id: 'vl61',
      attributes: {
        uri: 'http://data.vlaanderen.be/id/concept/Verkeerslichtconcept/vl61',
        code: 'VL61.1',
        meaning: 'Driekleurige verkeerslichten.',
        image:
          'https://dev.roadsigns.lblod.info/files/5e7e411d-84eb-4e7f-8e47-bc85b037eca7/download',
        type: 'https://data.vlaanderen.be/ns/mobiliteit#Verkeerslichtconcept',
        'main-signs': [],
      },
      relationships: {
        categories: { data: [] },
        instructions: { data: [{ type: 'instruction', id: 'vl61-1' }] },
      },
    },
    {
      type: 'instruction',
      id: 'vl61-1',
      attributes: {
        uri: 'http://data.lblod.info/templates/vl61-1',
        value:
          'de bestuurders moeten de lichten van de driekleurige verkeerslichten naleven',
        preview:
          'de bestuurders moeten de lichten van de driekleurige verkeerslichten naleven',
      },
    },
  ],
};

export const measureDesignsResponses: Record<string, unknown> = {
  'ao-e9a-parking': parkingMeasureDesignsResponse,
  'ao-c43-speed': speedMeasureDesignsResponse,
  'ao-traffic-lights': trafficLightsMeasureDesignsResponse,
};
