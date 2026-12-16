import type { TOC } from '@ember/component/template-only';
import type { SayController } from '@lblod/ember-rdfa-editor';
import type { InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import ArDesignSidebarWidget from '../components/wrapped-ar-design-sidebar.gts';

export type InsertArDesignOptions = Omit<
  ArDesignSidebarWidget['args'],
  'controller' | 'useInsertPaneButton'
>;

export const insertArDesign = (
  options: InsertArDesignOptions,
): InsertPaneAction => ({
  type: 'action',
  keywords: [
    'ar',
    'design',
    'ontwerp',
    'aanvullend reglement',
    'measure',
    'maatregel',
  ],
  customComponent: <template>
    <ArDesignSidebarWidget
      @controller={{@controller}}
      @designQuery={{options.designQuery}}
      @instructionVariableQuery={{options.instructionVariableQuery}}
      @processDocumentHeadlessly={{options.processDocumentHeadlessly}}
      @decisionContext={{options.decisionContext}}
      @regulatoryStatementMode={{options.regulatoryStatementMode}}
      @useInsertPaneButton={{true}}
      @measureVersion={{options.measureVersion}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
