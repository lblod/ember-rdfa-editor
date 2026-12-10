/**
 * Framework-independent access to the VKS design service, the JSON:API backend
 * that serves AR designs, and the `ArDesignQuery` built on it.
 *
 * Requests go through a `fetch`-style function supplied by the host, which
 * defaults to the global `fetch`. Nothing in this module imports Ember or Warp
 * Drive.
 *
 * The two endpoints behave differently:
 *
 * - `GET /ar-designs` returns the designs themselves and links to their measure
 *   designs; it never embeds related resources.
 * - `GET /ar-designs/:id/measure-designs` embeds everything the importer needs
 *   (measure concepts, signals, signal concepts, categories, instructions,
 *   variables) as flat resources in `included`.
 *
 * The number of documents a design is used in is not part of this service; it
 * is a query against the document store of the host application, so the caller
 * provides that query and its count.
 */

import type ArDesign from '#root/plugin/models/ar-design.ts';
import type Instruction from '#root/plugin/models/instruction.ts';
import type MeasureConcept from '#root/plugin/models/measure-concept.ts';
import type MeasureDesign from '#root/plugin/models/measure-design.ts';
import type RoadSignCategory from '#root/plugin/models/road-sign-category.ts';
import type TrafficSignal from '#root/plugin/models/traffic-signal.ts';
import type TrafficSignalConcept from '#root/plugin/models/traffic-signal-concept.ts';
import type Variable from '#root/plugin/models/variable.ts';
import type VariableInstance from '#root/plugin/models/variable-instance.ts';
import type {
  ArDesignOverviewSortField,
  ArDesignQuery,
  DesignInfo,
  Pagination,
} from '#root/plugin/types.ts';

/** Default URL under which the design collection is mounted. */
export const DEFAULT_AR_DESIGN_BASE_URL = '/ar-designs';

/**
 * The service parses `sort` as `[:direction[:options:]]field` and sorts
 * descending unless the direction is `-`.
 */
const SORT_PARAMS: Record<ArDesignOverviewSortField, string> = {
  name: ':no-case:name',
  '-name': '-:no-case:name',
  date: 'date',
  '-date': '-date',
};

/**
 * Fetches a URL and resolves with a response whose body is the JSON:API
 * document. The global `fetch` satisfies it; wrap it to add headers or to fake
 * responses in tests.
 */
export type ArDesignFetch = (
  url: string,
) => Promise<{ json(): Promise<unknown> }>;

const defaultFetch: ArDesignFetch = (url) => globalThis.fetch(url);

/** Minimal structural subset of a JSON:API resource object. */
export type JsonApiResource = {
  id: string;
  type: string;
  attributes?: Record<string, unknown>;
  relationships?: Record<string, unknown>;
};

/** Minimal structural subset of a JSON:API document. */
export type JsonApiDocument = {
  data?: JsonApiResource | JsonApiResource[];
  included?: JsonApiResource[];
};

function withQuery(url: string, params: Record<string, string | undefined>) {
  const query = Object.entries(params)
    .filter((entry): entry is [string, string] => entry[1] !== undefined)
    .map(
      ([key, value]) =>
        `${encodeURIComponent(key)}=${encodeURIComponent(value)}`,
    )
    .join('&');
  return query ? `${url}?${query}` : url;
}

/**
 * Build the request for a page of designs.
 *
 * `page` is always sent because the service only returns pagination links and
 * `meta.count` when it is.
 */
export function arDesignsRequest(
  pagination: Pagination,
  baseUrl = DEFAULT_AR_DESIGN_BASE_URL,
): string {
  return withQuery(baseUrl, {
    'page[number]': String(pagination.pageNumber),
    'page[size]': String(pagination.pageSize),
    sort: pagination.sort ? SORT_PARAMS[pagination.sort] : undefined,
    'filter[name]': pagination.nameFilter || undefined,
  });
}

/** Build the request URL for all measure designs (and their context) of a design. */
export function arMeasureDesignsRequest(
  design: Pick<ArDesign, 'id'>,
  baseUrl = DEFAULT_AR_DESIGN_BASE_URL,
): string {
  return `${baseUrl}/${encodeURIComponent(design.id ?? '')}/measure-designs`;
}

function ensureArray<T>(value: T | T[] | undefined): T[] {
  if (value === undefined) return [];
  return Array.isArray(value) ? value : [value];
}

function resourceKey(resource: Pick<JsonApiResource, 'type' | 'id'>) {
  return `${resource.type}:${resource.id}`;
}

function getJsonResourceAttributes(resource: JsonApiResource) {
  return resource.attributes ?? {};
}

function getAttribute<T>(resource: JsonApiResource, key: string): T {
  return getJsonResourceAttributes(resource)[key] as T;
}

type RelationshipTarget = { type: string; id: string };

type Relationship = {
  data?: RelationshipTarget | RelationshipTarget[] | null;
};

function getRelationship(
  resource: JsonApiResource,
  name: string,
): Relationship | undefined {
  return resource.relationships?.[name] as Relationship | undefined;
}

function getRelatedHasOne(
  resource: JsonApiResource,
  name: string,
): RelationshipTarget | undefined {
  return ensureArray(getRelationship(resource, name)?.data ?? undefined).at(0);
}

function getRelatedHasMany(
  resource: JsonApiResource,
  name: string,
): RelationshipTarget[] {
  return ensureArray(getRelationship(resource, name)?.data ?? undefined);
}

/**
 * Maps the resources of a JSON:API document onto the shapes the importer
 * expects. Related resources are looked up in `included`; the result is made of
 * plain objects and arrays so it does not depend on Ember Data or Warp Drive.
 */
class JsonApiMapper {
  private readonly index: Map<string, JsonApiResource>;

  constructor(document: JsonApiDocument) {
    this.index = new Map(
      (document.included ?? []).map((resource) => [
        resourceKey(resource),
        resource,
      ]),
    );
  }

  private lookupOne(target: RelationshipTarget | undefined) {
    return target ? this.index.get(resourceKey(target)) : undefined;
  }

  private lookupMany(targets: RelationshipTarget[]) {
    return targets.flatMap(
      (target) => this.index.get(resourceKey(target)) ?? [],
    );
  }

  mapMeasureConcept(resource: JsonApiResource): MeasureConcept {
    return {
      id: resource.id,
      uri: getAttribute<string>(resource, 'uri'),
      label: getAttribute<string>(resource, 'label'),
      templateString: getAttribute<string>(resource, 'template-string'),
      rawTemplateString: getAttribute<string>(resource, 'raw-template-string'),
    };
  }

  mapInstruction(resource: JsonApiResource): Instruction {
    return {
      id: resource.id,
      uri: getAttribute<string>(resource, 'uri'),
      value: getAttribute<string>(resource, 'value'),
      preview: getAttribute<string>(resource, 'preview'),
    };
  }

  mapRoadSignCategory(resource: JsonApiResource): RoadSignCategory {
    return {
      id: resource.id,
      uri: getAttribute<string>(resource, 'uri'),
      label: getAttribute<string>(resource, 'label'),
    };
  }

  mapVariable(resource: JsonApiResource): Variable {
    return {
      id: resource.id,
      // The variable registry sends free-form type strings; an unknown type
      // must not take down the overview.
      type: getAttribute<string>(resource, 'type') as Variable['type'],
      label: getAttribute<string>(resource, 'label'),
      uri: getAttribute<string>(resource, 'uri'),
      source: getAttribute<string>(resource, 'source'),
      codelist: getJsonResourceAttributes(resource)['codelist'] as
        | string
        | undefined,
    };
  }

  mapVariableInstance(resource: JsonApiResource): VariableInstance {
    const variable = this.lookupOne(getRelatedHasOne(resource, 'variable'));
    if (!variable) {
      throw new Error(
        `Variable instance ${resource.id} has no resolvable variable`,
      );
    }
    return {
      id: resource.id,
      uri: getAttribute<string>(resource, 'uri'),
      value: getJsonResourceAttributes(resource)['value'] as string | undefined,
      valueLabel: getJsonResourceAttributes(resource)['value-label'] as
        | string
        | undefined,
      variable: this.mapVariable(variable),
    };
  }

  mapTrafficSignalConcept(resource: JsonApiResource): TrafficSignalConcept {
    return {
      id: resource.id,
      uri: getAttribute<string>(resource, 'uri'),
      code: getAttribute<string>(resource, 'code'),
      meaning: getAttribute<string>(resource, 'meaning'),
      regulatoryNotation: getJsonResourceAttributes(resource)[
        'regulatory-notation'
      ] as string | undefined,
      image: getAttribute<string>(resource, 'image') ?? '',
      type: getAttribute<string>(resource, 'type'),
      categories: this.lookupMany(getRelatedHasMany(resource, 'categories')).map(
        (category) => this.mapRoadSignCategory(category),
      ),
      instructions: this.lookupMany(getRelatedHasMany(resource, 'instructions')).map(
        (instruction) => this.mapInstruction(instruction),
      ),
      mainSigns:
        (getJsonResourceAttributes(resource)['main-signs'] as string[]) ?? [],
    };
  }

  mapTrafficSignal(
    resource: JsonApiResource,
    positions: Map<string, number>,
  ): TrafficSignal {
    const concept = this.lookupOne(
      getRelatedHasOne(resource, 'traffic-signal-concept'),
    );
    if (!concept) {
      throw new Error(
        `Traffic signal ${resource.id} has no resolvable traffic signal concept`,
      );
    }
    const conceptUri = getAttribute<string>(concept, 'uri');
    return {
      id: resource.id,
      uri: getAttribute<string>(resource, 'uri'),
      designStatus: getJsonResourceAttributes(resource)['design-status'] as
        | string
        | undefined,
      // The service does not put a position on signals: their order is the
      // order of the measure concept's signal concept list items.
      position: positions.get(conceptUri) ?? positions.size,
      trafficSignalConcept: this.mapTrafficSignalConcept(concept),
    };
  }

  mapMeasureDesign(resource: JsonApiResource): MeasureDesign {
    const concept = this.lookupOne(getRelatedHasOne(resource, 'measure-concept'));
    if (!concept) {
      throw new Error(
        `Measure design ${resource.id} has no resolvable measure concept`,
      );
    }
    const positions = new Map<string, number>();
    for (const listItem of this.lookupMany(
      getRelatedHasMany(concept, 'signal-concept-list-items'),
    )) {
      const signalConcept = this.lookupOne(
        getRelatedHasOne(listItem, 'traffic-signal-concept'),
      );
      if (!signalConcept) continue;
      const uri = getAttribute<string>(signalConcept, 'uri');
      if (!positions.has(uri)) {
        positions.set(uri, getAttribute<number>(listItem, 'position'));
      }
    }
    return {
      id: resource.id,
      uri: getAttribute<string>(resource, 'uri'),
      trafficSignals: this.lookupMany(
        getRelatedHasMany(resource, 'traffic-signals'),
      ).map((signal) => this.mapTrafficSignal(signal, positions)),
      measureConcept: this.mapMeasureConcept(concept),
      unusedSignalConcepts: this.lookupMany(
        getRelatedHasMany(resource, 'unused-signal-concepts'),
      ).map((signalConcept) => this.mapTrafficSignalConcept(signalConcept)),
      unIncludedSignalConcepts: this.lookupMany(
        getRelatedHasMany(resource, 'un-included-signal-concepts'),
      ).map((signalConcept) => this.mapTrafficSignalConcept(signalConcept)),
      variableInstances: this.lookupMany(
        getRelatedHasMany(resource, 'variable-instances'),
      ).map((variableInstance) => this.mapVariableInstance(variableInstance)),
    };
  }
}

/** Map a `GET /ar-designs` document to the designs it lists. */
export function mapJsonToARDesigns(document: JsonApiDocument): ArDesign[] {
  return ensureArray(document.data).map((resource) => ({
    id: resource.id,
    uri: getAttribute<string>(resource, 'uri'),
    name: getAttribute<string>(resource, 'name'),
    date: new Date(getAttribute<string>(resource, 'date')),
    // Resolved separately, from the measure-designs endpoint
    measureDesigns: [],
  }));
}

/**
 * Map a `GET /ar-designs/:id/measure-designs` document to the measure designs
 * of a single design.
 */
export function mapJsonToMeasureDesigns(
  document: JsonApiDocument,
): MeasureDesign[] {
  const mapper = new JsonApiMapper(document);
  return ensureArray(document.data).map((resource) =>
    mapper.mapMeasureDesign(resource),
  );
}

/** Description of the query that counts the documents using a design. */
export interface ArDesignUsageQuery {
  /** Model name of a document in the host application. */
  documentType: string;
  /** Attributes to select, usually just enough to identify the document. */
  fields?: string | string[];
  /** Filters selecting the documents that use the design. */
  filter?: (design: ArDesign) => Record<string, unknown>;
}

export interface ArDesignQueryOptions {
  /**
   * Fetches a URL and resolves with a response carrying the JSON:API document.
   * Defaults to the global `fetch`; wrap it to add headers or to fake responses
   * in tests.
   */
  fetch?: ArDesignFetch;
  /** Executes a document query and returns the number of matching documents. */
  countDocuments: (
    query: Record<string, unknown>,
    type: string,
  ) => number | Promise<number>;
  /** Base URL of the design service, defaults to `/ar-designs`. */
  baseUrl?: string;
  /** Query determining in how many documents a design is used. */
  usage: ArDesignUsageQuery;
}

interface DocumentUsageRequest {
  type: string;
  query: Record<string, unknown>;
}

/**
 * Create an `ArDesignQuery` that fetches the service documents.
 *
 * ```ts
 * const designQuery = createArDesignQuery({
 *   countDocuments: async (query, type) =>
 *     (await store.query(type, query)).length,
 *   usage: {
 *     documentType: 'editor-document',
 *     fields: 'uri',
 *     filter: (design) => ({
 *       'includes-ar-designs': design.uri,
 *       'document-container': { 'current-version': { 'includes-ar-designs': design.uri } },
 *     }),
 *   },
 * });
 * ```
 */
export function createArDesignQuery({
  fetch: requestDocument = defaultFetch,
  countDocuments,
  baseUrl = DEFAULT_AR_DESIGN_BASE_URL,
  usage,
}: ArDesignQueryOptions): ArDesignQuery {
  const fetchDocument = async (url: string): Promise<JsonApiDocument> => {
    const response = await requestDocument(url);
    return (await response.json()) as JsonApiDocument;
  };
  const usageRequest = (design: ArDesign): DocumentUsageRequest => ({
    type: usage.documentType,
    query: {
      filter: usage.filter?.(design) ?? {},
      ...(usage.fields && { fields: { [usage.documentType]: usage.fields } }),
    },
  });
  return async (pagination: Pagination) => {
    const designs = mapJsonToARDesigns(
      await fetchDocument(arDesignsRequest(pagination, baseUrl)),
    );
    const inDocs: Record<string, Promise<number>> = {};
    await Promise.all(
      designs.map(async (design) => {
        const { type, query } = usageRequest(design);
        inDocs[design.id ?? ''] = Promise.resolve(countDocuments(query, type));
        design.measureDesigns = mapJsonToMeasureDesigns(
          await fetchDocument(arMeasureDesignsRequest(design, baseUrl)),
        );
      }),
    );
    return {
      designs,
      inDocs,
    } satisfies DesignInfo;
  };
}
