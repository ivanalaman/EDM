# Translations / Traduções

All texts of the EDM interface are in `translation.csv` (UTF-8):

| column | content |
|---|---|
| `key` | identifier used in the code (do not change) |
| `br`  | Portuguese (Brazil) |
| `en`  | English |

## Adding a language

1. Add a column named with the language code (for example `es`) and translate
   each row. Empty cells are shown in English, so you can translate gradually.
2. Rows starting with `_` are settings of the language:
   - `_name`: name shown in the language selector (e.g. `Español`);
   - `_html`: language code for browsers (e.g. `es`), also used to format
     numbers and dates in the offline exam;
   - `_decimal`: decimal mark (`,` or `.`);
   - `_csvsep`: separator of the CSV files opened in Excel (`;` where the
     decimal mark is `,`);
   - `_exam_file`: prefix of the offline exam files (`prova`, `exam`, `examen`).
3. `{1}`, `{2}`, ... are replaced by values (numbers, file names). Keep them in
   the translation, in whatever position the sentence needs.
4. Rows starting with `js_` are the texts students see in the offline exam.
5. Optional: a flag `inst/shiny/app/www/<code>.png` (100x100) for the selector,
   and help pages `inst/aux_files/other/<name>_<code>.md` (`tutorial`, `update`,
   `update_app`); without them the language name and the English pages are used.

Edit the file in a text editor or in LibreOffice Calc (character set UTF-8,
separator comma, text delimiter `"`). Excel may change the encoding when saving.
