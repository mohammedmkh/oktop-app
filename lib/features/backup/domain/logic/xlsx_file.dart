import 'dart:convert';

import 'package:archive/archive.dart';

/// One sheet: its name and its rows, the first one the headings. A cell is text or a number already written out
/// ([XlsxNumber]), so an amount is never a `double`.
class XlsxSheet {
  const XlsxSheet(this.name, this.rows);

  final String name;
  final List<List<Object?>> rows;
}

/// A number as its exact decimal text (`150.50`).
class XlsxNumber {
  const XlsxNumber(this.text);

  final String text;

  /// [minor] units of a currency with [exponent] decimals.
  factory XlsxNumber.money(int minor, int exponent) {
    final digits = minor.abs().toString().padLeft(exponent + 1, '0');
    final whole = digits.substring(0, digits.length - exponent);
    final fraction = digits.substring(digits.length - exponent);
    return XlsxNumber(
        '${minor < 0 ? '-' : ''}$whole${exponent > 0 ? '.$fraction' : ''}');
  }
}

/// A minimal Excel workbook (right to left), written by hand: the parts Excel needs and nothing else.
abstract class XlsxFile {
  static List<int> build(List<XlsxSheet> sheets) {
    final archive = Archive();
    void add(String path, String content) {
      final bytes = utf8.encode(
          '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>$content');
      archive.addFile(ArchiveFile(path, bytes.length, bytes));
    }

    const main = 'http://schemas.openxmlformats.org/spreadsheetml/2006/main';
    const rel =
        'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
    const pkg = 'http://schemas.openxmlformats.org/package/2006';
    const type = 'application/vnd.openxmlformats-officedocument.spreadsheetml';

    add(
        '[Content_Types].xml',
        '<Types xmlns="$pkg/content-types">'
            '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
            '<Default Extension="xml" ContentType="application/xml"/>'
            '<Override PartName="/xl/workbook.xml" ContentType="$type.sheet.main+xml"/>'
            '${[
          for (var i = 1; i <= sheets.length; i++)
            '<Override PartName="/xl/worksheets/sheet$i.xml" ContentType="$type.worksheet+xml"/>'
        ].join()}'
            '</Types>');
    add(
        '_rels/.rels',
        '<Relationships xmlns="$pkg/relationships">'
            '<Relationship Id="rId1" Type="$rel/officeDocument" Target="xl/workbook.xml"/>'
            '</Relationships>');
    add(
        'xl/workbook.xml',
        '<workbook xmlns="$main" xmlns:r="$rel"><sheets>'
            '${[
          for (var i = 0; i < sheets.length; i++)
            '<sheet name="${_escape(sheets[i].name)}" sheetId="${i + 1}" r:id="rId${i + 1}"/>'
        ].join()}'
            '</sheets></workbook>');
    add(
        'xl/_rels/workbook.xml.rels',
        '<Relationships xmlns="$pkg/relationships">'
            '${[
          for (var i = 1; i <= sheets.length; i++)
            '<Relationship Id="rId$i" Type="$rel/worksheet" Target="worksheets/sheet$i.xml"/>'
        ].join()}'
            '</Relationships>');
    for (var i = 0; i < sheets.length; i++) {
      final rows = sheets[i].rows;
      final columns = rows.fold(1, (n, row) => row.length > n ? row.length : n);
      // the size of the sheet and the address of every row and cell are optional for Excel, but phone viewers leave a
      // long sheet without them empty
      final out = StringBuffer(
          '<worksheet xmlns="$main"><dimension ref="A1:${_column(columns - 1)}${rows.isEmpty ? 1 : rows.length}"/><sheetViews><sheetView workbookViewId="0" rightToLeft="1"/></sheetViews>'
          '<sheetFormatPr defaultRowHeight="15" defaultColWidth="18"/><sheetData>');
      for (var y = 0; y < rows.length; y++) {
        out.write('<row r="${y + 1}">');
        for (var x = 0; x < rows[y].length; x++) {
          final at = '${_column(x)}${y + 1}';
          switch (rows[y][x]) {
            case XlsxNumber n:
              out.write('<c r="$at"><v>${n.text}</v></c>');
            case final cell:
              out.write(
                  '<c r="$at" t="inlineStr"><is><t xml:space="preserve">${_escape('${cell ?? ''}')}</t></is></c>');
          }
        }
        out.write('</row>');
      }
      out.write('</sheetData></worksheet>');
      add('xl/worksheets/sheet${i + 1}.xml', out.toString());
    }
    return ZipEncoder().encode(archive);
  }

  /// The letter of a column (the copy has a handful, far from `Z`).
  static String _column(int index) => String.fromCharCode(65 + index);

  /// XML text: the reserved characters, and no control characters (Excel refuses the file).
  static String _escape(String s) => s
      .replaceAll(RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F]'), '')
      .replaceAll('&', '&amp;')
      .replaceAll('<', '&lt;')
      .replaceAll('>', '&gt;')
      .replaceAll('"', '&quot;');
}
