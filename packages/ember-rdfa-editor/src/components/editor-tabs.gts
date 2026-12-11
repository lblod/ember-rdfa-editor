import Component from '@glimmer/component';
import { tracked } from '@glimmer/tracking';
import { action } from '@ember/object';
import { guidFor } from '@ember/object/internals';
import { on } from '@ember/modifier';
import { fn } from '@ember/helper';
import { eq } from 'ember-truth-helpers';
import type { ComponentLike } from '@glint/template';
import AuBadge, {
  type AuBadgeSignature,
} from '@appuniversum/ember-appuniversum/components/au-badge';
import AuButton from '@appuniversum/ember-appuniversum/components/au-button';
import AuIcon, {
  type AuIconSignature,
} from '@appuniversum/ember-appuniversum/components/au-icon';
import { ChevronLeftIcon } from '@appuniversum/ember-appuniversum/components/icons/chevron-left';
import { ChevronRightIcon } from '@appuniversum/ember-appuniversum/components/icons/chevron-right';
import { shift, type Middleware } from '@floating-ui/dom';
import t from 'ember-intl/helpers/t';
import type SayController from '#root/core/say-controller.ts';
import floatingUI from '#root/modifiers/_private/floating-ui.ts';
import registerElement from '#root/modifiers/_private/register-element.ts';

export type TabPanelPlacement = 'left' | 'right' | 'bottom';

const MIN_PANEL_WIDTH = 320;
const FALLBACK_MAX_PANEL_WIDTH = 768;
const MAX_PANEL_WIDTH_RATIO = 0.5;

function clamp(value: number, min: number, max: number) {
  return Math.min(Math.max(value, min), max);
}

type BadgeNumber = NonNullable<AuBadgeSignature['Args']['number']>;

export type EditorTabBadge = {
  number: BadgeNumber;
  skin?: AuBadgeSignature['Args']['skin'];
};

export type EditorTab = {
  /** Stable identifier for this tab, e.g. to open it by default. */
  id?: string;
  title: string;
  icon: AuIconSignature['Args']['icon'];
  panelContent: ComponentLike<{ Args: { controller: SayController } }>;
  badge?:
    | EditorTabBadge
    | ((controller: SayController) => EditorTabBadge | undefined);
};

type EditorTabsSignature = {
  Args: {
    controller: SayController;
    tabs: EditorTab[];
    panelPlacement: TabPanelPlacement;
    /** Id of the tab (see `EditorTab.id`) that should be open by default. */
    defaultTabId?: string;
    onTabChange?: (tabId: string | undefined) => void;

    resizable?: boolean;
    initialPanelWidth?: number;
    onPanelWidthChange?: (width: number) => void;
  };
  Element: HTMLDivElement;
};

function badgeFor(
  controller: SayController,
  tab: EditorTab,
): EditorTabBadge | undefined {
  return typeof tab.badge === 'function' ? tab.badge(controller) : tab.badge;
}

export default class EditorTabs extends Component<EditorTabsSignature> {
  @tracked private selectedIndexOverride?: number;
  @tracked private panelWidthOverride?: number;
  @tracked private containerWidth?: number;

  private panelElement?: HTMLElement;
  private containerElement?: HTMLElement;
  private containerResizeObserver?: ResizeObserver;
  private resizeStart?: {
    pointerId: number;
    startX: number;
    startWidth: number;
    direction: 1 | -1;
  };

  private readonly uid = guidFor(this);
  private readonly bottomPanelMiddleware: Middleware[] = [
    shift({ padding: 8 }),
  ];

  get panelPlacement(): TabPanelPlacement {
    return this.args.panelPlacement;
  }

  get isBottomPanel() {
    return this.panelPlacement === 'bottom';
  }

  get isResizable(): boolean {
    return Boolean(this.args.resizable) && !this.isBottomPanel;
  }

  get maxPanelWidth(): number {
    const containerWidth = this.containerWidth;
    return containerWidth && containerWidth > 0
      ? Math.floor(containerWidth * MAX_PANEL_WIDTH_RATIO)
      : FALLBACK_MAX_PANEL_WIDTH;
  }

  get minPanelWidth(): number {
    return Math.min(MIN_PANEL_WIDTH, this.maxPanelWidth);
  }

  get panelWidth(): number | undefined {
    const width = this.panelWidthOverride ?? this.args.initialPanelWidth;
    return width === undefined
      ? undefined
      : clamp(width, this.minPanelWidth, this.maxPanelWidth);
  }

  get panelStyle(): string | undefined {
    const declarations: string[] = [];
    if (this.panelWidth !== undefined) {
      declarations.push(`--say-editor-tabs-panel-width: ${this.panelWidth}px`);
    }
    if (!this.isBottomPanel && this.containerWidth !== undefined) {
      declarations.push(
        `--say-editor-tabs-panel-max-width: ${this.maxPanelWidth}px`,
      );
    }
    return declarations.length > 0 ? declarations.join('; ') : undefined;
  }

  get selectedIndex(): number {
    if (this.selectedIndexOverride !== undefined) {
      return this.selectedIndexOverride;
    }
    const { defaultTabId, tabs } = this.args;
    return defaultTabId ? tabs.findIndex((tab) => tab.id === defaultTabId) : -1;
  }

  get selectedTab(): EditorTab | undefined {
    return this.selectedIndex >= 0
      ? this.args.tabs[this.selectedIndex]
      : undefined;
  }

  private tabDomId = (index: number) => {
    return `${this.uid}-tab-${index}`;
  };
  private panelDomId = (index: number) => {
    return `${this.uid}-panel-${index}`;
  };

  get selectedTabDomId() {
    return this.tabDomId(this.selectedIndex);
  }

  get selectedPanelDomId() {
    return this.panelDomId(this.selectedIndex);
  }

  get ribbonDomId() {
    return `${this.uid}-ribbon`;
  }

  get ribbonReference() {
    return `#${this.ribbonDomId}`;
  }

  get collapseIcon() {
    return this.panelPlacement === 'right' ? ChevronLeftIcon : ChevronRightIcon;
  }

  private setSelectedIndex(index: number) {
    if (this.selectedIndex === index) {
      return;
    }
    this.selectedIndexOverride = index;
    this.args.onTabChange?.(this.args.tabs[index]?.id);
  }

  @action
  selectTab(index: number) {
    this.setSelectedIndex(this.selectedIndex === index ? -1 : index);
  }

  @action
  collapse() {
    this.setSelectedIndex(-1);
  }

  registerRoot = (element: HTMLElement) => {
    this.containerResizeObserver?.disconnect();
    const container = element.closest('.say-container');
    if (!(container instanceof HTMLElement)) {
      return;
    }
    this.containerElement = container;
    this.updateContainerWidth();
    if (typeof ResizeObserver !== 'undefined') {
      this.containerResizeObserver = new ResizeObserver(() => {
        this.updateContainerWidth();
      });
      this.containerResizeObserver.observe(container);
    }
  };

  private updateContainerWidth() {
    const width = this.containerElement?.getBoundingClientRect().width;
    if (width !== undefined) {
      this.containerWidth = width;
    }
  }

  unregisterRoot = () => {
    this.containerResizeObserver?.disconnect();
    this.containerResizeObserver = undefined;
    this.containerElement = undefined;
  };

  registerPanel = (element: HTMLElement) => {
    this.panelElement = element;
  };

  unregisterPanel = () => {
    this.panelElement = undefined;
  };

  private setPanelWidth(width: number) {
    const clampedWidth = clamp(width, this.minPanelWidth, this.maxPanelWidth);
    if (clampedWidth === this.panelWidth) {
      return;
    }
    this.panelWidthOverride = clampedWidth;
    this.args.onPanelWidthChange?.(clampedWidth);
  }

  @action
  startResize(event: PointerEvent) {
    if (!this.isResizable || !this.panelElement) {
      return;
    }
    event.preventDefault();
    const handle = event.currentTarget as HTMLElement;
    handle.setPointerCapture(event.pointerId);
    this.resizeStart = {
      pointerId: event.pointerId,
      startX: event.clientX,
      startWidth: this.panelElement.getBoundingClientRect().width,
      direction: this.panelPlacement === 'right' ? 1 : -1,
    };
    document.body.style.cursor = 'col-resize';
    document.body.style.userSelect = 'none';
  }

  @action
  resize(event: PointerEvent) {
    const start = this.resizeStart;
    if (!start || event.pointerId !== start.pointerId) {
      return;
    }
    const delta = (event.clientX - start.startX) * start.direction;
    this.setPanelWidth(start.startWidth + delta);
  }

  @action
  endResize(event: PointerEvent) {
    if (!this.resizeStart) {
      return;
    }
    const handle = event.currentTarget as HTMLElement;
    if (handle.hasPointerCapture(event.pointerId)) {
      handle.releasePointerCapture(event.pointerId);
    }
    this.resizeStart = undefined;
    document.body.style.cursor = '';
    document.body.style.userSelect = '';
  }

  willDestroy() {
    super.willDestroy();
    document.body.style.cursor = '';
    document.body.style.userSelect = '';
  }

  badgeNumberRendered = (badge: EditorTabBadge) => {
    return badge.number <= 9 ? badge.number : `9+`;
  };

  <template>
    <div
      class="say-editor-tabs say-editor-tabs--panel-{{this.panelPlacement}}"
      {{registerElement this.registerRoot this.unregisterRoot}}
      ...attributes
    >
      <div
        id={{this.ribbonDomId}}
        class="say-editor-tabs__ribbon"
        role="tablist"
        aria-orientation={{if this.isBottomPanel "horizontal" "vertical"}}
      >
        {{#each @tabs as |tab index|}}
          {{#let (eq index this.selectedIndex) as |selected|}}
            <button
              type="button"
              id={{this.tabDomId index}}
              class="say-editor-tabs__tab {{if selected 'is-active'}}"
              role="tab"
              aria-selected={{if selected "true" "false"}}
              aria-controls={{if selected (this.panelDomId index)}}
              aria-label={{tab.title}}
              title={{tab.title}}
              data-test-editor-tabs-tab={{index}}
              {{on "click" (fn this.selectTab index)}}
            >
              <span class="say-editor-tabs__tab-icon" role="presentation">
                <AuIcon
                  @icon={{tab.icon}}
                  @ariaHidden={{true}}
                  @size="large"
                  role="presentation"
                />
                {{#let (badgeFor @controller tab) as |badge|}}
                  {{#if badge}}
                    <AuBadge
                      class="say-editor-tabs__badge"
                      {{! @glint-expect-error au-badge doesn't accept a string }}
                      @number={{this.badgeNumberRendered badge}}
                      @skin={{badge.skin}}
                      @size="small"
                      role="presentation"
                    />
                  {{/if}}
                {{/let}}
              </span>
            </button>
          {{/let}}
        {{/each}}
      </div>

      {{#let this.selectedTab as |selectedTab|}}
        {{#if selectedTab}}
          <section
            id={{this.selectedPanelDomId}}
            class="say-editor-tabs__panel"
            role="tabpanel"
            aria-labelledby={{this.selectedTabDomId}}
            style={{this.panelStyle}}
            {{registerElement this.registerPanel this.unregisterPanel}}
            {{floatingUI
              referenceElement=this.ribbonReference
              enabled=this.isBottomPanel
              placement="bottom-start"
              strategy="absolute"
              middleware=this.bottomPanelMiddleware
            }}
          >
            {{#if this.isResizable}}
              {{!template-lint-disable no-pointer-down-event-binding}}
              <div
                class="say-editor-tabs__resize-handle"
                role="slider"
                aria-orientation="vertical"
                aria-label={{t "ember-rdfa-editor.utils.resize-sidebar"}}
                aria-valuemin={{this.minPanelWidth}}
                aria-valuemax={{this.maxPanelWidth}}
                aria-valuenow={{this.panelWidth}}
                {{on "pointerdown" this.startResize}}
                {{on "pointermove" this.resize}}
                {{on "pointerup" this.endResize}}
                {{on "pointercancel" this.endResize}}
              ></div>
            {{/if}}
            <header class="say-editor-tabs__panel-header">
              <div class="say-editor-tabs__panel-heading">
                <h2
                  class="say-editor-tabs__panel-title"
                  title={{selectedTab.title}}
                >
                  {{selectedTab.title}}
                </h2>
                {{#let (badgeFor @controller selectedTab) as |badge|}}
                  {{#if badge}}
                    <AuBadge
                      class="say-editor-tabs__panel-badge"
                      @number={{badge.number}}
                      @skin={{badge.skin}}
                      @size="small"
                    />
                  {{/if}}
                {{/let}}
              </div>
              {{#unless this.isBottomPanel}}
                <AuButton
                  class="say-editor-tabs__collapse"
                  @skin="naked"
                  @hideText={{true}}
                  @icon={{this.collapseIcon}}
                  {{on "click" this.collapse}}
                >
                  {{t "ember-rdfa-editor.utils.collapse-sidebar"}}
                </AuButton>
              {{/unless}}
            </header>
            <div class="say-editor-tabs__panel-content">
              {{#let selectedTab.panelContent as |PanelContent|}}
                <PanelContent @controller={{@controller}} />
              {{/let}}
            </div>
          </section>
        {{/if}}
      {{/let}}
    </div>
  </template>
}
