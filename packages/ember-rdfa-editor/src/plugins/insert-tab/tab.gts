import type { EditorTab } from '#root/components/editor-tabs.gts';
import type SayController from '#root/core/say-controller.ts';
import type { AuIconSignature } from '@appuniversum/ember-appuniversum/components/au-icon';
import AuIcon from '@appuniversum/ember-appuniversum/components/au-icon';
import AuInput from '@appuniversum/ember-appuniversum/components/au-input';
import { PlusIcon } from '@appuniversum/ember-appuniversum/components/icons/plus';
import { SearchIcon } from '@appuniversum/ember-appuniversum/components/icons/search';
import type { TOC } from '@ember/component/template-only';
import { fn } from '@ember/helper';
import { on } from '@ember/modifier';
import { service } from '@ember/service';
import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import type { ComponentLike } from '@glint/template';
import type IntlService from 'ember-intl/services/intl';

export type InsertPaneGroup = {
  type: 'group';
  title: string;
  keywords?: string[];
  actions: InsertPaneAction[];
};

export type InsertPaneAction = {
  type: 'action';
  keywords?: string[];
} & (
  | {
      icon?: AuIconSignature['Args']['icon'];
      label: string;
      onClick: (controller: SayController, event: PointerEvent) => void;
      disabled?: boolean | ((controller: SayController) => boolean);
      customComponent?: never;
    }
  | {
      icon?: never;
      label?: never;
      onClick?: never;
      disabled?: never;
      customComponent: ComponentLike<{ Args: { controller: SayController } }>;
    }
);

type InsertPaneEntry = InsertPaneGroup | InsertPaneAction;

const isAction = (entry: InsertPaneEntry): entry is InsertPaneAction =>
  entry.type === 'action';

export type InsertPaneButtonSignature = {
  Args: {
    icon?: AuIconSignature['Args']['icon'];
  };
  Element: HTMLButtonElement;
  Blocks: {
    default: [];
  };
};

export const InsertPaneButton: TOC<InsertPaneButtonSignature> = <template>
  <button class="say-insert-tab__action" ...attributes type="button">
    {{#if @icon}}
      <AuIcon @size="large" @icon={{@icon}} />
    {{/if}}
    {{yield}}
  </button>
</template>;

class InsertPaneActionRenderer extends Component<{
  Args: { controller: SayController; paneAction: InsertPaneAction };
}> {
  get paneAction() {
    return this.args.paneAction;
  }

  get isDisabled() {
    if (!this.paneAction.disabled) {
      return false;
    }
    if (typeof this.paneAction.disabled === 'function') {
      return this.paneAction.disabled(this.args.controller);
    }
    return this.paneAction.disabled;
  }

  <template>
    {{#if @paneAction.customComponent}}
      <this.paneAction.customComponent @controller={{@controller}} />
    {{else}}
      <InsertPaneButton
        disabled={{this.isDisabled}}
        {{on "click" (fn @paneAction.onClick @controller)}}
        @icon={{@paneAction.icon}}
      >
        {{@paneAction.label}}
      </InsertPaneButton>
    {{/if}}
  </template>
}

type InsertPaneSignature = {
  Args: {
    entries: InsertPaneEntry[];
    enableSearch?: boolean;
    controller: SayController;
  };
};

class InsertPane extends Component<InsertPaneSignature> {
  @service declare intl: IntlService;

  @tracked searchTerm = '';

  updateSearchTerm = (event: InputEvent) => {
    this.searchTerm = (event.target as HTMLInputElement).value;
  };

  get searchPlaceholder() {
    return this.intl.t('ember-rdfa-editor.insert-tab.search-placeholder');
  }

  get noResultsMessage() {
    return this.intl.t('ember-rdfa-editor.insert-tab.no-results');
  }

  get trimmedSearchTerm() {
    return this.searchTerm.trim();
  }

  get filteredEntries() {
    const normalizedSearchTerm = this.searchTerm.trim().toLowerCase();
    if (!normalizedSearchTerm) {
      return this.args.entries;
    }

    const actionFlatMapFn = (paneAction: InsertPaneAction) => {
      if (paneAction.label?.toLowerCase().includes(normalizedSearchTerm)) {
        return [paneAction];
      }

      if (
        paneAction.keywords?.some((kw) =>
          kw.toLowerCase().includes(normalizedSearchTerm),
        )
      ) {
        return [paneAction];
      }
      return [];
    };

    const groupFlatMapFn = (paneGroup: InsertPaneGroup) => {
      if (
        paneGroup.title.toLowerCase().includes(normalizedSearchTerm) ||
        paneGroup.keywords?.some((kw) =>
          kw.toLowerCase().includes(normalizedSearchTerm),
        )
      ) {
        return [paneGroup];
      }
      const filteredActions = paneGroup.actions.flatMap(actionFlatMapFn);
      if (filteredActions.length) {
        return [{ ...paneGroup, actions: filteredActions }];
      }
      return [];
    };

    return this.args.entries.flatMap((entry): InsertPaneEntry[] => {
      if (isAction(entry)) {
        return actionFlatMapFn(entry);
      } else {
        return groupFlatMapFn(entry);
      }
    });
  }

  <template>
    <div class="say-insert-tab">
      {{#if @enableSearch}}
        <AuInput
          value={{this.searchTerm}}
          {{on "input" this.updateSearchTerm}}
          @width="block"
          @icon={{SearchIcon}}
          @iconAlignment="right"
          placeholder={{this.searchPlaceholder}}
        />
      {{/if}}
      <div class="say-insert-tab__actions">

        {{#each this.filteredEntries as |paneEntry|}}
          {{#if (isAction paneEntry)}}
            <InsertPaneActionRenderer
              @controller={{@controller}}
              @paneAction={{paneEntry}}
            />
          {{else}}
            <div class="say-insert-tab__group">
              <h3 class="say-insert-tab__group__title">
                {{paneEntry.title}}
              </h3>
              <div class="say-insert-tab__group__actions">
                {{#each paneEntry.actions as |groupAction|}}
                  <InsertPaneActionRenderer
                    @controller={{@controller}}
                    @paneAction={{groupAction}}
                  />
                {{/each}}
              </div>
            </div>
          {{/if}}
        {{else}}
          <p class="say-insert-tab__no-results">{{this.noResultsMessage}}</p>
        {{/each}}
      </div>
    </div>
  </template>
}

type InsertTabOptions = {
  entries: InsertPaneEntry[];
  intl: IntlService;
  title?: string;
  icon?: AuIconSignature['Args']['icon'];
  enableSearch?: boolean;
};

export const insertTab = ({
  entries,
  intl,
  title,
  icon,
  enableSearch,
}: InsertTabOptions): EditorTab => ({
  title: title ?? intl.t('ember-rdfa-editor.insert-tab.title'),
  icon: icon ?? PlusIcon,
  panelContent: <template>
    <InsertPane
      @enableSearch={{enableSearch}}
      @controller={{@controller}}
      @entries={{entries}}
    />
  </template> satisfies TOC<{ Args: { controller: SayController } }>,
});
