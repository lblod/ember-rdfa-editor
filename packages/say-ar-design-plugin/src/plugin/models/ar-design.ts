import type MeasureDesign from '#root/plugin/models/measure-design.ts';

export default interface ArDesign {
  id: string | null;
  uri: string;
  name: string;
  date: Date;

  /**
   * Fetches the measure designs of this design. The list query does not load
   * them: they are requested on demand, once, and the result is cached.
   */
  measureDesigns: () => Promise<MeasureDesign[]>;
}
