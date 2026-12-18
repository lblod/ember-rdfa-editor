import Component from '@glimmer/component';
import type TrafficSignalConcept from '#root/plugin/models/traffic-signal-concept.ts';
import {
  type MainSignWithInstruction,
  type SignWithInstruction,
} from '#root/plugin/types.ts';
import AuHeading from '@appuniversum/ember-appuniversum/components/au-heading';
import { TRAFFIC_SIGNAL_CONCEPT_TYPES } from '#root/plugin/constants.ts';
import type IntlService from 'ember-intl/services/intl';
import { service } from '@ember/service';
import TrafficMeasureSubSignList from '#root/components/sub-sign-list.gts';
import PowerSelect from 'ember-power-select/components/power-select';
import type Instruction from '#root/plugin/models/instruction.ts';
import { fn } from '@ember/helper';
import t from 'ember-intl/helpers/t';
import { action } from '@ember/object';

function signalLabel(signal: TrafficSignalConcept, intl: IntlService) {
  switch (signal.type) {
    case TRAFFIC_SIGNAL_CONCEPT_TYPES.ROAD_SIGN:
      return intl.t('traffic-measure-concept.main-sign');
    case TRAFFIC_SIGNAL_CONCEPT_TYPES.ROAD_MARKING:
      return intl.t('traffic-measure-concept.road-marking');
    case TRAFFIC_SIGNAL_CONCEPT_TYPES.TRAFFIC_LIGHT:
      return intl.t('traffic-measure-concept.traffic-light');
  }
}

type Signature = {
  Args: {
    signWithInstruction: MainSignWithInstruction;
  };
};

export default class SignAccordion extends Component<Signature> {
  @service declare intl: IntlService;
  @action
  selectInstruction(sign: SignWithInstruction, instruction: Instruction) {
    sign.selectedInstruction = instruction;
  }
  <template>
    <div
      class="ar-traffic-measure-preview--main-sign-container au-u-margin-bottom au-u-padding-small"
    >
      <AuHeading
        @level="6"
        @skin="6"
        class="au-u-flex au-u-flex--vertical-center au-u-margin-bottom-small ar-traffic-measure-preview--sign-header"
      >
        <img
          src={{@signWithInstruction.mainSign.sign.image}}
          alt=""
          class="ar-traffic-measure-preview--sign-image au-u-margin-right-small"
        />
        {{signalLabel @signWithInstruction.mainSign.sign this.intl}}
        {{@signWithInstruction.mainSign.sign.code}}
      </AuHeading>
      {{#if @signWithInstruction.mainSign.isSingleInstructionSign}}
        <p class="ar-instruction-pill">
          {{@signWithInstruction.mainSign.selectedInstruction.preview}}
        </p>
      {{else}}
        <PowerSelect
          @onChange={{fn this.selectInstruction @signWithInstruction.mainSign}}
          @selected={{@signWithInstruction.mainSign.selectedInstruction}}
          @options={{@signWithInstruction.mainSign.sign.instructions}}
          @placeholder={{t "ar-importer.insert.instruction-placeholder"}}
          as |option|
        >{{option.preview}}</PowerSelect>
      {{/if}}
      {{#if @signWithInstruction.subSigns.length}}
        <TrafficMeasureSubSignList
          @subSigns={{@signWithInstruction.subSigns}}
          @selectInstruction={{this.selectInstruction}}
        />
      {{/if}}
    </div>
  </template>
}
