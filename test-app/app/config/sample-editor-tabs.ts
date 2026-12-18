import { AlertTriangleIcon } from '@appuniversum/ember-appuniversum/components/icons/alert-triangle';
import { LabelIcon } from '@appuniversum/ember-appuniversum/components/icons/label';
import { PaperclipIcon } from '@appuniversum/ember-appuniversum/components/icons/paperclip';
import { SettingsIcon } from '@appuniversum/ember-appuniversum/components/icons/settings';
import type { EditorTab } from '@lblod/ember-rdfa-editor/components/editor-tabs';
import type IntlService from 'ember-intl/services/intl';
import EmptyPane from 'test-app/components/sample-ember-nodes/empty-pane';
import { dummyNodesInsertTab } from 'test-app/components/sample-ember-nodes/insert-tab.gts';

// TODO: fix eslint so it properly handles variable imports from gts
// eslint-disable-next-line @typescript-eslint/no-unsafe-return
const sampleEditorTabs = (intl: IntlService): EditorTab[] => [
  // eslint-disable-next-line @typescript-eslint/no-unsafe-call
  dummyNodesInsertTab(intl),
  {
    id: 'document-info',
    title: 'Document information',
    icon: LabelIcon,
    panelContent: EmptyPane,
  },
  {
    id: 'validation',
    title: 'Validation',
    icon: AlertTriangleIcon,
    panelContent: EmptyPane,
    badge: (controller) => ({
      number: controller.activeEditorState.selection.from,
      skin: 'warning',
    }),
  },
  {
    id: 'attachments',
    title: 'Attachments',
    icon: PaperclipIcon,
    panelContent: EmptyPane,
  },
  {
    id: 'editor-settings',
    title: 'Editor settings',
    icon: SettingsIcon,
    panelContent: EmptyPane,
  },
];

export default sampleEditorTabs;
