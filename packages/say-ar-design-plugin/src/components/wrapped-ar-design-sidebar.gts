import Component from '@glimmer/component';
import V2SidebarWidget from './sidebar-widget.gts';
import V1SidebarWidget from './legacy/sidebar-widget.gts';
import { eq } from 'ember-truth-helpers';
import type { MeasureVersion } from '#root/plugin/types.ts';
import { MEASURE_V1 } from '#root/plugin/constants.ts';

type WrappedArDesignArgs = V2SidebarWidget['args'] & {
  measureVersion: MeasureVersion;
};

type WrappedArDesignSig = { Args: WrappedArDesignArgs };
export default class WrappedArDesignSidebar extends Component<WrappedArDesignSig> {
  get v1DesignQuery() {
    return this.args.designQuery;
  }
  <template>
    {{#if (eq @measureVersion MEASURE_V1)}}
      <V1SidebarWidget
        @controller={{@controller}}
        @designQuery={{@designQuery}}
        @processDocumentHeadlessly={{@processDocumentHeadlessly}}
        @decisionContext={{@decisionContext}}
        @regulatoryStatementMode={{@regulatoryStatementMode}}
      />

    {{else}}
      <V2SidebarWidget
        @controller={{@controller}}
        @designQuery={{@designQuery}}
        @instructionVariableQuery={{@instructionVariableQuery}}
        @processDocumentHeadlessly={{@processDocumentHeadlessly}}
        @decisionContext={{@decisionContext}}
        @regulatoryStatementMode={{@regulatoryStatementMode}}
        @useInsertPaneButton={{@useInsertPaneButton}}
      />
    {{/if}}
  </template>
}
