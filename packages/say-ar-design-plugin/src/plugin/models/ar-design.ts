import type MeasureDesign from '#root/plugin/models/measure-design.ts';

export default interface ArDesign {
  id: string | null;
  uri: string;
  name: string;
  date: Date;

  measureDesigns: MeasureDesign[];
}
