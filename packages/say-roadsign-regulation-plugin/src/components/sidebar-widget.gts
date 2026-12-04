import type { TOC } from '@ember/component/template-only';
import type { SayController } from '@lblod/ember-rdfa-editor';
import { type InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { type RoadsignRegulationPluginOptions } from '#root/plugin/types.ts';
import RoadsingRegulationCard from './roadsign-regulation-card.gts';

export type RoadsignRegulationSidebarWidgetOptions = {
  options: RoadsignRegulationPluginOptions;
};

export const roadsignRegulationSidebarWidget = ({
  options,
}: RoadsignRegulationSidebarWidgetOptions): InsertPaneAction => ({
  type: 'action',
  keywords: [
    'roadsign',
    'verkeersbord',
    'regulation',
    'reglement',
    'measure',
    'maatregel',
    'mobiliteitsmaatregel',
    'traffic',
    'verkeer',
  ],
  customComponent: <template>
    <RoadsingRegulationCard
      @controller={{@controller}}
      @options={{options}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
