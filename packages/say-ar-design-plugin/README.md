# @lblod/say-ar-design-plugin

[![Build Status](https://build.redpencil.io/api/badges/402/status.svg)](https://build.redpencil.io/repos/402)

A plugin for [say-editor](https://say-editor.com) RDFa aware text editor, which enables insertion of annotated "Aanvullend Reglementen" designs into Flemish municipality documents.

This documentation is incomplete, please use the [lblod-plugins page of the test-app](test-app/app/templates/lblod-plugins.gts) to see an example of integrating this plugin into an installation of say-editor.

### ArDesignQuery function

It is necessary to pass a function to the @designQuery argument of the SidebarWidget component to fetch AR design information.
This has the following signature:

```ts
type ArDesignQuery = (pagination: Pagination) => Promise<DesignInfo>;

type Pagination = {
  pageNumber: number;
  pageSize: number;
  sort?: "name" | "-name" | "date" | "-date";
  nameFilter?: string;
};

type DesignInfo = {
  /** the designs themselves */
  designs: ArDesign[];
  /**
   * for each design, a promise resolving to the number of documents this design is used in
   * (indexed by id)
   */
  usageMap: Record<string, Promise<number>>;
  /** Total number of designs across all pages. */
  totalCount: number;
  /** Links of the current page, derived from `totalCount` and the pagination. */
  pagination: PaginationLinks;
};

type PageLink = { number: number };
type PaginationLinks = {
  first: PageLink;
  last: PageLink;
  prev: PageLink | null;
  next: PageLink | null;
};

interface ArDesign {
  id: string | null;
  uri: string;
  name: string;
  date: Date;

  /**
   * Fetches the measure designs of this design. The list query does not load
   * them: they are requested on demand, once, and the result is cached.
   */
  measureDesigns: () => Promise<MeasureDesign[]>;
}
interface MeasureDesign {
  id: string | null;
  uri: string;

  trafficSignals: TrafficSignal[];

  measureConcept: MeasureConcept;

  unusedSignalConcepts: TrafficSignalConcept[];

  unIncludedSignalConcepts: TrafficSignalConcept[];

  variableInstances: VariableInstance[];
}
interface TrafficSignal {
  id: string | null;
  uri: string;
  designStatus?: string;
  position: number;

  trafficSignalConcept: TrafficSignalConcept;
}
interface TrafficSignalConcept {
  id: string | null;
  uri: string;
  code: string;
  regulatoryNotation?: string;
  type: string;

  categories: RoadSignCategory[];
  instructions: Instruction[];
  mainSigns: string[];
}
interface RoadSignCategory {
  id: string | null;
  uri: string;
  label: string;
}
interface Instruction {
  id: string | null;
  uri: string;
  value: string;
  preview: string;
}
interface MeasureConcept {
  id: string | null;
  uri: string;
  label: string;
  templateString: string;
  rawTemplateString: string;
}
interface VariableInstance {
  id: string | null;
  uri: string;
  value?: string;
  valueLabel?: string;

  variable: Variable;
}
export default interface Variable {
  id: string | null;
  type:
    | "text"
    | "number"
    | "date"
    | "codelist"
    | "location"
    | (string & Record<never, never>);

  label: string;
  uri: string;
  source: string;
  codelist?: string;
}
```

### Fetching designs from the VKS design service

The plugin ships the logic to query the design service
(`@lblod/say-ar-design-plugin/plugin/query/ar-design-data`): request builders, a mapper from the
JSON:API responses to the interfaces above, and `createArDesignQuery`. It imports neither Ember
nor Warp Drive.

Requests go through a `fetch`-style function: `fetch(url)` must resolve with a response whose
`json()` returns the JSON:API document. It defaults to the global `fetch`, so the host normally
only has to provide a function that counts the documents in which a design is used. Wrap `fetch`
to add headers, for example a session id.

`createArDesignQuery` only requests the list of designs. The measure designs are not part of it:
they are fetched by `ArDesign#measureDesigns()`, from `/ar-designs/:id/measure-designs` under the
same base URL, when a design is previewed or inserted. The query caches the result, so the request
happens at most once per design.

```ts
import { createArDesignQuery } from "@lblod/say-ar-design-plugin/plugin/query/ar-design-data";

const designQuery = createArDesignQuery({
  usage: async (design) =>
    (
      await store.query("editor-document", {
        filter: {
          "includes-ar-designs": design.uri,
          "document-container": {
            "current-version": { "includes-ar-designs": design.uri },
          },
        },
      })
    ).length,
  baseUrl: "/ar-designs",
});
```

The usage count is not served by the design service; it is a document query in the host, which
is why `usage` is a plain async function returning the count for a design rather than a URL.
