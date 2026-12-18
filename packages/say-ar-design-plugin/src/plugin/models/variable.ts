export default interface Variable {
  id: string | null;
  // the variable registry sends free-form type strings
  type:
    | 'text'
    | 'number'
    | 'date'
    | 'codelist'
    | 'location'
    | (string & Record<never, never>);

  label: string;
  uri: string;
  source: string;
  codelist?: string;
}
