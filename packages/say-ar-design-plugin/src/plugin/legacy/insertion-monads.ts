import type IntlService from 'ember-intl/services/intl';
import type MeasureDesign from '../models/measure-design';
import type TrafficSignal from '../models/traffic-signal';
import { TrafficSignalConceptSchema } from '@lblod/say-roadsign-regulation-plugin/plugin/schemas/traffic-signal-concept';

import type VariableInstance from '../models/variable-instance';

import { VariableInstanceSchema } from '@lblod/say-roadsign-regulation-plugin/plugin/schemas/variable-instance';

import { v4 as uuidv4 } from 'uuid';
import { ZONALITY_OPTIONS } from '@lblod/say-roadsign-regulation-plugin/plugin/constants';
import { TRAFFIC_SIGNAL_EXISTING_STATUSES } from '../constants.ts';
import type { EditorState, SayController } from '@lblod/ember-rdfa-editor';
import insertMeasure, {
  type InsertPositionArgs,
} from '@lblod/say-roadsign-regulation-plugin/plugin/actions/insert-measure';
import type ArDesign from '../models/ar-design.ts';
function convertVariableInstances(variableInstances: VariableInstance[]) {
  return Object.fromEntries(
    variableInstances.map((varInstance) => {
      const variableInstance = VariableInstanceSchema.parse({
        uri: varInstance.uri,
        value: varInstance.value,
        valueLabel: varInstance.valueLabel,
        variable: {
          source: varInstance.variable.source,
          uri: varInstance.variable.uri,
          type: varInstance.variable.type,
          label: varInstance.variable.label,
          codelistUri: varInstance.variable.codelist,
        },
      });
      const variableInstanceWithRdfaId = {
        ...variableInstance,
        __rdfaId: uuidv4(),
      };
      return [varInstance.variable.label, variableInstanceWithRdfaId];
    }),
  );
}
function convertSignals(signals: TrafficSignal[]) {
  const concepts = signals.map((s) => s.trafficSignalConcept);
  const conceptssWithoutZSign = concepts.filter(
    (concept) => concept.code !== 'Z',
  );
  const dedupedConcepts: typeof concepts = [];
  for (const concept of conceptssWithoutZSign) {
    if (!dedupedConcepts.find((c) => c.code === concept.code)) {
      dedupedConcepts.push(concept);
    }
  }

  const conceptsWithCategories = dedupedConcepts.map((trafficSignalConcept) => {
    return {
      code: trafficSignalConcept.code,
      uri: trafficSignalConcept.uri,
      type: trafficSignalConcept.type,
      image: '',
      categories: trafficSignalConcept.categories,
      regulatoryNotation: trafficSignalConcept.regulatoryNotation,
    };
  });

  return TrafficSignalConceptSchema.array().parse(conceptsWithCategories);
}
interface LegacyInsertionMonadArgs {
  design: ArDesign;
  insertPositionArgs: InsertPositionArgs;
  controller?: SayController;
  regulatoryStatementMode?: boolean;
  measureDesigns: MeasureDesign[];
  warnings: string[];
  intl: IntlService;
}
export function legacyInsertionMonads({
  design,
  insertPositionArgs,
  controller,
  regulatoryStatementMode,
  measureDesigns,
  warnings,
  intl,
}: LegacyInsertionMonadArgs) {
  return measureDesigns.flatMap((measureDesign, index, array) => {
    const {
      measureConcept,
      trafficSignals: trafficSignalsUnsorted,
      variableInstances,
      unusedSignalConcepts,
      unIncludedSignalConcepts,
    } = measureDesign;
    warnings.push(
      ...unusedSignalConcepts.map((unused) =>
        intl.t('ar-importer.message.warning-unused-signal-concept', {
          measure: measureConcept.label,
          signal: unused.code,
        }),
      ),
    );
    warnings.push(
      ...unIncludedSignalConcepts.map((unIncluded) =>
        intl.t('ar-importer.message.warning-un-included-signal-concept', {
          measure: measureConcept.label,
          signal: unIncluded.code,
        }),
      ),
    );
    const trafficSignals = trafficSignalsUnsorted.toSorted(
      (a, b) => a.position - b.position,
    );
    const filteredAndDeduplicatedConcepts = convertSignals(trafficSignals);
    const convertedVariableInstances =
      convertVariableInstances(variableInstances);
    const isZonal = Boolean(
      trafficSignals.find((s) => s.trafficSignalConcept.code === 'Z'),
    );
    const zonality = isZonal
      ? ZONALITY_OPTIONS.ZONAL
      : ZONALITY_OPTIONS.NON_ZONAL;
    const onlyExistingSignals = measureDesign.trafficSignals.every(
      (signal) =>
        signal.designStatus &&
        TRAFFIC_SIGNAL_EXISTING_STATUSES.includes(signal.designStatus),
    );
    const isLastMeasureInserted = index === array.length - 1;
    return [
      ...(!controller && onlyExistingSignals
        ? [
            (state: EditorState) => {
              const commentText = state.schema.text(
                intl.t('ar-importer.preview.only-existing'),
              );
              const cn =
                state.schema.nodes['templateComment']?.create(
                  {},
                  commentText,
                ) ?? commentText;
              return {
                initialState: state,
                transaction: state.tr.insert(state.selection.to + 1, cn),
                result: true,
              };
            },
          ]
        : []),
      insertMeasure({
        arDesignUri: design.uri,
        measureDesign: {
          uri: measureDesign.uri,
          measureConcept: {
            uri: measureConcept.uri,
            label: `${measureConcept.label}${onlyExistingSignals ? ` (${intl.t('ar-importer.preview.only-existing-label')})` : ''}`,
            preview: measureConcept.templateString,
            zonality,
            variableSignage: false,
            trafficSignalConcepts: filteredAndDeduplicatedConcepts,
          },
          trafficSignals: filteredAndDeduplicatedConcepts,
        },
        zonality,
        temporal: false,
        variables: convertedVariableInstances,
        templateString: measureConcept.templateString,
        ...insertPositionArgs,
        articleUriGenerator: () =>
          `http://data.lblod.info/artikels/${uuidv4()}`,
        multipleInsertion: !isLastMeasureInserted,
        regulatoryStatementMode,
      }),
    ];
  });
}
