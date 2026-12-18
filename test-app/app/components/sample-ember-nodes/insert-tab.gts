import type { NodeType, SayController } from '@lblod/ember-rdfa-editor';
import { insertTab } from '@lblod/ember-rdfa-editor/plugins/insert-tab/tab';
import { PlusIcon } from '@appuniversum/ember-appuniversum/components/icons/plus';
import { CaretDownIcon } from '@appuniversum/ember-appuniversum/components/icons/caret-down';
import { DraftIcon } from '@appuniversum/ember-appuniversum/components/icons/draft';
import type IntlService from 'ember-intl/services/intl';

function insertNode(controller: SayController, type: NodeType) {
  if (type) {
    controller.withTransaction((tr) => {
      return tr.replaceSelectionWith(type.createAndFill()!).scrollIntoView();
    });
  }
}

export const dummyNodesInsertTab = (intl: IntlService) =>
  insertTab({
    id: 'insert',
    intl,
    enableSearch: true,
    entries: [
      {
        type: 'action',
        label: 'Anything',
        icon: PlusIcon,
        keywords: ['dummy'],
        onClick: (controller) => {
          insertNode(controller, controller.schema.nodes['dropdown']);
        },
        disabled: (controller) => {
          return !('dropdown' in controller.schema.nodes);
        },
      },
      {
        type: 'group',
        title: 'Dummy Nodes',
        keywords: ['group'],
        actions: [
          {
            type: 'action',
            label: 'Card',
            icon: DraftIcon,
            keywords: ['dummy'],
            onClick: (controller) => {
              insertNode(controller, controller.schema.nodes['card']);
            },
            disabled: (controller) => {
              return !('card' in controller.schema.nodes);
            },
          },
          {
            type: 'action',
            label: 'Counter',
            icon: PlusIcon,
            keywords: ['dummy'],
            onClick: (controller) => {
              insertNode(controller, controller.schema.nodes['counter']);
            },
            disabled: (controller) => {
              return !('counter' in controller.schema.nodes);
            },
          },
        ],
      },
      {
        type: 'action',
        label: 'Dropdown',
        icon: CaretDownIcon,
        keywords: ['dummy'],
        onClick: (controller) => {
          insertNode(controller, controller.schema.nodes['dropdown']);
        },
        disabled: (controller) => {
          return !('dropdown' in controller.schema.nodes);
        },
      },
    ],
  });
