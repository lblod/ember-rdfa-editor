import Component from '@glimmer/component';
import { hash } from '@ember/helper';
import { action } from '@ember/object';
import { tracked } from 'tracked-built-ins';
import applyDevTools from 'prosemirror-dev-tools';
import { restartableTask, timeout } from 'ember-concurrency';
import { service } from '@ember/service';
import IntlService from 'ember-intl/services/intl';
import { getOwner } from '@ember/owner';

import { Schema, type NodeViewConstructor } from '@lblod/ember-rdfa-editor';
import {
  em,
  strikethrough,
  strong,
  subscript,
  superscript,
  underline,
} from '@lblod/ember-rdfa-editor/plugins/text-style/index';
import {
  blockRdfaWithConfig,
  docWithConfig,
  hard_break,
  horizontal_rule,
  paragraph,
  repairedBlockWithConfig,
  text,
} from '@lblod/ember-rdfa-editor/nodes';
import { code } from '@lblod/ember-rdfa-editor/plugins/code/marks/code';
import {
  tableKeymap,
  tableNodes,
  tablePlugins,
} from '@lblod/ember-rdfa-editor/plugins/table';
import { image, imageView } from '@lblod/ember-rdfa-editor/plugins/image';
import { blockquote } from '@lblod/ember-rdfa-editor/plugins/blockquote';
import { headingWithConfig } from '@lblod/ember-rdfa-editor/plugins/heading';
import { code_block } from '@lblod/ember-rdfa-editor/plugins/code';
import {
  bulletListWithConfig,
  listItemWithConfig,
  orderedListWithConfig,
} from '@lblod/ember-rdfa-editor/plugins/list';
import { placeholder } from '@lblod/ember-rdfa-editor/plugins/placeholder';
import SayController from '@lblod/ember-rdfa-editor/core/say-controller';
import {
  link,
  linkPasteHandler,
  linkView,
} from '@lblod/ember-rdfa-editor/plugins/link';
import {
  createInvisiblesPlugin,
  hardBreak,
  heading as headingInvisible,
  paragraph as paragraphInvisible,
} from '@lblod/ember-rdfa-editor/plugins/invisibles';
import { highlight } from '@lblod/ember-rdfa-editor/plugins/highlight/marks/highlight';
import { color } from '@lblod/ember-rdfa-editor/plugins/color/marks/color';
import { lastKeyPressedPlugin } from '@lblod/ember-rdfa-editor/plugins/last-key-pressed';
import { firefoxCursorFix } from '@lblod/ember-rdfa-editor/plugins/firefox-cursor-fix';
import {
  bullet_list_input_rule,
  ordered_list_input_rule,
} from '@lblod/ember-rdfa-editor/plugins/list/input_rules';
import { inputRules, PNode, type PluginConfig } from '@lblod/ember-rdfa-editor';
import { chromeHacksPlugin } from '@lblod/ember-rdfa-editor/plugins/chrome-hacks-plugin';
import { emberApplication } from '@lblod/ember-rdfa-editor/plugins/ember-application';
import { editableNodePlugin } from '@lblod/ember-rdfa-editor/plugins/_private/editable-node';
import {
  inlineRdfaWithConfigView,
  inlineRdfaWithConfig,
} from '@lblod/ember-rdfa-editor/nodes/inline-rdfa';
import { BlockRDFaView } from '@lblod/ember-rdfa-editor/nodes/block-rdfa';
import {
  isSome,
  optionMap,
  unwrap,
} from '@lblod/ember-rdfa-editor/utils/option';
import type { OutgoingTriple } from '@lblod/ember-rdfa-editor/core/rdfa-processor';
import {
  getNodeByRdfaId,
  rdfaInfoPlugin,
  type DisplayGenerator,
  type RdfaVisualizerConfig,
} from '@lblod/ember-rdfa-editor/plugins/rdfa-info';
import {
  getOutgoingTriple,
  namespace,
} from '@lblod/ember-rdfa-editor/utils/namespace';
import {
  insertRelationship,
  insertLinkPointer,
} from '@lblod/ember-rdfa-editor/plugins/insert-tab/_private/entries/relationship-editor';
import {
  combineConfigs,
  documentConfig,
  lovConfig,
} from '@lblod/ember-rdfa-editor/components/_private/relationship-editor/configs';
import type {
  OptionGeneratorConfig,
  PredicateOptionGeneratorArgs,
  TargetOptionGeneratorArgs,
} from '@lblod/ember-rdfa-editor/components/_private/relationship-editor/types';
import EditorContainer from '@lblod/ember-rdfa-editor/components/editor-container';
import Sidebar from '@lblod/ember-rdfa-editor/components/sidebar';
import type { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import Editor from '@lblod/ember-rdfa-editor/components/editor';
import DebugTools from '@lblod/ember-rdfa-editor/components/debug-tools';
import { insertTab } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { devToolsTab } from '@lblod/ember-rdfa-editor/plugins/dev-tools/tab';
import { link_input_rule } from '@lblod/ember-rdfa-editor/plugins/link/input-rule';
import { EditorState, ProseParser } from '@lblod/ember-rdfa-editor';
import { htmlToDoc } from '@lblod/ember-rdfa-editor/utils/_private/html-utils';
import type { TransactionCombinatorResult } from '@lblod/ember-rdfa-editor/utils/transaction-utils';
import SaySerializer from '@lblod/ember-rdfa-editor/core/say-serializer';
import { removePropertiesOfDeletedNodes } from '@lblod/ember-rdfa-editor/plugins/remove-properties-of-deleted-nodes';
import { defaultAttributeValueGeneration } from '@lblod/ember-rdfa-editor/plugins/default-attribute-value-generation';
import { onChangedPlugin } from '@lblod/ember-rdfa-editor/plugins/on-changed/plugin';
import { v4 as uuidv4 } from 'uuid';

import {
  number,
  text_variable,
  location,
  textVariableView,
  numberView,
  locationView,
  personVariableView,
  person_variable,
  autofilled_variable,
  autofilledVariableView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/variables';
import {
  date,
  dateView,
  type DateOptions,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/variables/date';
import {
  type LocationPluginConfig,
  osloLocation,
  osloLocationView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/location-plugin/node';
import {
  codelist,
  codelist_option,
  codelistView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/variables/codelist';
import {
  legacy_codelist,
  legacyCodelistView,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/variable-plugin/variables/legacy-codelist';
import { BESLUIT } from '@lblod/ember-rdfa-editor-lblod-plugins/utils/constants';
import {
  structureWithConfig,
  structureViewWithConfig,
} from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/structure-plugin/node';
import type { StructurePluginOptions } from '@lblod/ember-rdfa-editor-lblod-plugins/plugins/structure-plugin/structure-types';
import { insertRoadsignRegulation } from '@lblod/say-roadsign-regulation-plugin/plugin/insert-entry';
import { roadsign_regulation } from '@lblod/say-roadsign-regulation-plugin/plugin/nodes';
import type { RoadsignRegulationPluginOptions } from '@lblod/say-roadsign-regulation-plugin/plugin/types';
import type { Variable } from '@lblod/say-roadsign-regulation-plugin/plugin/schemas/variable';
import { insertArDesign } from '@lblod/say-ar-design-plugin/plugin/insert-entry';

import SampleToolbarResponsive from 'test-app/components/sample-toolbar-responsive';
import DummyContainer from 'test-app/components/dummy-container';
import type ArDesignQueryService from 'test-app/services/ar-design-query';
import { emptyBlockPlaceholder } from '@lblod/ember-rdfa-editor/plugins/empty-block-placeholder';

const humanReadablePredicateDisplay: DisplayGenerator<OutgoingTriple> = (
  triple,
) => {
  // if (RDF('type').matches(triple.predicate)) {
  //   return [{ hidden: true }];
  // }
  return {
    meta: { title: triple.predicate },
    elements: [
      { strong: 'predicate:' },
      triple.predicate.split(/[/#]/).at(-1) ?? triple.predicate,
    ],
  };
};

const humanReadableNamedNodeDisplay: DisplayGenerator<OutgoingTriple> = (
  triple,
) => {
  return {
    meta: { title: triple.object.value },
    elements: [{ strong: 'object:' }, triple.object.value],
  };
};

const ELI = namespace('http://data.europa.eu/eli/ontology#', 'eli');
const RDF = namespace('http://www.w3.org/1999/02/22-rdf-syntax-ns#', 'rdf');

const humanReadableResourceName: DisplayGenerator<PNode> = (
  node,
  { controller, isTopLevel },
) => {
  const subject = node.attrs['subject'] as string;
  const type = optionMap(
    (triple) => triple.object?.value,
    getOutgoingTriple(node.attrs, RDF('type')),
  );
  if (isSome(type)) {
    if (type === 'http://data.vlaanderen.be/ns/besluit#Besluit') {
      const title = optionMap(
        (triple) => triple.object?.value,
        getOutgoingTriple(node.attrs, ELI('title')),
      );
      const titleNode = title
        ? getNodeByRdfaId(controller.mainEditorState, title)
        : undefined;
      return [
        { pill: 'Besluit' },
        titleNode?.value.textContent ?? title ?? subject,
      ];
    } else if (
      type === 'http://mu.semte.ch/vocabularies/ext/Snippet' &&
      isTopLevel
    ) {
      return [{ hidden: true }];
    } else {
      return [{ strong: `${type.split(/[/#]/).at(-1)}:` }, subject];
    }
  }
  return [subject];
};

export default class LblodPluginsTemplate extends Component {
  @service declare arDesignQuery: ArDesignQueryService;

  get designQuery() {
    return this.arDesignQuery.query;
  }

  pluginConfig = {
    roadsignRegulation: {
      endpoint: 'https://dev.roadsigns.lblod.info/sparql',
      imageBaseUrl: 'https://dev.roadsigns.lblod.info/',
    } satisfies RoadsignRegulationPluginOptions,
    date: {
      formats: [
        {
          key: 'short',
          dateFormat: 'dd/MM/yy',
          dateTimeFormat: 'dd/MM/yy HH:mm',
        },
        {
          key: 'long',
          dateFormat: 'EEEE dd MMMM yyyy',
          dateTimeFormat: 'PPPPp',
        },
      ],
      allowCustomFormat: true,
    } satisfies DateOptions,
    location: {
      defaultPointUriRoot:
        'https://publicatie.gelinkt-notuleren.vlaanderen.be/id/geometrie/',
      defaultPlaceUriRoot:
        'https://publicatie.gelinkt-notuleren.vlaanderen.be/id/plaats/',
      defaultAddressUriRoot:
        'https://publicatie.gelinkt-notuleren.vlaanderen.be/id/adres/',
      subjectTypesToLinkTo: [BESLUIT('Artikel'), BESLUIT('Besluit')],
      explicitSubjectToLinkTo: 'http://example.org/foo-decision',
    } satisfies LocationPluginConfig,
    structure: {
      fullLengthArticles: false,
      onlyArticleSpecialName: true,
    } satisfies StructurePluginOptions,
    arDesign: {
      decision: {
        decisionUri: 'decisionUri',
        decisionType:
          'https://data.vlaanderen.be/id/concept/Verkeerstekenontwerpstatus/fc1036e7-703b-4290-b732-49abb39d0588',
      },
    },
  };

  rdfa = {
    propertyPredicates: [
      'http://www.w3.org/1999/02/22-rdf-syntax-ns#type',
      'http://www.w3.org/ns/prov#value',
    ],
    propertyObjects: [
      'http://data.vlaanderen.be/ns/besluit#BehandelingVanAgendapunt',
      'http://data.vlaanderen.be/ns/besluit#Agendapunt',
    ],
    backlinkPredicates: ['http://www.w3.org/ns/prov#wasGeneratedBy'],
    visualizerConfig: {
      displayConfig: {
        predicate: humanReadablePredicateDisplay,
        ResourceNode: humanReadableResourceName,
        NamedNode: humanReadableNamedNodeDisplay,
      },
    } as RdfaVisualizerConfig,
  };

  @tracked rdfaEditor?: SayController;
  devMode = true;

  initialPanelWidth = this.readStoredPanelWidth();
  initialTabId = this.readStoredTabId() ?? 'insert';

  persistPanelWidthTask = restartableTask(async (width: number) => {
    await timeout(200);
    localStorage.setItem('EDITOR_SIDEBAR_WIDTH', String(width));
  });

  persistTabIdTask = restartableTask(async (tabId: string | undefined) => {
    await timeout(200);
    localStorage.setItem('EDITOR_SIDEBAR_TAB', tabId ?? '');
  });

  private readStoredPanelWidth(): number | undefined {
    const stored = Number(localStorage.getItem('EDITOR_SIDEBAR_WIDTH'));
    return Number.isFinite(stored) && stored > 0 ? stored : undefined;
  }

  private readStoredTabId(): string | undefined {
    return localStorage.getItem('EDITOR_SIDEBAR_TAB') ?? undefined;
  }

  @service declare intl: IntlService;
  schema = new Schema({
    nodes: {
      doc: docWithConfig({
        defaultLanguage: 'nl-BE',
        rdfaAware: true,
        hasResourceImports: true,
      }),
      paragraph,
      structure: structureWithConfig(this.pluginConfig.structure),

      repaired_block: repairedBlockWithConfig({ rdfaAware: true }),

      list_item: listItemWithConfig({
        enableHierarchicalList: true,
      }),
      ordered_list: orderedListWithConfig({
        enableHierarchicalList: true,
      }),
      bullet_list: bulletListWithConfig({
        enableHierarchicalList: true,
      }),
      placeholder,
      ...tableNodes({
        tableGroup: 'block',
        cellContent: 'block+',
        inlineBorderStyle: { width: '0.5px', color: '#CCD1D9' },
      }),
      heading: headingWithConfig({ rdfaAware: true }),
      blockquote,

      date: date(this.pluginConfig.date),
      text_variable,
      person_variable,
      autofilled_variable,
      number,
      location,
      legacy_codelist,
      codelist,
      codelist_option,
      oslo_location: osloLocation(this.pluginConfig.location),
      roadsign_regulation,

      horizontal_rule,
      code_block,

      text,

      image,

      hard_break,
      block_rdfa: blockRdfaWithConfig({ rdfaAware: true }),
      inline_rdfa: inlineRdfaWithConfig({ rdfaAware: true }),
      link: link(this.linkOptions),
    },
    marks: {
      code,
      em,
      strong,
      underline,
      strikethrough,
      subscript,
      superscript,
      highlight,
      color,
    },
  });

  get linkOptions() {
    return {
      interactive: true,
      rdfaAware: true,
    };
  }

  @tracked plugins: PluginConfig = [
    firefoxCursorFix(),
    chromeHacksPlugin(),
    lastKeyPressedPlugin,
    ...tablePlugins,
    tableKeymap,
    linkPasteHandler(this.schema.nodes.link),
    createInvisiblesPlugin([hardBreak, paragraphInvisible, headingInvisible], {
      shouldShowInvisibles: false,
    }),
    inputRules({
      rules: [
        bullet_list_input_rule(this.schema.nodes.bullet_list),
        ordered_list_input_rule(this.schema.nodes.ordered_list),
        link_input_rule({ nodeType: this.schema.nodes.link }),
      ],
    }),
    emberApplication({ application: unwrap(getOwner(this)) }),
    editableNodePlugin(),
    emptyBlockPlaceholder(),
  ];

  @tracked nodeViews = (controller: SayController) => {
    return {
      link: linkView(this.linkOptions)(controller),
      image: imageView(controller),
      inline_rdfa: inlineRdfaWithConfigView({ rdfaAware: true })(controller),
      block_rdfa: (...args: Parameters<NodeViewConstructor>) =>
        new BlockRDFaView(args, controller),
      text_variable: textVariableView(controller),
      person_variable: personVariableView(controller),
      number: numberView(controller),
      codelist: codelistView(controller),
      legacy_codelist: legacyCodelistView(controller),
      location: locationView(controller),
      date: dateView(this.pluginConfig.date)(controller),
      oslo_location: osloLocationView(this.pluginConfig.location)(controller),
      structure: structureViewWithConfig(this.pluginConfig.structure)(
        controller,
      ),
      autofilled_variable: autofilledVariableView(controller),
    };
  };

  @action
  rdfaEditorInit(rdfaEditor: SayController) {
    const presetContent = localStorage.getItem('EDITOR_CONTENT') ?? '';
    this.rdfaEditor = rdfaEditor;
    this.rdfaEditor.initialize(presetContent);
    applyDevTools(rdfaEditor.mainEditorView);
    const editorDone = new CustomEvent('editor-done');
    window.dispatchEvent(editorDone);
  }

  @action
  togglePlugin() {
    console.warn('Live toggling plugins is currently not supported');
  }

  @action
  onPanelWidthChange(width: number) {
    void this.persistPanelWidthTask.perform(width);
  }

  @action
  onTabChange(tabId: string | undefined) {
    void this.persistTabIdTask.perform(tabId);
  }

  get optionGeneratorConfig() {
    if (this.rdfaEditor) {
      return combineConfigs(documentConfig(this.rdfaEditor), lovConfig());
    }
  }

  subjectOptionGeneratorTask = restartableTask(
    async (args?: TargetOptionGeneratorArgs) => {
      await timeout(200);
      const result = (await this.optionGeneratorConfig?.subjects?.(args)) ?? [];
      return result;
    },
  );
  predicateOptionGeneratorTask = restartableTask(
    async (args?: PredicateOptionGeneratorArgs) => {
      await timeout(200);
      const result =
        (await this.optionGeneratorConfig?.predicates?.(args)) ?? [];
      return result;
    },
  );
  objectOptionGeneratorTask = restartableTask(
    async (args?: TargetOptionGeneratorArgs) => {
      await timeout(200);
      const result = (await this.optionGeneratorConfig?.objects?.(args)) ?? [];
      return result;
    },
  );
  pointerSourcesOptionGeneratorTask = restartableTask(
    async (args?: TargetOptionGeneratorArgs) => {
      await timeout(200);
      const result =
        (await this.optionGeneratorConfig?.pointerSources?.(args)) ?? [];
      return result;
    },
  );
  pointerTargetsOptionGeneratorTask = restartableTask(
    async (args?: TargetOptionGeneratorArgs) => {
      await timeout(200);
      const result =
        (await this.optionGeneratorConfig?.pointerTargets?.(args)) ?? [];
      return result;
    },
  );

  optionGeneratorConfigTaskified: OptionGeneratorConfig = {
    subjects: this.subjectOptionGeneratorTask.perform.bind(this),
    predicates: this.predicateOptionGeneratorTask.perform.bind(this),
    objects: this.objectOptionGeneratorTask.perform.bind(this),
    pointerSources: this.pointerSourcesOptionGeneratorTask.perform.bind(this),
    pointerTargets: this.pointerTargetsOptionGeneratorTask.perform.bind(this),
  };

  get editorTabs(): EditorTab[] {
    return [
      insertTab({
        id: 'insert',
        intl: this.intl,
        enableSearch: true,
        entries: [
          insertRelationship({
            optionGeneratorConfig: this.optionGeneratorConfigTaskified,
            devMode: this.devMode,
          }),
          insertLinkPointer({
            optionGeneratorConfig: this.optionGeneratorConfigTaskified,
          }),
          insertRoadsignRegulation({
            options: this.pluginConfig.roadsignRegulation,
          }),
          insertArDesign({
            designQuery: this.arDesignTest,
            instructionVariableQuery: this.instructionVariableQuery,
            processDocumentHeadlessly: this.processDocumentHeadlessly,
          }),
        ],
      }),
      devToolsTab({
        id: 'devtools',
        optionGeneratorConfig: this.optionGeneratorConfigTaskified,
      }),
    ];
  }

  instructionVariableQuery = (uri: string): Promise<Variable[]> => {
    if (!uri) {
      return Promise.resolve([]);
    }
    return Promise.resolve([
      {
        uri: 'http://data.lblod.info/mappings/61AE360CBF5C750009000055',
        label: 'categorie_voertuig',
        type: 'text',
        source: 'https://dev.roadsigns.lblod.info/sparql',
      },
      {
        uri: 'http://data.lblod.info/mappings/61AE3580BF5C750009000054',
        label: 'categorie_voertuig',
        type: 'codelist',
        codelistUri:
          'http://lblod.data.gift/concept-schemes/61AE3534BF5C750009000050',
        source: 'https://dev.roadsigns.lblod.info/sparql',
      },
      {
        uri: 'http://data.lblod.info/mappings/61AE3772BF5C750009000056',
        label: 'categorie_voertuig',
        type: 'codelist',
        codelistUri:
          'http://lblod.data.gift/concept-schemes/61AE3534BF5C750009000050',
        source: 'https://dev.roadsigns.lblod.info/sparql',
      },
    ]);
  };
  getState = (html: string) => {
    const schema = this.schema;
    const plugins =
      this.plugins instanceof Array ? this.plugins : this.plugins.plugins;
    const parser = ProseParser.fromSchema(schema);
    const doc = htmlToDoc(html, {
      schema: schema,
      parser,
    });

    const state = EditorState.create({
      doc,
      // We need to configure some additional (default) plugins for the headless editor
      // (they are already configured by default on the headful one)
      plugins: [
        defaultAttributeValueGeneration([
          {
            attribute: '__guid',
            generator() {
              return uuidv4();
            },
          },
          {
            attribute: '__rdfaId',
            generator() {
              return uuidv4();
            },
          },
        ]),
        removePropertiesOfDeletedNodes(),
        rdfaInfoPlugin(),
        onChangedPlugin,
        ...plugins,
      ],
    });
    return state;
  };

  // TODO ideally this function would be pulled into the editor. This way it could be unified with
  // the copy that exists in embeddable. This would require ideally passing in the schema and
  // plugins, but it could also be getState() that is passed in.
  /**
   * Use a headless prosemirror instance to load the given HTML, pass the state to the generator to
   * produce some transactions, then apply those transactions to the instance and pass back the
   * resulting HTML
   */
  processDocumentHeadlessly = (
    html: string,
    transactionGenerator: (
      state: EditorState,
    ) => TransactionCombinatorResult<boolean>,
  ): string => {
    let state = this.getState(html);
    const combResult = transactionGenerator(state);
    if (combResult.result.every((ok) => ok)) {
      state = state.applyTransaction(combResult.transaction).state;
    }
    const serializer = SaySerializer.fromSchema(state.schema, () => state);
    const div = document.createElement('div');
    const doc = serializer.serializeNode(state.doc, undefined);
    div.appendChild(doc);

    return div.innerHTML;
  };

  <template>
    <DummyContainer>
      <:header>
        <DebugTools @controller={{this.rdfaEditor}} />
      </:header>
      <:content>
        <EditorContainer
          @controller={{this.rdfaEditor}}
          @editorOptions={{hash showPaper=true}}
          @useNewLayout={{true}}
        >
          <:toolbar as |container|>
            <SampleToolbarResponsive
              @controller={{container.controller}}
              @enableHierarchicalList={{true}}
            />
          </:toolbar>
          <:default>
            <Editor
              @plugins={{this.plugins}}
              @schema={{this.schema}}
              @nodeViews={{this.nodeViews}}
              @rdfaEditorInit={{this.rdfaEditorInit}}
            />
          </:default>
<<<<<<< HEAD
          <:sidebarRight as |container|>
            <Sidebar as |Sb|>
              <Sb.Collapsible
                @title={{t "ember-rdfa-editor.insert"}}
                @expanded={{true}}
                as |Item|
              >
                <Item>
                  <CreateRelationshipButton
                    @controller={{container.controller}}
                    @node={{this.activeNode}}
                    @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                    @devMode={{this.devMode}}
                  />
                </Item>
                <Item>
                  <LinkPointerButton
                    @controller={{container.controller}}
                    @node={{this.activeNode}}
                    @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                  />
                </Item>
                <Item>
                  <RoadsignRegulationCard
                    @controller={{container.controller}}
                    @options={{this.pluginConfig.roadsignRegulation}}
                  />
                </Item>
                <Item>
                  <ArDesignSidebarWidget
                    @controller={{container.controller}}
                    @designQuery={{this.designQuery}}
                    @instructionVariableQuery={{this.instructionVariableQuery}}
                    @processDocumentHeadlessly={{this.processDocumentHeadlessly}}
                  />
                </Item>
              </Sb.Collapsible>
              <LinkSidebarWidget @controller={{container.controller}} />
              {{#if this.devMode}}
                <div class="au-u-flex au-u-flex--column au-u-flex--spaced-tiny">
                  <VisualiserCard
                    @controller={{container.controller}}
                    @config={{this.rdfa.visualizerConfig}}
                  />
                  <NodeControlsCard
                    @node={{this.activeNode}}
                    @controller={{container.controller}}
                  />
                  {{#if this.activeNode}}
                    <RelationshipEditorCard
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                      @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                    />
                    <DocImportedResourceEditorCard
                      @controller={{container.controller}}
                      @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                    />
                    <ImportedResourceLinkerCard
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                    />
                    <ExternalTripleEditorCard
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                    />
                    <DebugInfo @node={{this.activeNode}} />
                    <AttributeEditor
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                    />
                  {{/if}}
                </div>
              {{/if}}
            </Sidebar>
          </:sidebarRight>
||||||| 469420c20
          <:sidebarRight as |container|>
            <Sidebar as |Sb|>
              <Sb.Collapsible
                @title={{t "ember-rdfa-editor.insert"}}
                @expanded={{true}}
                as |Item|
              >
                <Item>
                  <CreateRelationshipButton
                    @controller={{container.controller}}
                    @node={{this.activeNode}}
                    @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                    @devMode={{this.devMode}}
                  />
                </Item>
                <Item>
                  <LinkPointerButton
                    @controller={{container.controller}}
                    @node={{this.activeNode}}
                    @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                  />
                </Item>
                <Item>
                  <RoadsignRegulationCard
                    @controller={{container.controller}}
                    @options={{this.pluginConfig.roadsignRegulation}}
                  />
                </Item>
                <Item>
                  <ArDesignSidebarWidget
                    @controller={{container.controller}}
                    @designQuery={{this.arDesignTest}}
                    @instructionVariableQuery={{this.instructionVariableQuery}}
                    @processDocumentHeadlessly={{this.processDocumentHeadlessly}}
                  />
                </Item>
              </Sb.Collapsible>
              <LinkSidebarWidget @controller={{container.controller}} />
              {{#if this.devMode}}
                <div class="au-u-flex au-u-flex--column au-u-flex--spaced-tiny">
                  <VisualiserCard
                    @controller={{container.controller}}
                    @config={{this.rdfa.visualizerConfig}}
                  />
                  <NodeControlsCard
                    @node={{this.activeNode}}
                    @controller={{container.controller}}
                  />
                  {{#if this.activeNode}}
                    <RelationshipEditorCard
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                      @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                    />
                    <DocImportedResourceEditorCard
                      @controller={{container.controller}}
                      @optionGeneratorConfig={{this.optionGeneratorConfigTaskified}}
                    />
                    <ImportedResourceLinkerCard
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                    />
                    <ExternalTripleEditorCard
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                    />
                    <DebugInfo @node={{this.activeNode}} />
                    <AttributeEditor
                      @node={{this.activeNode}}
                      @controller={{container.controller}}
                    />
                  {{/if}}
                </div>
              {{/if}}
            </Sidebar>
          </:sidebarRight>
=======
          <:sidebarLeft as |container|>
            <Sidebar
              @controller={{container.controller}}
              @tabs={{this.editorTabs}}
              @resizable={{true}}
              @defaultTabId={{this.initialTabId}}
              @onTabChange={{this.onTabChange}}
              @initialPanelWidth={{this.initialPanelWidth}}
              @onPanelWidthChange={{this.onPanelWidthChange}}
              @panelPlacement="right"
              @useNew={{true}}
            />
          </:sidebarLeft>
>>>>>>> master
        </EditorContainer>
      </:content>
    </DummyContainer>
  </template>
}
