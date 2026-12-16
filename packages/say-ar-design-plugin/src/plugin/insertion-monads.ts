import type TrafficSignal from '#root/plugin/models/traffic-signal.ts';
import type { EditorState, SayController } from '@lblod/ember-rdfa-editor';
import type { InstructionVariableQuery } from './types';
import type ArDesign from './models/ar-design';
import type MeasureDesign from './models/measure-design';
import type { InsertPositionArgs } from '@lblod/say-roadsign-regulation-plugin/plugin/actions/insert-measure';
import type IntlService from 'ember-intl/services/intl';
import { TrafficSignalConceptSchema } from '@lblod/say-roadsign-regulation-plugin/plugin/schemas/traffic-signal-concept';
import {
  VariableInstanceSchema,
  type VariableInstance as SchemaVariableInstance,
} from '@lblod/say-roadsign-regulation-plugin/plugin/schemas/variable-instance';

import type { Variable } from '@lblod/say-roadsign-regulation-plugin/plugin/schemas/variable';
import type VariableInstance from './models/variable-instance';

import { v4 as uuidv4 } from 'uuid';
import { generateVariableInstanceUri } from '@lblod/ember-rdfa-editor/utils/_private/lblod-utils/variable-helpers';
import { ZONALITY_OPTIONS } from '@lblod/say-roadsign-regulation-plugin/plugin/constants';
import { TRAFFIC_SIGNAL_EXISTING_STATUSES } from './constants.ts';
import insertMeasure from '@lblod/say-roadsign-regulation-plugin/plugin/actions/insert-measure';
function parseVariables(
  instructionVariables: Variable[],
  templateString: string,
  designVariableInstances: VariableInstance[],
  previewMode: boolean,
) {
  const variables = Object.fromEntries(
    designVariableInstances.map((varInstance) => {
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
  const locationVariableInstance = designVariableInstances.find(
    (varInstance) => varInstance.variable.type === 'location',
  );
  // What should be the default source of location variables?
  const source = locationVariableInstance?.variable.source ?? '';
  const locationVariables: Variable[] = [];
  if (!previewMode) {
    for (const match of templateString.matchAll(/\$\{(locatie\d*)\}/g)) {
      locationVariables.push({
        uri: `http://data.lblod.info/variable/${uuidv4()}`,
        label: match[1],
        type: 'location',
        source,
      });
    }
  }
  const allVariables = previewMode
    ? instructionVariables
    : [...instructionVariables, ...locationVariables];
  for (const variable of allVariables) {
    if (variable.type === 'instruction' || variables[variable.label]) {
      continue;
    }
    const variableInstance = VariableInstanceSchema.parse({
      uri: generateVariableInstanceUri(),
      variable: {
        source: variable.source,
        uri: variable.uri,
        type: variable.type,
        label: variable.label,
        codelistUri:
          variable.type === 'codelist' ? variable.codelistUri : undefined,
      },
    });
    variables[variable.label] = {
      ...variableInstance,
      __rdfaId: uuidv4(),
    };
  }
  return variables;
}
function convertSignals(signals: TrafficSignal[]) {
  const concepts = signals.map((s) => s.trafficSignalConcept);
  const conceptsWithoutZSign = concepts.filter(
    (concept) => concept.code !== 'Z',
  );
  const dedupedConcepts: typeof concepts = [];
  for (const concept of conceptsWithoutZSign) {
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
interface InsertionMonadArgs {
  design: ArDesign;
  /**
   * Where to insert the design. If false, insert 'freely' and fail if decision URI is not
   * specified
   */
  insertPositionArgs: InsertPositionArgs;
  /** If controller is not passed, this is a preview */
  controller?: SayController;
  regulatoryStatementMode?: boolean;
  measureTemplates?: string[];
  instructionVariableQuery?: InstructionVariableQuery;
  selectedInstructionUrisByMeasure?: Set<string>[];
  measureDesigns: MeasureDesign[];
  warnings: string[];
  intl: IntlService;
}
export function generateInsertionMonads({
  measureDesigns,
  measureTemplates,
  warnings,
  instructionVariableQuery,
  regulatoryStatementMode,
  selectedInstructionUrisByMeasure,
  design,
  insertPositionArgs,
  controller,
  intl,
}: InsertionMonadArgs) {
  //If we are inserting freely we have to reverse the array so they get inserted in the correct order
  return (
    insertPositionArgs.insertFreely ? measureDesigns.reverse() : measureDesigns
  ).map(async (measureDesign, index, array) => {
    const {
      measureConcept,
      trafficSignals: unsortedTrafficSignals,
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
    const trafficSignals = unsortedTrafficSignals.toSorted(
      (a, b) => a.position - b.position,
    );
    const filteredAndDeduplicatedConcepts = convertSignals(trafficSignals);
    let convertedVariableInstances: Record<
      string,
      SchemaVariableInstance & { __rdfaId: string }
    > = {};
    const indexWithReverseInMind = insertPositionArgs.insertFreely
      ? array.length - 1 - index
      : index;
    const templateString = measureTemplates?.[indexWithReverseInMind] ?? '';
    const selectedInstructionUris =
      selectedInstructionUrisByMeasure?.[indexWithReverseInMind];
    const instructionVariables: Variable[] = (
      await Promise.all(
        trafficSignals.flatMap((signal) =>
          signal.trafficSignalConcept.instructions
            .filter(
              (instruction) =>
                !selectedInstructionUris ||
                selectedInstructionUris.has(instruction.uri),
            )
            .map(
              (instruction) =>
                instructionVariableQuery?.(instruction.uri) ??
                Promise.resolve([]),
            ),
        ),
      )
    ).flat();
    convertedVariableInstances = parseVariables(
      instructionVariables,
      templateString,
      variableInstances,
      !controller,
    );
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
    const insertArgsForMeasure =
      insertPositionArgs.insertFreely === false &&
      insertPositionArgs.position !== undefined
        ? {
            ...insertPositionArgs,
            position: insertPositionArgs.position + index,
          }
        : insertPositionArgs;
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
            preview: templateString,
            zonality,
            variableSignage: false,
            trafficSignalConcepts: filteredAndDeduplicatedConcepts,
          },
          trafficSignals: filteredAndDeduplicatedConcepts,
        },
        zonality,
        temporal: false,
        variables: convertedVariableInstances,
        templateString,
        ...insertArgsForMeasure,
        articleUriGenerator: () =>
          `http://data.lblod.info/artikels/${uuidv4()}`,
        multipleInsertion: !isLastMeasureInserted,
        regulatoryStatementMode,
      }),
    ];
  });
}
