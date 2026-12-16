# @lblod/say-ar-design-plugin

## 4.1.1

### Patch Changes

- [`b057f23`](https://github.com/lblod/ember-rdfa-editor/commit/b057f23540005c4b97249e544501ff6ecca1e3b8) Thanks [@abeforgit](https://github.com/abeforgit)! - Fix sign sorting in measure generation logic

## 4.1.0

### Minor Changes

- [#1430](https://github.com/lblod/ember-rdfa-editor/pull/1430) [`ec2a014`](https://github.com/lblod/ember-rdfa-editor/commit/ec2a014368ff9ffbf2eb6cf93fa77a2dd1622300) Thanks [@abeforgit](https://github.com/abeforgit)! - The design list no longer fetches the measure designs of every design it lists.
  `ArDesign.measureDesigns` is now an accessor, `() => Promise<MeasureDesign[]>`,
  which fetches the measure designs of that one design (from
  `/ar-designs/:id/measure-designs`, under the same base URL as the list) when the
  design is previewed or inserted, and caches them. This affects both the legacy
  (measure version 1) and the modern (measure version 2) sidebar widget.

- [#1429](https://github.com/lblod/ember-rdfa-editor/pull/1429) [`a032370`](https://github.com/lblod/ember-rdfa-editor/commit/a032370ff5284a9ae9f30eca04bb96e9bc7c58ac) Thanks [@abeforgit](https://github.com/abeforgit)! - Framework-independent design service access: request builders, JSON:API mappers
  and `createArDesignQuery`, which fetches its documents through a `fetch`-style
  function (defaulting to the global `fetch`). `ArDesign.measureDesigns` is now a
  plain array.

- [#1430](https://github.com/lblod/ember-rdfa-editor/pull/1430) [`bf4c67e`](https://github.com/lblod/ember-rdfa-editor/commit/bf4c67ee685a4cb29507bd442aa64a64d9699e7c) Thanks [@abeforgit](https://github.com/abeforgit)! - Add old-style measure behavior behind a toggleable wrapper

### Patch Changes

- Updated dependencies [[`bf4c67e`](https://github.com/lblod/ember-rdfa-editor/commit/bf4c67ee685a4cb29507bd442aa64a64d9699e7c)]:
  - @lblod/say-roadsign-regulation-plugin@3.3.0

## 4.0.0

### Major Changes

- [#1425](https://github.com/lblod/ember-rdfa-editor/pull/1425) [`63e500e`](https://github.com/lblod/ember-rdfa-editor/commit/63e500e21b59a92fc1f70c9848ddf68e166cc31e) Thanks [@lagartoverde](https://github.com/lagartoverde)! - New logic for the AR design plugin, now using new way of constructing measures

### Minor Changes

- [#1426](https://github.com/lblod/ember-rdfa-editor/pull/1426) [`f03733e`](https://github.com/lblod/ember-rdfa-editor/commit/f03733e68d72807cd087f8caf74de2823361f164) Thanks [@elpoelma](https://github.com/elpoelma)! - Add `insertArDesign`: an entry for the new configurable `insertTab` sidebar tab

### Patch Changes

- [#1427](https://github.com/lblod/ember-rdfa-editor/pull/1427) [`dd30d76`](https://github.com/lblod/ember-rdfa-editor/commit/dd30d76579d38bce0bd0dd07630b6cd9cdd0e6ec) Thanks [@lagartoverde](https://github.com/lagartoverde)! - UX improvements

- Updated dependencies [[`be69762`](https://github.com/lblod/ember-rdfa-editor/commit/be697629cebebce0e7a1a3fc16db219c1cd295af), [`98f9167`](https://github.com/lblod/ember-rdfa-editor/commit/98f9167b4df573098f8ec30af6f668b1b438fbfd), [`36db80d`](https://github.com/lblod/ember-rdfa-editor/commit/36db80d45ed7b98c6cfa22328d9d83565ff65a62), [`3027bc0`](https://github.com/lblod/ember-rdfa-editor/commit/3027bc05e602b37b6d6f64e31fa270ce9d5e8450), [`f03733e`](https://github.com/lblod/ember-rdfa-editor/commit/f03733e68d72807cd087f8caf74de2823361f164), [`f03733e`](https://github.com/lblod/ember-rdfa-editor/commit/f03733e68d72807cd087f8caf74de2823361f164), [`fe1fc3b`](https://github.com/lblod/ember-rdfa-editor/commit/fe1fc3b69ca2d5b8f1261964db93931e381a9b0d), [`97a5e81`](https://github.com/lblod/ember-rdfa-editor/commit/97a5e81c0632688029851506f950c56a1a30e35e), [`1b40526`](https://github.com/lblod/ember-rdfa-editor/commit/1b40526ad7b21b2a16e88605a03fa9a38119049c)]:
  - @lblod/say-roadsign-regulation-plugin@3.2.0
  - @lblod/ember-rdfa-editor@13.21.0

## 3.1.0

### Minor Changes

- [#1399](https://github.com/lblod/ember-rdfa-editor/pull/1399) [`e9240f9`](https://github.com/lblod/ember-rdfa-editor/commit/e9240f95d94c8adcd28ca11bcb300c0b676bc4c9) Thanks [@lagartoverde](https://github.com/lagartoverde)! - The plugin now works without a besluit needed and inserts RB articles in this case

### Patch Changes

- Updated dependencies [[`e9240f9`](https://github.com/lblod/ember-rdfa-editor/commit/e9240f95d94c8adcd28ca11bcb300c0b676bc4c9), [`e9240f9`](https://github.com/lblod/ember-rdfa-editor/commit/e9240f95d94c8adcd28ca11bcb300c0b676bc4c9)]:
  - @lblod/ember-rdfa-editor@13.17.0
  - @lblod/say-roadsign-regulation-plugin@3.1.0

## 3.0.0

### Patch Changes

- [#1394](https://github.com/lblod/ember-rdfa-editor/pull/1394) [`5f3be7a`](https://github.com/lblod/ember-rdfa-editor/commit/5f3be7aae569bf67ec1b0e30743faa2b95a65cfb) Thanks [@piemonkey](https://github.com/piemonkey)! - Add basic docs for ArDesignQuery function

- [#1389](https://github.com/lblod/ember-rdfa-editor/pull/1389) [`545c0fb`](https://github.com/lblod/ember-rdfa-editor/commit/545c0fb13598469d012a7eb0ecdbf8e83d463bf4) Thanks [@elpoelma](https://github.com/elpoelma)! - Use scss `@use` API in favour of deprecated `@import` API

- Updated dependencies [[`d4dbd4d`](https://github.com/lblod/ember-rdfa-editor/commit/d4dbd4df5ae0fcb7d41a497a4df990d90c9b21ac), [`94fc474`](https://github.com/lblod/ember-rdfa-editor/commit/94fc474c009ae8b1a4f4b24568d83bf6403abe9d), [`dee24b7`](https://github.com/lblod/ember-rdfa-editor/commit/dee24b7fd50d86d251cd72462299d55016b3afb5), [`7f17c0a`](https://github.com/lblod/ember-rdfa-editor/commit/7f17c0a8a0a790a3ed7cfa3915d36075a217dba5)]:
  - @lblod/ember-rdfa-editor@13.13.0
  - @lblod/say-roadsign-regulation-plugin@3.0.0

## 2.0.0

### Minor Changes

- [#1387](https://github.com/lblod/ember-rdfa-editor/pull/1387) [`9c5704f`](https://github.com/lblod/ember-rdfa-editor/commit/9c5704fa702e3ec9edb4e8082f44f9a280a811e5) Thanks [@piemonkey](https://github.com/piemonkey)! - Add support for passing an external decision URI

### Patch Changes

- Updated dependencies [[`23418ad`](https://github.com/lblod/ember-rdfa-editor/commit/23418ad3fc35cdc01a720d637ca94524271d2b45), [`88532a5`](https://github.com/lblod/ember-rdfa-editor/commit/88532a5c402b576723123d6553374d6845e9883c), [`b28dd05`](https://github.com/lblod/ember-rdfa-editor/commit/b28dd054a98b82fe29226962db294036bc7779f1), [`f4be232`](https://github.com/lblod/ember-rdfa-editor/commit/f4be2322eeb2ce1956563d4ce9622f97f5b70fa5)]:
  - @lblod/ember-rdfa-editor@13.12.0
  - @lblod/say-roadsign-regulation-plugin@2.0.0

## 1.0.0

### Major Changes

- [#1384](https://github.com/lblod/ember-rdfa-editor/pull/1384) [`e30b6a5`](https://github.com/lblod/ember-rdfa-editor/commit/e30b6a591be8c1ea95e8b7bc0fecbb3f0dd06692) Thanks [@piemonkey](https://github.com/piemonkey)! - Extract Aanvullend Reglement (AR) design plugin from frontend-gelinkt-notuleren

### Patch Changes

- Updated dependencies [[`5046006`](https://github.com/lblod/ember-rdfa-editor/commit/5046006320d7575da625ce5b7417e1794a193a96), [`27c1a3b`](https://github.com/lblod/ember-rdfa-editor/commit/27c1a3baa589db7044786f285f364d7014c486bf)]:
  - @lblod/ember-rdfa-editor@13.11.1
  - @lblod/say-roadsign-regulation-plugin@1.0.1
