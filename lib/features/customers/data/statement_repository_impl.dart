import 'dart:io';

import 'package:flutter/services.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/money.dart';
import 'package:oktop_app/features/customers/domain/entities/statement_document.dart';
import 'package:oktop_app/features/customers/domain/logic/statement.dart';
import 'package:oktop_app/features/customers/domain/repositories/statement_repository.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// The statement as an A4 PDF, in the app's own Arabic font.
class StatementRepositoryImpl extends StatementRepository {
  @override
  Future<String> write(StatementDocument document) async {
    // the folder `res/xml/statement_files.xml` lets another app read (WhatsApp, a PDF viewer)
    final folder = await Directory(
            p.join((await getTemporaryDirectory()).path, 'statements'))
        .create(recursive: true);
    final file = File(p.join(folder.path, _fileName(document)));
    await file.writeAsBytes(await build(document));
    return file.path;
  }

  /// The person's name and the day, without what a file name cannot hold.
  static String _fileName(StatementDocument d) =>
      'كشف ${d.personName} ${d.issuedOn}.pdf'
          .replaceAll(RegExp(r'[\\/:*?"<>|]'), ' ');

  static Future<Uint8List> build(StatementDocument d) async {
    Future<pw.Font> font(String weight) async => pw.Font.ttf(
        await rootBundle.load('assets/fonts/IBMPlexSansArabic-$weight.ttf'));
    final doc = pw.Document(
        theme: pw.ThemeData.withFont(
            base: await font('Regular'), bold: await font('Bold')));
    final brand = _color(AppColors.brand);
    final soft = _color(AppColors.accentSoft);
    final mint = _color(AppColors.background);
    final due = _color(AppColors.expenseSoft);
    final line = _color(AppColors.line);
    final ink2 = _color(AppColors.ink2);
    final labels = d.labels;
    doc.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      textDirection: pw.TextDirection.rtl,
      maxPages: 200,
      footer: (context) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 8),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text('${context.pageNumber} / ${context.pagesCount}',
                style: pw.TextStyle(fontSize: 9, color: ink2)),
            pw.Text(labels.footer,
                style: pw.TextStyle(fontSize: 9, color: ink2)),
          ],
        ),
      ),
      build: (context) => [
        pw.Container(
          padding: const pw.EdgeInsets.only(bottom: 10),
          decoration: pw.BoxDecoration(
              border:
                  pw.Border(bottom: pw.BorderSide(color: brand, width: 2.5))),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Text(labels.title,
                      style: const pw.TextStyle(
                          fontSize: 14, fontWeight: pw.FontWeight.bold)),
                  pw.Text(labels.issued,
                      style: pw.TextStyle(fontSize: 9, color: ink2)),
                ],
              ),
              pw.Text(d.business,
                  style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: brand)),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Row(
          children: [
            pw.Expanded(
                child:
                    _box(mint, ink2, labels.period, labels.periodText, null)),
            pw.SizedBox(width: 10),
            pw.Expanded(
                child: _box(mint, ink2, labels.person, d.personName,
                    d.personPhone.isEmpty ? null : d.personPhone)),
          ],
        ),
        for (final c in d.currencies) ...[
          pw.SizedBox(height: 12),
          _table(c, labels, brand, soft, mint, line),
          pw.SizedBox(height: 10),
          pw.Container(
            padding:
                const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: pw.BoxDecoration(
                color: due, borderRadius: pw.BorderRadius.circular(8)),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _money(c, c.closing.abs(), size: 17, bold: true, unit: true),
                pw.Text(c.closing < 0 ? labels.credit : labels.due,
                    style: const pw.TextStyle(
                        fontSize: 13, fontWeight: pw.FontWeight.bold)),
              ],
            ),
          ),
        ],
      ],
    ));
    return doc.save();
  }

  static PdfColor _color(Color c) => PdfColor.fromInt(c.toARGB32());

  static pw.Widget _box(PdfColor fill, PdfColor ink2, String label,
          String value, String? under) =>
      pw.Container(
        padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: pw.BoxDecoration(
            color: fill, borderRadius: pw.BorderRadius.circular(8)),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(label, style: pw.TextStyle(fontSize: 9, color: ink2)),
            pw.Text(value,
                style: const pw.TextStyle(
                    fontSize: 12, fontWeight: pw.FontWeight.bold)),
            if (under != null)
              pw.Text(under, style: pw.TextStyle(fontSize: 9, color: ink2)),
          ],
        ),
      );

  static pw.Widget _money(CurrencyStatement c, int amount,
          {double size = 10,
          bool bold = false,
          bool unit = false,
          PdfColor? color}) =>
      pw.Text(
        unit
            ? Money.show(amount, exponent: c.exponent, currency: c.currency)
            : Money.format(amount, exponent: c.exponent),
        textDirection: pw.TextDirection.ltr,
        style: pw.TextStyle(
            fontSize: size,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
            color: color),
      );

  /// Columns are given left to right: balance, paid, debt, description, date (the reader starts at the date).
  static pw.Widget _table(CurrencyStatement c, StatementLabels labels,
      PdfColor brand, PdfColor soft, PdfColor mint, PdfColor line) {
    pw.Widget cell(pw.Widget child, {pw.Alignment? align}) => pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4.5),
          alignment: align ?? pw.Alignment.centerLeft,
          child: child,
        );
    pw.Widget text(String s,
            {bool bold = false, PdfColor? color, double size = 10}) =>
        cell(
            pw.Text(s,
                style: pw.TextStyle(
                    fontSize: size,
                    fontWeight:
                        bold ? pw.FontWeight.bold : pw.FontWeight.normal,
                    color: color)),
            align: pw.Alignment.centerRight);
    pw.Widget amount(int v, {bool bold = false, PdfColor? color}) =>
        cell(_money(c, v, bold: bold, color: color));
    pw.Widget blank() => cell(pw.SizedBox());
    final rule = pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: line, width: 0.6)));
    return pw.Table(
      columnWidths: const {
        0: pw.FixedColumnWidth(75),
        1: pw.FixedColumnWidth(60),
        2: pw.FixedColumnWidth(60),
        3: pw.FlexColumnWidth(),
        4: pw.FixedColumnWidth(70),
      },
      children: [
        pw.TableRow(
          repeat: true,
          decoration: pw.BoxDecoration(color: brand),
          children: [
            cell(pw.Text(labels.balance, style: _white)),
            cell(pw.Text(labels.paid, style: _white)),
            cell(pw.Text(labels.debt, style: _white)),
            cell(pw.Text(labels.description, style: _white),
                align: pw.Alignment.centerRight),
            cell(pw.Text(labels.date, style: _white),
                align: pw.Alignment.centerRight),
          ],
        ),
        if (c.opening != 0)
          pw.TableRow(
            decoration: pw.BoxDecoration(color: soft),
            children: [
              amount(c.opening, bold: true),
              blank(),
              blank(),
              text(labels.opening, bold: true),
              blank(),
            ],
          ),
        for (final r in c.rows)
          pw.TableRow(
            decoration: rule,
            children: [
              amount(r.balance),
              r.paid == 0
                  ? blank()
                  : amount(r.paid, bold: true, color: _color(AppColors.income)),
              r.debt == 0
                  ? blank()
                  : amount(r.debt,
                      bold: true, color: _color(AppColors.expense)),
              text([
                r.debt > 0 ? labels.debtWord : labels.paidWord,
                if (r.note.isNotEmpty) r.note,
              ].join(' - ')),
              text(r.date),
            ],
          ),
        pw.TableRow(
          decoration: pw.BoxDecoration(color: mint),
          children: [
            amount(c.closing, bold: true),
            amount(c.paid, bold: true),
            amount(c.debts, bold: true),
            text(labels.total, bold: true),
            blank(),
          ],
        ),
      ],
    );
  }

  static const _white = pw.TextStyle(
      fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white);
}
