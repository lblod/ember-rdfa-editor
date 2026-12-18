import type { TOC } from '@ember/component/template-only';
import type { SayController } from '@lblod/ember-rdfa-editor';
import { type InsertPaneAction } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import {
  type MeasureVersion,
  type RoadsignRegulationPluginOptions,
} from '#root/plugin/types.ts';
import WrappedRoadsignCard from '#root/components/wrapped-roadsign-card.gts';

export type InsertRoadsignRegulationOptions = {
  options: RoadsignRegulationPluginOptions;
  measureVersion: MeasureVersion;
};

export const insertRoadsignRegulation = ({
  options,
  measureVersion,
}: InsertRoadsignRegulationOptions): InsertPaneAction => ({
  type: 'action',
  keywords: [
    'regulation',
    'reglement',
    'measure',
    'maatregel',
    'mobiliteitsmaatregel',
    'traffic',
    'verkeer',
  ],
  customComponent: <template>
    <WrappedRoadsignCard
      @controller={{@controller}}
      @options={{options}}
      @useInsertPaneButton={{true}}
      @measureVersion={{measureVersion}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
