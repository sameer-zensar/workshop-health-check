package com.example;

import java.io.File;
import java.io.IOException;
import org.apache.pdfbox.pdmodel.PDDocument;
import org.apache.pdfbox.pdmodel.PDPage;
import org.apache.pdfbox.pdmodel.PDPageContentStream;
import org.apache.pdfbox.pdmodel.font.PDType1Font;
import org.apache.pdfbox.pdmodel.font.Standard14Fonts;

public final class Main {
  private static final String MESSAGE = "Hello, Java!";

  private Main() {}

  static String exportPdf(String path) throws IOException {
    try (PDDocument doc = new PDDocument()) {
      PDPage page = new PDPage();
      doc.addPage(page);
      try (PDPageContentStream content = new PDPageContentStream(doc, page)) {
        content.beginText();
        content.setFont(new PDType1Font(Standard14Fonts.FontName.HELVETICA), 24);
        content.newLineAtOffset(72, 700);
        content.showText(MESSAGE);
        content.endText();
      }
      doc.save(new File(path));
    }
    return path;
  }

  public static void main(String[] args) throws IOException {
    System.out.println(MESSAGE);
    System.out.println("PDF written to " + exportPdf("hello.pdf"));
  }
}
