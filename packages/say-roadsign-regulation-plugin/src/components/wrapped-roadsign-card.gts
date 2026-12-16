import type { MeasureVersion } from '#root/plugin/types.js';
import type { TOC } from '@ember/component/template-only';
import { eq } from 'ember-truth-helpers';
import V1Card from './legacy/roadsign-regulation-card.gts';
import V2Card from './roadsign-regulation-card.gts';

type Sig = {
  Args: V2Card['args'] & { measureVersion: MeasureVersion };
  Element: V2Card['element'];
};
const WrappedRoadsignCard: TOC<Sig> = <template>
  {{#if (eq @measureVersion "1")}}
    <V1Card @controller={{@controller}} @options={{@options}} />
  {{else}}
    <V2Card
      @controller={{@controller}}
      @options={{@options}}
      @useInsertPaneButton={{@useInsertPaneButton}}
    />
  {{/if}}
</template>;
export default WrappedRoadsignCard;
