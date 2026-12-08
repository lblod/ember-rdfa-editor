import Component from '@glimmer/component';
import type SayController from '#root/core/say-controller.ts';
import EditorTabs, {
  type EditorTab,
  type TabPanelPlacement,
} from '../editor-tabs.gts';

export type SidebarPlacement = 'left' | 'right';

export type ModernSidebarSignature = {
  Args: {
    controller: SayController;
    tabs: EditorTab[];
    /** @default 'right' */
    panelPlacement?: Extract<TabPanelPlacement, 'left' | 'right'>;
    /** Id of the tab (see `EditorTab.id`) that should be open by default. */
    defaultTabId?: string;
    onTabChange?: (tabId: string | undefined) => void;
    resizable?: boolean;
    initialPanelWidth?: number;
    onPanelWidthChange?: (width: number) => void;
  };
  Element: HTMLDivElement;
};

export default class ModernSidebar extends Component<ModernSidebarSignature> {
  get panelPlacement(): TabPanelPlacement {
    return this.args.panelPlacement ?? 'right';
  }

  <template>
    <div class="say-sidebar" ...attributes>
      <EditorTabs
        @controller={{@controller}}
        @tabs={{@tabs}}
        @panelPlacement={{this.panelPlacement}}
        @defaultTabId={{@defaultTabId}}
        @onTabChange={{@onTabChange}}
        @resizable={{@resizable}}
        @initialPanelWidth={{@initialPanelWidth}}
        @onPanelWidthChange={{@onPanelWidthChange}}
      />
    </div>
  </template>
}
