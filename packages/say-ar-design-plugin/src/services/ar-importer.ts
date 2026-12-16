import Service from '@ember/service';
import { service } from '@ember/service';
import type IntlService from 'ember-intl/services/intl';
import { AlertTriangleIcon } from '@appuniversum/ember-appuniversum/components/icons/alert-triangle';
import type { EditorState, SayController } from '@lblod/ember-rdfa-editor';
import {
  transactionCombinator,
  type TransactionCombinatorResult,
  type TransactionMonad,
} from '@lblod/ember-rdfa-editor/utils/transaction-utils';
import {
  type Notification,
  notificationPluginKey,
} from '@lblod/ember-rdfa-editor/plugins/notification';
import { type InsertPositionArgs } from '@lblod/say-roadsign-regulation-plugin/plugin/actions/insert-measure';
import { getCurrentBesluitRange } from '@lblod/ember-rdfa-editor/utils/_private/lblod-utils/decision-utils';
import type ArDesign from '#root/plugin/models/ar-design.ts';
import { ArticleInsertPosition } from '#root/plugin/utils/article-insert-position.ts';
import type {
  InstructionVariableQuery,
  MeasureVersion,
} from '#root/plugin/types.ts';
import { generateInsertionMonads } from '#root/plugin/insertion-monads.ts';
import { MEASURE_V2 } from '#root/plugin/constants.ts';
import { legacyInsertionMonads } from '#root/plugin/legacy/insertion-monads.ts';

export type ImportResult<R> = {
  result: R;
  warnings: string[];
};
export type GenerateImportResult = ImportResult<TransactionMonad<boolean>[]>;

export default class ArImporterService extends Service {
  @service declare intl: IntlService;

  _notifyError(controller: SayController, translationKey: string) {
    // Show a notification via the notification plugin
    const { notificationCallback, intl } = notificationPluginKey.getState(
      controller.mainEditorState,
    ) as {
      notificationCallback: (notification: Notification) => void;
      intl: IntlService;
    };
    notificationCallback({
      title: intl.t(translationKey),
      options: {
        type: 'error',
        icon: AlertTriangleIcon,
      },
    });
  }

  async generateInsertionMonads(
    measureVersion: MeasureVersion,
    design: ArDesign,
    /**
     * Where to insert the design. If false, insert 'freely' and fail if decision URI is not
     * specified
     */
    insertPos: ArticleInsertPosition | false,
    /** If controller is not passed, this is a preview */
    controller?: SayController,
    decisionUriOverride?: string,
    regulatoryStatementMode?: boolean,
    measureTemplates?: string[],
    instructionVariableQuery?: InstructionVariableQuery,
    selectedInstructionUrisByMeasure?: Set<string>[],
  ): Promise<GenerateImportResult> {
    let decisionUri = decisionUriOverride;
    let insertPositionArgs: InsertPositionArgs;
    if (!decisionUri && controller) {
      const decisionRange = getCurrentBesluitRange(controller);
      decisionUri = decisionRange?.node.attrs['subject'] as string;
      if (
        !regulatoryStatementMode &&
        (!decisionRange || typeof decisionUri !== 'string')
      ) {
        this._notifyError(controller, 'ar-importer.message.error-no-decision');
        return { result: [], warnings: [] };
      } else {
        if (regulatoryStatementMode) {
          insertPositionArgs = {
            insertFreely: true,
          };
        } else if (!insertPos) {
          insertPositionArgs = {
            insertFreely: true,
            decisionUri,
          };
        } else {
          insertPositionArgs = {
            insertFreely: false,
            position: insertPos.insertMeasureIndex,
            decisionUri,
          };
        }
      }
    } else {
      insertPositionArgs =
        // decisionUri should be handled by the previous if, so just keep TS happy here
        !insertPos || !decisionUri
          ? { insertFreely: true, decisionUri }
          : {
              insertFreely: false,
              position: insertPos.insertMeasureIndex,
              decisionUri,
            };
    }
    try {
      const warnings: string[] = [];
      const measureDesigns = await design.measureDesigns();
      let monads;
      if (measureVersion === MEASURE_V2) {
        monads = (
          await Promise.all(
            generateInsertionMonads({
              design,
              insertPositionArgs,
              controller,
              regulatoryStatementMode,
              measureTemplates,
              instructionVariableQuery,
              selectedInstructionUrisByMeasure,
              measureDesigns,
              warnings,
              intl: this.intl,
            }),
          )
        ).flat();
      } else {
        monads = legacyInsertionMonads({
          design,
          insertPositionArgs,
          controller,
          regulatoryStatementMode,
          measureDesigns,
          warnings,
          intl: this.intl,
        });
      }

      return {
        result: monads,
        warnings,
      };
    } catch (err) {
      console.error('Error processing AR design relations', err);
      throw err;
    }
  }

  async generatePreview(
    measureVersion: MeasureVersion,
    design: ArDesign,
    processDocumentHeadlessly: (
      html: string,
      transactionGenerator: (
        state: EditorState,
      ) => TransactionCombinatorResult<boolean>,
    ) => string,
    measureTemplates?: string[],
  ): Promise<ImportResult<string>> {
    const { result: monads, warnings } = await this.generateInsertionMonads(
      measureVersion,
      design,
      false,
      undefined,
      undefined,
      undefined,
      measureTemplates,
    );
    const document = processDocumentHeadlessly(`<div></div>`, (state) =>
      transactionCombinator<boolean>(state)(monads),
    );
    return { result: document, warnings };
  }

  insertAr(
    controller: SayController,
    monads: TransactionMonad<boolean>[],
  ): boolean {
    try {
      controller.withTransaction((tr) => {
        return transactionCombinator<boolean>(
          controller.mainEditorState,
          tr,
        )(monads).transaction;
      });
      return true;
    } catch (_err) {
      this._notifyError(
        controller,
        'ar-importer.message.error-processing-design',
      );
      return false;
    }
  }
}
