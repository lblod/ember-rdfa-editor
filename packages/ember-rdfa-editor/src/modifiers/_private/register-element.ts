import { modifier } from 'ember-modifier';

export type RegisterElementSignature = {
  Element: HTMLElement;
  Args: {
    Positional: [
      onInsert: (element: HTMLElement) => void,
      onDestroy?: (element: HTMLElement) => void,
    ];
  };
};

/**
 * Runs `onInsert` when the element is inserted and `onDestroy` when it is
 * removed (or the owner is destroyed). Intended as a `didInsert` replacement
 * that can also clean up the state created by `onInsert`.
 */
const registerElement = modifier<RegisterElementSignature>(
  (element, [onInsert, onDestroy]) => {
    onInsert(element);
    return () => {
      onDestroy?.(element);
    };
  },
);

export default registerElement;
