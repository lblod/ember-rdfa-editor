import type { TOC } from '@ember/component/template-only';
import type { SignWithInstruction } from '#root/plugin/types.ts';
import type Instruction from '#root/plugin/models/instruction.ts';
import { fn } from '@ember/helper';
import t from 'ember-intl/helpers/t';
import PowerSelect from 'ember-power-select/components/power-select';

type Sig = {
  Args: {
    subSigns: SignWithInstruction[];
    selectInstruction: (
      sign: SignWithInstruction,
      instruction: Instruction,
    ) => void;
  };
};

const TrafficMeasureSubSignList: TOC<Sig> = <template>
  <div class="au-u-flex au-u-flex--column au-u-margin-left-large">
    {{#each @subSigns as |subSign|}}
      <div
        class="au-u-margin-top-small au-u-margin-bottom-small au-u-flex au-u-flex--vertical-center"
      >
        <img
          src={{subSign.sign.image}}
          alt=""
          class="ar-traffic-measure-preview--sign-image au-u-margin-right-small"
        />
        {{subSign.sign.code}}
      </div>
      {{#if subSign.isSingleInstructionSign}}
        <p
          class="ar-instruction-pill"
        >{{subSign.selectedInstruction.preview}}</p>
      {{else}}
        <PowerSelect
          @onChange={{fn @selectInstruction subSign}}
          @selected={{subSign.selectedInstruction}}
          @options={{subSign.sign.instructions}}
          @placeholder={{t "ar-importer.insert.instruction-placeholder"}}
          as |option|
        >{{option.preview}}</PowerSelect>
      {{/if}}
    {{/each}}
  </div>
</template>;

export default TrafficMeasureSubSignList;
