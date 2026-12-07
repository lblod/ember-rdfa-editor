import type { TOC } from '@ember/component/template-only';
import type SayController from '#root/core/say-controller.ts';
import type { InsertPaneAction } from '#root/plugins/insert-tab/tab.gts';
import type { OptionGeneratorConfig } from '#root/components/_private/relationship-editor/types.ts';
import CreateRelationshipButton from '#root/components/_private/relationship-editor/create-button.gts';
import LinkPointerButton from '#root/components/_private/relationship-editor/link-pointer-button.gts';

export type CreateRelationshipButtonOptions = {
  optionGeneratorConfig?: OptionGeneratorConfig;
  devMode?: boolean;
};

export const createRelationshipButton = (
  options: CreateRelationshipButtonOptions = {},
): InsertPaneAction => ({
  type: 'action',
  keywords: ['relationship', 'relatie'],
  customComponent: <template>
    <CreateRelationshipButton
      @controller={{@controller}}
      @optionGeneratorConfig={{options.optionGeneratorConfig}}
      @devMode={{options.devMode}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});

export type LinkPointerButtonOptions = {
  optionGeneratorConfig?: OptionGeneratorConfig;
};

export const linkPointerButton = (
  options: LinkPointerButtonOptions = {},
): InsertPaneAction => ({
  type: 'action',
  keywords: ['pointer', 'verwijzing', 'link'],
  customComponent: <template>
    <LinkPointerButton
      @controller={{@controller}}
      @optionGeneratorConfig={{options.optionGeneratorConfig}}
      @useInsertPaneButton={{true}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
