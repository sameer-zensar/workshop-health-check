import { createWriteStream } from "node:fs";
import PDFDocument from "pdfkit";

const MESSAGE = "Hello, Node!";

function exportPdf(path = "hello.pdf") {
  return new Promise((resolve, reject) => {
    const doc = new PDFDocument();
    const stream = createWriteStream(path);
    stream.on("finish", () => resolve(path));
    stream.on("error", reject);
    doc.pipe(stream);
    doc.fontSize(24).text(MESSAGE);
    doc.end();
  });
}

console.log(MESSAGE);
console.log(`PDF written to ${await exportPdf()}`);
